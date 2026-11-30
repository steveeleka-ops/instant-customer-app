import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/ui.dart';
import '../../../routes/app_routes.dart';
import '../../global_widgets/circular_loading_widget.dart';
import '../controllers/category_controller.dart';

/// Category screen list: one card per provider (instead of one row per
/// service). Tapping a card opens that provider's services.
class ProvidersListWidget extends GetView<CategoryController> {
  ProvidersListWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Reading the observable list makes this Obx rebuild when services load.
      controller.eServices.length;
      final groups = controller.providerGroups;
      if (groups.isEmpty) {
        if (controller.isLoading.value) {
          return CircularLoadingWidget(height: 300);
        }
        return Container(
          height: 200,
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: 30),
          child: Text(
            "No providers in this category yet".tr,
            textAlign: TextAlign.center,
            style: Get.textTheme.bodyMedium,
          ),
        );
      }
      return ListView.builder(
        padding: EdgeInsets.only(bottom: 10, top: 10),
        primary: false,
        shrinkWrap: true,
        itemCount: groups.length + 1,
        itemBuilder: (_, index) {
          if (index == groups.length) {
            return Obx(() {
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: Center(
                  child: Opacity(
                    opacity: controller.isLoading.value ? 1 : 0,
                    child: CircularProgressIndicator(),
                  ),
                ),
              );
            });
          }
          return ProviderListItemWidget(group: groups[index]);
        },
      );
    });
  }
}

class ProviderListItemWidget extends StatelessWidget {
  const ProviderListItemWidget({Key? key, required this.group}) : super(key: key);

  final ProviderGroup group;

  double get _rate {
    final providerRate = group.provider.rate ?? 0.0;
    if (providerRate > 0) return providerRate;
    final rated = group.services.where((s) => (s.rate ?? 0.0) > 0).toList();
    if (rated.isEmpty) return 0.0;
    double sum = 0.0;
    for (final s in rated) {
      sum += (s.rate ?? 0.0);
    }
    return sum / rated.length;
  }

  double get _fromPrice {
    double? lowest;
    for (final s in group.services) {
      final p = s.getPrice;
      if (p > 0 && (lowest == null || p < lowest)) {
        lowest = p;
      }
    }
    return lowest ?? 0.0;
  }

  String get _servicesPreview {
    final names = group.services.map((s) => s.name ?? '').where((n) => n.isNotEmpty).toList();
    if (names.length <= 3) return names.join(', ');
    return names.take(3).join(', ') + '…';
  }

  String get _imageUrl {
    try {
      return group.services.first.firstImageUrl;
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = group.provider;
    final available = provider.available == true;
    final count = group.services.length;
    final imageUrl = _imageUrl;
    final rate = _rate;
    final fromPrice = _fromPrice;
    final badgeColor = available ? Colors.green : Colors.grey;

    return GestureDetector(
      onTap: () {
        Get.toNamed(Routes.E_PROVIDER_E_SERVICES, arguments: provider);
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 15, vertical: 20),
        margin: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: Ui.getBoxDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.only(topLeft: Radius.circular(10), topRight: Radius.circular(10)),
                      child: imageUrl.isEmpty
                          ? Container(
                              height: 80,
                              width: 80,
                              color: Colors.grey.withOpacity(0.15),
                              child: Icon(Icons.image_outlined, color: Colors.grey),
                            )
                          : CachedNetworkImage(
                              height: 80,
                              width: 80,
                              fit: BoxFit.cover,
                              imageUrl: imageUrl,
                              placeholder: (context, url) => Image.asset(
                                'assets/img/loading.gif',
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: 80,
                              ),
                              errorWidget: (context, url, error) => Icon(Icons.error_outline),
                            ),
                    ),
                    Container(
                      width: 80,
                      child: Text(
                        available ? "Available".tr : "Offline".tr,
                        maxLines: 1,
                        style: Get.textTheme.bodyMedium?.merge(TextStyle(color: badgeColor, height: 1.4, fontSize: 10)),
                        softWrap: false,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.fade,
                      ),
                      decoration: BoxDecoration(
                        color: badgeColor.withOpacity(0.2),
                        borderRadius: BorderRadius.only(bottomRight: Radius.circular(10), bottomLeft: Radius.circular(10)),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 5, vertical: 6),
                    ),
                  ],
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              provider.name ?? '',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Get.textTheme.titleMedium,
                            ),
                          ),
                          Icon(Icons.chevron_right, color: Get.theme.focusColor),
                        ],
                      ),
                      SizedBox(height: 6),
                      Row(
                        children: List.generate(5, (i) {
                          return Icon(
                            Icons.star,
                            size: 16,
                            color: i < rate.round() ? Colors.amber : Colors.grey.withOpacity(0.5),
                          );
                        }),
                      ),
                      SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.place_outlined, size: 18, color: Get.theme.focusColor),
                          SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              provider.firstAddress,
                              maxLines: 1,
                              overflow: TextOverflow.fade,
                              softWrap: false,
                              style: Get.textTheme.bodyLarge,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Divider(height: 24, thickness: 1),
            if (_servicesPreview.isNotEmpty)
              Text(
                _servicesPreview,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Get.textTheme.bodyMedium,
              ),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Get.theme.primaryColor,
                    border: Border.all(color: Get.theme.focusColor.withOpacity(0.2)),
                    borderRadius: BorderRadius.all(Radius.circular(20)),
                  ),
                  child: Text(
                    '$count ' + (count == 1 ? 'service'.tr : 'services'.tr),
                    style: Get.textTheme.titleLarge?.merge(TextStyle(fontSize: 10, fontWeight: FontWeight.normal)),
                  ),
                ),
                if (fromPrice > 0)
                  Row(
                    children: [
                      Text('From'.tr + ' ', style: Get.textTheme.bodyMedium),
                      Ui.getPrice(fromPrice, style: Get.textTheme.titleLarge),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
