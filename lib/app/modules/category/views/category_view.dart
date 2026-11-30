import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../controllers/banner-ads-controller.dart';

import '../../../providers/laravel_provider.dart';
import '../../global_widgets/address_widget.dart';
import '../../global_widgets/home_search_bar_widget.dart';
import '../controllers/category_controller.dart';
import '../widgets/providers_list_widget.dart';
import 'package:provider/provider.dart';
class CategoryView extends GetView<CategoryController> {
  @override
  Widget build(BuildContext context) {
    return Consumer<BannerAdsViewModel>(
      builder: (context, adModel, child) => Scaffold(
          body: Stack(children: [
        RefreshIndicator(
          onRefresh: () async {
            Get.find<LaravelApiClient>().forceRefresh();
            controller.refreshEServices(showMessage: true);
            Get.find<LaravelApiClient>().unForceRefresh();
          },
          child: CustomScrollView(
            controller: controller.scrollController,
            shrinkWrap: true,
            slivers: <Widget>[
              SliverAppBar(
                backgroundColor: Colors.black,
                expandedHeight: 280,
                elevation: 0.5,
                primary: true,
                // pinned: true,
                floating: false,
                pinned: true,
                snap: false,
                iconTheme: IconThemeData(color: Get.theme.primaryColor),
                title:
                Container(
                  alignment: Alignment.centerLeft,
                  child: Text(
                  controller.category.value.name ?? '',
                  style: Get.textTheme.titleLarge
                      ?.merge(TextStyle(color: Get.theme.primaryColor)),
                  ),
                ),
                centerTitle: true,
                automaticallyImplyLeading: false,
                leading: new IconButton(
                  icon: new Icon(Icons.arrow_back_ios,
                      color: Get.theme.primaryColor),
                  onPressed: () => {Get.back()},
                ),
                flexibleSpace: FlexibleSpaceBar(
                    collapseMode: CollapseMode.parallax,
                    background:
                        Container(
                          width: double.infinity,
                          decoration: new BoxDecoration(
                            gradient: new LinearGradient(
                                colors: [
                                  (controller.category.value.color ?? Colors.grey)
                                      .withOpacity(1),
                                  (controller.category.value.color ?? Colors.grey)
                                      .withOpacity(0.2)
                                ],
                                begin: AlignmentDirectional.topStart,
                                //const FractionalOffset(1, 0),
                                end: AlignmentDirectional.bottomEnd,
                                stops: [0.1, 0.9],
                                tileMode: TileMode.clamp),
                            borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(5),
                                topRight: Radius.circular(5)),
                          ),
                          child:  controller.category.value.image != null  ?( ((controller.category.value.image?.url ?? '').toLowerCase().endsWith('.svg')
                              ? SvgPicture.network(
                                  controller.category.value.image?.url ?? '',
                                  color: controller.category.value.color,
                                )
                              : CachedNetworkImage(
                                  fit: BoxFit.cover,
                                  imageUrl: controller.category.value.image?.url ?? '',
                                  placeholder: (context, url) => Image.asset(
                                    'assets/img/loading.gif',
                                    fit: BoxFit.fitHeight,
                                  ),
                                  errorWidget: (context, url, error) =>
                                      Icon(Icons.error_outline),
                                ))):Container(
                              child: Image.asset(
                                'assets/img/providerimg.png',
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: 100,
                              ),

                          ),
                        ),

                   )
              ),
              SliverToBoxAdapter(
                child: Wrap(
                  children: [
                    AddressWidget().marginOnly(top:10),
                    HomeSearchBarWidget(),
                  ],
                ),
              ),
                SliverToBoxAdapter(
                  child: Wrap(
                  children: [
                    Container(
                      height: 60,
                      child: ListView(
                          primary: false,
                          shrinkWrap: true,
                          scrollDirection: Axis.horizontal,
                          children: List.generate(CategoryFilter.values.length,
                              (index) {
                            var _filter =  CategoryFilter.values.elementAt(index);
                            return Obx(() {
                              return Padding(
                                padding:
                                    const EdgeInsetsDirectional.only(start: 20),
                                child: RawChip(
                                  elevation: 0,
                                  label: Text(_filter.toString().tr),
                                  labelStyle: controller.isSelected(_filter)
                                      ? Get.textTheme.bodyMedium?.merge(TextStyle(
                                          color: Get.theme.primaryColor))
                                      : Get.textTheme.bodyMedium,
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 15),
                                  backgroundColor: Theme.of(context).focusColor.withOpacity(0.1),
                                  selectedColor: controller.category.value.color ?? Colors.grey,
                                  selected: controller.isSelected(_filter),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10)),
                                  showCheckmark: true,
                                  checkmarkColor: Get.theme.primaryColor,
                                  onSelected: (bool value) {
                                    controller.toggleSelected(_filter);
                                    controller.loadEServicesOfCategory(
                                        controller.category.value.id ?? '',
                                        filter: controller.selected.value);
                                  },
                                ),
                              );
                            });
                          })),
                    ),
                  ],
                ),
              ),
              SliverToBoxAdapter(
                child: Wrap(
                  children: [
                    ProvidersListWidget(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ])),
    );
  }
}
