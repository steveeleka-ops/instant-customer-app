import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../../../common/ui.dart';
import '../../../models/quote_model.dart';
import '../controllers/quotes_controller.dart';
import 'quote_detail_view.dart';

/// "Quotes": the customer's quote requests and the answers from providers.
class QuotesView extends StatefulWidget {
  @override
  State<QuotesView> createState() => _QuotesViewState();
}

class _QuotesViewState extends State<QuotesView> {
  final QuotesController c = Get.find<QuotesController>();

  @override
  void initState() {
    super.initState();
    c.refreshQuotes();
  }

  Color _statusColor(String? status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'quoted':
        return Colors.blue;
      case 'accepted':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Quotes".tr, style: Get.textTheme.titleLarge),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back_ios, color: Get.theme.hintColor), onPressed: () => Get.back()),
      ),
      body: RefreshIndicator(
        onRefresh: c.refreshQuotes,
        child: Obx(() {
          if (c.loading.value) {
            return Center(child: CircularProgressIndicator());
          }
          if (c.quotes.isEmpty) {
            return ListView(physics: AlwaysScrollableScrollPhysics(), children: [
              SizedBox(height: 120),
              Icon(Icons.request_quote_outlined, size: 64, color: Get.theme.focusColor),
              SizedBox(height: 12),
              Text("No quote requests yet".tr, textAlign: TextAlign.center, style: Get.textTheme.titleMedium),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                child: Text(
                  "Can't find what you need? Open a provider's services and tap the quote link at the bottom of the list.".tr,
                  textAlign: TextAlign.center,
                  style: Get.textTheme.bodySmall,
                ),
              ),
            ]);
          }
          return ListView.separated(
            physics: AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(16),
            itemCount: c.quotes.length,
            separatorBuilder: (_, __) => SizedBox(height: 10),
            itemBuilder: (context, i) {
              final QuoteRequest q = c.quotes[i];
              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () async {
                  final fresh = await c.open(q.id ?? '');
                  if (fresh != null) {
                    await Get.to(() => QuoteDetailView(quote: fresh));
                    c.refreshQuotes();
                  }
                },
                child: Container(
                  padding: EdgeInsets.all(14),
                  decoration: Ui.getBoxDecoration(),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      if (q.isNew)
                        Container(
                          margin: EdgeInsets.only(right: 8),
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(10)),
                          child: Text("NEW", style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                      Expanded(child: Text(q.providerName ?? '', style: Get.textTheme.titleSmall, overflow: TextOverflow.ellipsis)),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: _statusColor(q.status).withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
                        child: Text(q.statusLabel.tr,
                            style: TextStyle(color: _statusColor(q.status), fontSize: 12, fontWeight: FontWeight.w600)),
                      ),
                    ]),
                    SizedBox(height: 8),
                    Text(q.description ?? '', maxLines: 3, overflow: TextOverflow.ellipsis, style: Get.textTheme.bodyMedium),
                    SizedBox(height: 8),
                    Row(children: [
                      Icon(Icons.schedule, size: 15, color: Get.theme.focusColor),
                      SizedBox(width: 4),
                      Text(q.timingLabel.tr, style: Get.textTheme.bodySmall),
                      Spacer(),
                      if (q.price != null) Ui.getPrice(q.price!, style: Get.textTheme.titleSmall),
                      if (q.price == null && q.createdAt != null)
                        Text(DateFormat('MMM d, HH:mm').format(q.createdAt!), style: Get.textTheme.bodySmall),
                    ]),
                  ]),
                ),
              );
            },
          );
        }),
      ),
    );
  }
}
