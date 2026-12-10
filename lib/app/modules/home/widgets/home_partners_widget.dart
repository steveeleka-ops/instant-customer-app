import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../models/home_partners_model.dart';
import '../controllers/home_controller.dart';
import '../views/home_partners_list_page.dart';
import 'partner_link.dart';

/// "Home Partners" (sponsors) section at the bottom of the home screen: up to 4 cards that scroll sideways,
/// then a "Your business here" card. Hidden when there is no active partner.
class HomePartnersWidget extends GetWidget<HomeController> {
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final d = controller.partnersData.value;
      if (d == null || d.partners.isEmpty) {
        return SizedBox.shrink();
      }
      final accent = Get.theme.colorScheme.secondary;
      final showViewAll = d.totalPartners > d.partners.length;

      return Container(
        margin: EdgeInsets.fromLTRB(12, 6, 12, 14),
        padding: EdgeInsets.only(top: 10, bottom: 10),
        decoration: BoxDecoration(
          color: accent.withOpacity(0.08),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.location_on, color: accent, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(d.sectionTitle, style: Get.textTheme.titleLarge?.merge(TextStyle(fontWeight: FontWeight.w800, color: Colors.black87, fontSize: 17))),
                        if (d.sectionSubtitle.trim().isNotEmpty)
                          Text(d.sectionSubtitle, style: Get.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  if (showViewAll)
                    MaterialButton(
                      onPressed: () => Get.to(() => HomePartnersListPage()),
                      shape: StadiumBorder(),
                      color: accent.withOpacity(0.1),
                      elevation: 0,
                      child: Text("View All".tr, style: Get.textTheme.titleMedium),
                    ),
                ],
              ),
            ),
            SizedBox(height: 8),
            SizedBox(
              height: 208,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 14),
                itemCount: d.partners.length + 1,
                itemBuilder: (_, index) {
                  if (index < d.partners.length) {
                    return PartnerCard(partner: d.partners[index], width: 165, height: 204);
                  }
                  return PartnerCtaCard(cta: d.cta, width: 165, height: 204);
                },
              ),
            ),
          ],
        ),
      );
    });
  }
}

/// One sponsor card: photo with the category chip (left) and "Sponsored" (right), then name, type and offer.
class PartnerCard extends StatelessWidget {
  final HomePartner partner;
  final double? width;
  final double? height;
  final double imageHeight;

  PartnerCard({required this.partner, this.width, this.height, this.imageHeight = 96});

  Widget _chip(String text, {bool muted = false}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(muted ? 0.85 : 0.95),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: muted ? 10 : 11,
          fontWeight: muted ? FontWeight.w500 : FontWeight.bold,
          color: muted ? Colors.black54 : Colors.black87,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = Get.theme.colorScheme.secondary;
    return GestureDetector(
      onTap: () => openPartnerLink(url: partner.linkUrl, partnerId: partner.id, name: partner.name),
      child: Container(
        width: width,
        height: height,
        margin: EdgeInsetsDirectional.only(end: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Get.theme.focusColor.withOpacity(0.15), blurRadius: 8, offset: Offset(0, 3)),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                  child: SizedBox(
                    height: imageHeight,
                    width: double.infinity,
                    child: (partner.imageUrl == null)
                        ? Container(color: accent.withOpacity(0.12), child: Icon(Icons.storefront, color: accent, size: 40))
                        : CachedNetworkImage(
                            imageUrl: partner.imageUrl!,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Image.asset('assets/img/loading.gif', fit: BoxFit.cover),
                            errorWidget: (context, url, error) =>
                                Container(color: accent.withOpacity(0.12), child: Icon(Icons.storefront, color: accent, size: 40)),
                          ),
                  ),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  right: 8,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(child: _chip(partner.categoryLabel)),
                      SizedBox(width: 6),
                      _chip('Sponsored', muted: true),
                    ],
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(9, 7, 9, 7),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    partner.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Get.textTheme.titleMedium?.merge(TextStyle(fontWeight: FontWeight.w800, color: Colors.black87, height: 1.15, fontSize: 14)),
                  ),
                  if (partner.businessType != null)
                    Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Text(partner.businessType!, maxLines: 1, overflow: TextOverflow.ellipsis, style: Get.textTheme.bodySmall),
                    ),
                  if (partner.offer != null)
                    Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Text(
                        partner.offer!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Get.textTheme.bodyMedium?.merge(TextStyle(color: accent, fontWeight: FontWeight.w600, fontSize: 12)),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Last card of the carousel: invites businesses to advertise. Opens the customer's mail app addressed to us.
class PartnerCtaCard extends StatelessWidget {
  final HomeCta cta;
  final double? width;
  final double? height;

  PartnerCtaCard({required this.cta, this.width, this.height});

  @override
  Widget build(BuildContext context) {
    final accent = Get.theme.colorScheme.secondary;
    return GestureDetector(
      onTap: () => openPartnerLink(url: cta.mailtoUri.toString()),
      child: Container(
        width: width,
        height: height,
        margin: EdgeInsetsDirectional.only(end: 12),
        child: CustomPaint(
          painter: _DashedRRectPainter(color: accent.withOpacity(0.55)),
          child: Container(
            padding: EdgeInsets.all(14),
            alignment: AlignmentDirectional.centerStart,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(cta.title, style: Get.textTheme.titleLarge?.merge(TextStyle(fontWeight: FontWeight.w800, color: Colors.black87, fontSize: 16))),
                SizedBox(height: 8),
                Text(cta.text, style: Get.textTheme.bodyMedium?.merge(TextStyle(fontSize: 12))),
                SizedBox(height: 14),
                Text('${cta.button} →', style: TextStyle(color: accent, fontWeight: FontWeight.bold, fontSize: 13)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  final Color color;

  _DashedRRectPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(16));
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + 6), paint);
        distance += 10;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRectPainter oldDelegate) => oldDelegate.color != color;
}
