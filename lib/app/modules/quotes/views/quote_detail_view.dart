import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../../../common/ui.dart';
import '../../../models/quote_model.dart';
import '../controllers/quotes_controller.dart';

/// One quote: what you asked, the provider's price and note, and Accept / Decline.
class QuoteDetailView extends StatefulWidget {
  final QuoteRequest quote;
  QuoteDetailView({required this.quote});

  @override
  State<QuoteDetailView> createState() => _QuoteDetailViewState();
}

class _QuoteDetailViewState extends State<QuoteDetailView> {
  final QuotesController c = Get.find<QuotesController>();
  bool busy = false;

  QuoteRequest get q => widget.quote;

  Widget _row(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 100, child: Text(label.tr, style: Get.textTheme.bodySmall)),
        Expanded(child: Text(value, style: Get.textTheme.bodyMedium)),
      ]),
    );
  }

  Future<void> _accept() async {
    setState(() => busy = true);
    await c.accept(q);
    if (mounted) setState(() => busy = false);
  }

  Future<void> _decline() async {
    final sure = await Get.dialog<bool>(AlertDialog(
      title: Text("Decline this quote?".tr),
      content: Text("The provider will be told you are not interested.".tr),
      actions: [
        TextButton(onPressed: () => Get.back(result: false), child: Text("Keep".tr)),
        TextButton(onPressed: () => Get.back(result: true), child: Text("Decline".tr, style: TextStyle(color: Colors.red))),
      ],
    ));
    if (sure != true) return;
    setState(() => busy = true);
    final ok = await c.decline(q);
    if (!mounted) return;
    setState(() => busy = false);
    if (ok) Navigator.of(context).pop(); // not Get.back(): it would close the confirmation snackbar instead of the page
  }

  @override
  Widget build(BuildContext context) {
    final canAnswer = q.status == 'quoted' && (q.expiresAt == null || q.expiresAt!.isAfter(DateTime.now()));
    return Scaffold(
      appBar: AppBar(
        title: Text("Quote".tr, style: Get.textTheme.titleLarge),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back_ios, color: Get.theme.hintColor), onPressed: () => Get.back()),
      ),
      body: ListView(padding: EdgeInsets.all(16), children: [
        Container(
          padding: EdgeInsets.all(14),
          decoration: Ui.getBoxDecoration(),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _row("Provider", q.providerName ?? ''),
            _row("Status", q.statusLabel.tr),
            _row("When", q.timingLabel.tr),
            if (q.createdAt != null) _row("Sent", DateFormat('MMM d, y HH:mm').format(q.createdAt!)),
            Divider(),
            Text("Your request".tr, style: Get.textTheme.titleSmall),
            SizedBox(height: 6),
            Text(q.description ?? '', style: Get.textTheme.bodyMedium),
            if (q.photos.isNotEmpty) ...[
              SizedBox(height: 12),
              SizedBox(
                height: 80,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: q.photos.length,
                  separatorBuilder: (_, __) => SizedBox(width: 8),
                  itemBuilder: (_, i) => ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(q.photos[i],
                        width: 80, height: 80, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(width: 80, height: 80, color: Colors.black12)),
                  ),
                ),
              ),
            ],
          ]),
        ),
        SizedBox(height: 16),
        if (q.price != null)
          Container(
            padding: EdgeInsets.all(14),
            decoration: Ui.getBoxDecoration(),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text("Provider's quote".tr, style: Get.textTheme.titleSmall),
              SizedBox(height: 6),
              Ui.getPrice(q.price!, style: Get.textTheme.titleLarge),
              if ((q.providerNote ?? '').isNotEmpty) ...[
                SizedBox(height: 8),
                Text(q.providerNote!, style: Get.textTheme.bodyMedium),
              ],
              if (q.status == 'quoted' && q.expiresAt != null) ...[
                SizedBox(height: 8),
                Text("Valid until ".tr + DateFormat('MMM d, HH:mm').format(q.expiresAt!), style: Get.textTheme.bodySmall),
              ],
            ]),
          ),
        if (q.status == 'pending')
          Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text("Waiting for the provider to answer. You will be notified.".tr, style: Get.textTheme.bodySmall),
          ),
        if (q.status == 'expired')
          Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text("This quote has expired.".tr, style: TextStyle(color: Colors.red))),
        if (canAnswer) ...[
          SizedBox(height: 16),
          Text("When you accept, you go to the normal booking and payment screens at this price.".tr, style: Get.textTheme.bodySmall),
          SizedBox(height: 10),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: busy ? null : _accept,
              child: busy ? SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2)) : Text("Accept and book".tr),
            ),
          ),
          SizedBox(height: 8),
          TextButton(onPressed: busy ? null : _decline, child: Text("Decline".tr, style: TextStyle(color: Colors.red))),
        ] else if (q.status == 'pending') ...[
          TextButton(onPressed: busy ? null : _decline, child: Text("Cancel this request".tr, style: TextStyle(color: Colors.red))),
        ],
      ]),
    );
  }
}
