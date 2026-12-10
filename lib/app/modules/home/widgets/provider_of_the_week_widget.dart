import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../models/e_provider_model.dart';
import '../../../routes/app_routes.dart';
import '../controllers/home_controller.dart';

/// "Provider of the Week" card under the address on the home screen. Hidden when the admin has not chosen one.
class ProviderOfTheWeekWidget extends GetWidget<HomeController> {
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final s = controller.partnersData.value?.spotlight;
      if (s == null) {
        return SizedBox.shrink();
      }
      final accent = Get.theme.colorScheme.secondary;
      final List<String?> parts = [s.categoryLabel, s.city];
      final subtitle = parts.where((e) => e != null && e.trim().isNotEmpty).join(' · ');

      void open() {
        Get.toNamed(Routes.E_PROVIDER, arguments: {
          'eProvider': EProvider(id: s.eProviderId, name: s.name),
          'heroTag': 'provider_of_the_week',
        });
      }

      return GestureDetector(
        onTap: open,
        child: Container(
          height: 170,
          margin: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: accent.withOpacity(0.08),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(color: Get.theme.focusColor.withOpacity(0.15), blurRadius: 10, offset: Offset(0, 4)),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                flex: 5,
                child: ClipRRect(
                  borderRadius: BorderRadiusDirectional.only(
                    topStart: Radius.circular(20),
                    bottomStart: Radius.circular(20),
                  ),
                  child: SizedBox.expand(
                    child: (s.imageUrl == null)
                        ? Container(color: accent.withOpacity(0.15), child: Icon(Icons.star, color: accent, size: 48))
                        : CachedNetworkImage(
                            imageUrl: s.imageUrl!,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Image.asset('assets/img/loading.gif', fit: BoxFit.cover),
                            errorWidget: (context, url, error) =>
                                Container(color: accent.withOpacity(0.15), child: Icon(Icons.star, color: accent, size: 48)),
                          ),
                  ),
                ),
              ),
              Expanded(
                flex: 6,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(6)),
                        child: Text(
                          s.badge,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.4),
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        s.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Get.textTheme.titleLarge?.merge(TextStyle(fontWeight: FontWeight.w800, color: Colors.black87, height: 1.1)),
                      ),
                      if (subtitle.isNotEmpty) ...[
                        SizedBox(height: 4),
                        Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: Get.textTheme.bodySmall),
                      ],
                      if (s.rate > 0) ...[
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.star, color: Colors.amber, size: 18),
                            SizedBox(width: 4),
                            Text(
                              s.rate.toStringAsFixed(1) + (s.totalReviews > 0 ? '  (${s.totalReviews})' : ''),
                              style: Get.textTheme.bodyMedium?.merge(TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ],
                      SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 38,
                        child: MaterialButton(
                          onPressed: open,
                          elevation: 0,
                          color: accent,
                          shape: StadiumBorder(),
                          child: Text(s.button, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
