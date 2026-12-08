import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/ui.dart';
import '../../../models/booking_adjustment_model.dart';
import '../../../repositories/quote_repository.dart';
import '../controllers/booking_controller.dart';

/// Shows a bill change proposed by the provider and lets the customer approve or decline it.
/// Approving charges the saved card automatically (done by the server).
class BookingAdjustmentCardWidget extends StatefulWidget {
  @override
  State<BookingAdjustmentCardWidget> createState() => _BookingAdjustmentCardWidgetState();
}

class _BookingAdjustmentCardWidgetState extends State<BookingAdjustmentCardWidget> {
  final BookingController c = Get.find<BookingController>();
  final _repo = QuoteRepository();
  List<BookingAdjustment> items = [];
  String? loadedFor;
  bool loading = false;
  bool busy = false;

  Future<void> load() async {
    final id = c.booking.value.id;
    if (id == null || id.isEmpty) return;
    loading = true;
    try {
      final list = await _repo.adjustments(id);
      if (mounted) setState(() => items = list);
    } catch (_) {
      // older server without this feature: simply show nothing
    }
    loading = false;
  }

  Future<void> _answer(BookingAdjustment a, bool approve) async {
    setState(() => busy = true);
    try {
      if (approve) {
        await _repo.approveAdjustment(a.id ?? '');
        Get.showSnackbar(Ui.SuccessSnackBar(message: "Approved. The new total was applied to your saved card.".tr));
      } else {
        await _repo.declineAdjustment(a.id ?? '');
      }
      await load();
      await c.refreshBooking();
    } catch (e) {
      Get.showSnackbar(Ui.ErrorSnackBar(message: e.toString().replaceFirst('Exception: ', '')));
    }
    if (mounted) setState(() => busy = false);
  }

  String _money(double v) => (v < 0 ? '-' : '') + '\$' + v.abs().toStringAsFixed(2);

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final b = c.booking.value;
      final key = '${b.id}-${b.status?.order}-${b.adjustmentAmount}';
      if (b.id != null && b.id!.isNotEmpty && loadedFor != key && !loading) {
        loadedFor = key;
        WidgetsBinding.instance.addPostFrameCallback((_) => load());
      }
      BookingAdjustment? pending;
      for (final a in items) {
        if (a.status == 'pending') {
          pending = a;
          break;
        }
      }
      final approved = items.where((a) => a.status == 'approved').toList();
      if (pending == null && approved.isEmpty) return SizedBox();
      return Container(
        margin: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        padding: EdgeInsets.all(16),
        decoration: Ui.getBoxDecoration(),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (pending != null) ...[
            Row(children: [
              Icon(Icons.receipt_long_outlined, color: Colors.orange),
              SizedBox(width: 8),
              Expanded(child: Text("Your provider changed the bill".tr, style: Get.textTheme.titleSmall)),
            ]),
            SizedBox(height: 10),
            ...pending.lines.map((l) => Padding(
                  padding: EdgeInsets.symmetric(vertical: 3),
                  child: Row(children: [
                    Expanded(child: Text(l.description, style: Get.textTheme.bodyMedium)),
                    Text((l.type == 'add' ? '+' : '-') + '\$' + l.amount.toStringAsFixed(2),
                        style: TextStyle(color: l.type == 'add' ? Colors.red.shade700 : Colors.green.shade700, fontWeight: FontWeight.w600)),
                  ]),
                )),
            Divider(),
            Row(children: [
              Expanded(child: Text("Total now".tr, style: Get.textTheme.bodySmall)),
              Text(_money(pending.totalBefore), style: Get.textTheme.bodyMedium),
            ]),
            Row(children: [
              Expanded(child: Text("New total".tr, style: Get.textTheme.titleSmall)),
              Text(_money(pending.totalAfter), style: Get.textTheme.titleMedium),
            ]),
            SizedBox(height: 6),
            Text("If you approve, your saved card is updated to the new total automatically.".tr, style: Get.textTheme.bodySmall),
            SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: busy ? null : () => _answer(pending!, false),
                  child: Text("Decline".tr),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: busy ? null : () => _answer(pending!, true),
                  child: busy ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : Text("Approve".tr),
                ),
              ),
            ]),
          ] else ...[
            Text("Bill adjustments".tr, style: Get.textTheme.titleSmall),
            SizedBox(height: 6),
            ...approved.map((a) => Padding(
                  padding: EdgeInsets.symmetric(vertical: 2),
                  child: Row(children: [
                    Expanded(child: Text(a.lines.map((l) => l.description).join(', '), maxLines: 1, overflow: TextOverflow.ellipsis)),
                    Text((a.delta < 0 ? '-' : '+') + '\$' + a.delta.abs().toStringAsFixed(2), style: Get.textTheme.bodyMedium),
                  ]),
                )),
          ],
        ]),
      );
    });
  }
}
