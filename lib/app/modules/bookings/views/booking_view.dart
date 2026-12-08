import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:url_launcher/url_launcher.dart';
import '../../../../common/ui.dart';
import '../../../models/booking_model.dart';
import '../../../providers/laravel_provider.dart';
import '../controllers/booking_controller.dart';
import '../widgets/booking_actions_widget.dart';
import '../widgets/booking_adjustment_card_widget.dart';
import '../widgets/booking_row_widget.dart';
import '../widgets/booking_status_timeline_widget.dart';
import '../widgets/booking_til_widget.dart';
import '../widgets/booking_title_bar_widget.dart';
import 'package:auto_size_text/auto_size_text.dart';

class BookingView extends GetView<BookingController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: BookingActionsWidget(),
      body: RefreshIndicator(
          onRefresh: () async {
            Get.find<LaravelApiClient>().forceRefresh();
            controller.refreshBooking(showMessage: true);
            Get.find<LaravelApiClient>().unForceRefresh();
          },
          child: CustomScrollView(
            primary: true,
            shrinkWrap: false,
            slivers: <Widget>[
              SliverAppBar(
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                expandedHeight: 370,
                elevation: 0,
                // pinned: true,
                floating: true,
                iconTheme: IconThemeData(color: Get.theme.primaryColor),
                centerTitle: true,
                automaticallyImplyLeading: false,
                leading: new IconButton(
                  icon: new Icon(Icons.arrow_back_ios,
                      color: Get.theme.hintColor),
                  onPressed: () => {Get.back()},
                ),
                bottom: buildBookingTitleBarWidget(controller.booking),
                flexibleSpace: FlexibleSpaceBar(
                  collapseMode: CollapseMode.parallax,
                  background: Obx(() {
                    return GoogleMap(
                      compassEnabled: false,
                      scrollGesturesEnabled: false,
                      tiltGesturesEnabled: false,
                      myLocationEnabled: false,
                      myLocationButtonEnabled: false,
                      zoomControlsEnabled: false,
                      zoomGesturesEnabled: false,
                      mapToolbarEnabled: false,
                      rotateGesturesEnabled: false,

                      mapType: MapType.normal,
                      initialCameraPosition:
                      CameraPosition(target: LatLng(0, 0)),
                      markers: Set.from(controller.allMarkers),
                      onMapCreated: (GoogleMapController _con) {
                        controller.mapController = _con;
                      },
                    );
                  }),
                ).marginOnly(bottom: 60),
              ),
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Obx(() {
                      return buildContactCustomer(controller.booking.value);
                    }),
                    BookingAdjustmentCardWidget(),
                    // Status timeline
                    Obx(() {
                      if (controller.booking.value.status == null)
                        return SizedBox();
                      return BookingStatusTimelineWidget(
                          booking: controller.booking.value);
                    }),
                    Obx(() {
                      if (controller.booking.value.status == null)
                        return SizedBox();
                      else
                        return BookingTilWidget(
                          title: Text("Booking Details".tr,
                              style: Get.textTheme.titleSmall),
                          actions: [
                            Text("#" + (controller.booking.value.id ?? ''),
                                style: Get.textTheme.titleSmall)
                          ],
                          content: Column(
                            children: [
                              BookingRowWidget(
                                  description: "Payment Status".tr,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.only(
                                            right: 12,
                                            left: 12,
                                            top: 6,
                                            bottom: 6),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.all(
                                              Radius.circular(5)),
                                          color: Get.theme.focusColor
                                              .withOpacity(0.1),
                                        ),
                                        child: Text(
                                          controller.booking.value.payment
                                              ?.paymentStatus?.status ??
                                              "Not Paid".tr,
                                          style: TextStyle(
                                              color: Get.theme.hintColor),
                                        ),
                                      ),
                                    ],
                                  ),
                                  hasDivider: true),
                              if (controller
                                  .booking.value.payment?.paymentMethod !=
                                  null)
                                BookingRowWidget(
                                    description: "Payment Method".tr,
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.only(
                                              right: 12,
                                              left: 12,
                                              top: 6,
                                              bottom: 6),
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.all(
                                                Radius.circular(5)),
                                            color: Get.theme.focusColor
                                                .withOpacity(0.1),
                                          ),
                                          child: Text(
                                            controller.booking.value.payment
                                                ?.paymentMethod
                                                ?.getName() ?? '',
                                            style: TextStyle(
                                                color: Get.theme.hintColor),
                                          ),
                                        ),
                                      ],
                                    ),
                                    hasDivider: true),
                              if (controller.booking.value.recurrence != null && (controller.booking.value.recurrence?.isNotEmpty ?? false))
                                BookingRowWidget(
                                  description: "Recurrence".tr,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.all(Radius.circular(20)),
                                          color: Colors.blue.withOpacity(0.15),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.repeat, size: 14, color: Colors.blue),
                                            SizedBox(width: 4),
                                            Text(
                                              (controller.booking.value.recurrence ?? '')[0].toUpperCase() + (controller.booking.value.recurrence ?? '').substring(1),
                                              style: TextStyle(color: Colors.blue, fontSize: 12, fontWeight: FontWeight.w600),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  hasDivider: true,
                                ),
                              BookingRowWidget(
                                description: "Hint".tr,
                                child: Ui.removeHtml(
                                    controller.booking.value.hint ?? '',
                                    alignment: Alignment.centerRight),
                              ),
                            ],
                          ),
                        );
                    }),
                    Obx(() {
                      if (controller.booking.value.duration == null)
                        return SizedBox();
                      else
                        return BookingTilWidget(
                          title: Text("Booking Date & Time".tr,
                              style: Get.textTheme.titleSmall),
                          actions: [
                            Container(
                              padding: const EdgeInsets.only(
                                  right: 12, left: 12, top: 6, bottom: 6),
                              decoration: BoxDecoration(
                                borderRadius:
                                BorderRadius.all(Radius.circular(5)),
                                color: Get.theme.focusColor.withOpacity(0.1),
                              ),
                              child: Obx(() {
                                return Text(
                                  controller.getTime(),
                                  style: Get.textTheme.bodyMedium,
                                );
                              }),
                            )
                          ],
                          content: Obx(() {
                            return Column(
                              children: [
                                if (controller.booking.value.bookingAt != null)
                                  BookingRowWidget(
                                      description: "Booking At".tr,
                                      child: Align(
                                          alignment: Alignment.centerRight,
                                          child: Text(
                                            DateFormat('d, MMMM y  HH:mm',
                                                Get.locale.toString())
                                                .format(controller
                                                .booking.value.bookingAt ?? DateTime.now()),
                                            style: Get.textTheme.bodySmall,
                                            textAlign: TextAlign.end,
                                          )),
                                      hasDivider:
                                      controller.booking.value.startAt !=
                                          null ||
                                          controller.booking.value.endsAt !=
                                              null),
                                if (controller.booking.value.startAt != null)
                                  BookingRowWidget(
                                      description: "Started At".tr,
                                      child: Align(
                                          alignment: Alignment.centerRight,
                                          child: Text(
                                            DateFormat('d, MMMM y  HH:mm',
                                                Get.locale.toString())
                                                .format(controller
                                                .booking.value.startAt ?? DateTime.now()),
                                            style: Get.textTheme.bodySmall,
                                            textAlign: TextAlign.end,
                                          )),
                                      hasDivider: false),
                                if (controller.booking.value.endsAt != null)
                                  BookingRowWidget(
                                    description: "Ended At".tr,
                                    child: Align(
                                        alignment: Alignment.centerRight,
                                        child: Text(
                                          DateFormat('d, MMMM y  HH:mm',
                                              Get.locale.toString())
                                              .format(controller
                                              .booking.value.endsAt ?? DateTime.now()),
                                          style: Get.textTheme.bodySmall,
                                          textAlign: TextAlign.end,
                                        )),
                                  ),
                              ],
                            );
                          }),
                        );
                    }),
                    Obx(() {
                      if (controller.booking.value.eService == null)
                        return SizedBox();
                      else
                        return BookingTilWidget(
                          title: Text("Pricing".tr,
                              style: Get.textTheme.titleSmall),
                          content: Column(
                            children: [
                              BookingRowWidget(
                                  descriptionFlex: 2,
                                  valueFlex: 1,
                                  description:
                                  controller.booking.value.eService?.name ?? '',
                                  child: Align(
                                    alignment: Alignment.centerRight,
                                    child: Ui.getPrice(
                                        controller
                                            .booking.value.eService?.getPrice ?? 0.0,
                                        style: Get.textTheme.titleSmall),
                                  ),
                                  hasDivider: true),
                              Column(
                                children: List.generate(
                                    controller.booking.value.options?.length ?? 0,
                                        (index) {
                                      var _option = controller.booking.value.options!
                                          .elementAt(index);
                                      return BookingRowWidget(
                                          descriptionFlex: 2,
                                          valueFlex: 1,
                                          description: _option.name,
                                          child: Align(
                                            alignment: Alignment.centerRight,
                                            child: Ui.getPrice(_option.price ?? 0.0,
                                                style: Get.textTheme.bodyLarge),
                                          ),
                                          hasDivider: ((controller.booking.value
                                              .options?.length ?? 0) -
                                              1) ==
                                              index);
                                    }),
                              ),
                              if (controller.booking.value.eService?.priceUnit ==
                                  'fixed')
                                BookingRowWidget(
                                    description: "Quantity".tr,
                                    child: Align(
                                      alignment: Alignment.centerRight,
                                      child: Text(
                                        "x" +
                                            (controller.booking.value.quantity?.toString() ?? '0') +
                                            " " +
                                            (controller.booking.value.eService?.quantityUnit ?? '').tr,
                                        style: Get.textTheme.bodyMedium,
                                      ),
                                    ),
                                    hasDivider: true),
                              Column(
                                children: List.generate(
                                    controller.booking.value.taxes?.length ?? 0,
                                        (index) {
                                      var _tax = controller.booking.value.taxes!
                                          .elementAt(index);
                                      return BookingRowWidget(
                                          description: _tax.name,
                                          child: Align(
                                            alignment: Alignment.centerRight,
                                            child: _tax.type == 'percent'
                                                ? Text(_tax.value.toString() + '%',
                                                style: Get.textTheme.bodyLarge)
                                                : Ui.getPrice(
                                              _tax.value ?? 0.0,
                                              style: Get.textTheme.bodyLarge,
                                            ),
                                          ),
                                          hasDivider: ((controller
                                              .booking.value.taxes?.length ?? 0) -
                                              1) ==
                                              index);
                                    }),
                              ),
                              Obx(() {
                                return BookingRowWidget(
                                  description: "Tax Amount".tr,
                                  child: Align(
                                    alignment: Alignment.centerRight,
                                    child: Ui.getPrice(
                                        controller.booking.value
                                            .getTaxesValue(),
                                        style: Get.textTheme.titleSmall),
                                  ),
                                  hasDivider: false,
                                );
                              }),
                              Obx(() {
                                return BookingRowWidget(
                                    description: "Subtotal".tr,
                                    child: Align(
                                      alignment: Alignment.centerRight,
                                      child: Ui.getPrice(
                                          controller.booking.value
                                              .getSubtotal(),
                                          style: Get.textTheme.titleSmall),
                                    ),
                                    hasDivider: true);
                              }),
                              if ((controller.booking.value.coupon?.discount ??
                                  0) >
                                  0)
                                BookingRowWidget(
                                    description: "Coupon".tr,
                                    child: Align(
                                      alignment: Alignment.centerRight,
                                      child: Wrap(
                                        children: [
                                          Text(' - ',
                                              style: Get.textTheme.bodyLarge),
                                          Ui.getPrice(
                                              controller.booking.value.coupon
                                                  ?.discount ?? 0.0,
                                              style: Get.textTheme.bodyLarge,
                                              unit: controller
                                                  .booking
                                                  .value
                                                  .coupon
                                                  ?.discountType ==
                                                  'percent'
                                                  ? "%"
                                                  : null),
                                        ],
                                      ),
                                    ),
                                    hasDivider: true),
                              Obx(() {
                                return BookingRowWidget(
                                  description: "Total Amount".tr,
                                  child: Align(
                                    alignment: Alignment.centerRight,
                                    child: Ui.getPrice(
                                        controller.booking.value.getTotal(),
                                        style: Get.textTheme.titleLarge),
                                  ),
                                );
                              }),
                            ],
                          ),
                        );
                    })
                  ],
                ),
              ),
            ],
          )),
    );
  }

  BookingTitleBarWidget buildBookingTitleBarWidget(Rx<Booking> _booking) {
    return BookingTitleBarWidget(
      title: Obx(() {
        return Row(
          children: [
            Flexible(
              fit: FlexFit.tight,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AutoSizeText(
                    _booking.value.eService?.name ?? '',
                    style:
                    Get.textTheme.headlineMedium?.merge(TextStyle(height: 1.1)),
                    overflow: TextOverflow.fade,
                  ),
                  Row(
                    children: [
                      Icon(Icons.person_outline, color: Get.theme.focusColor),
                      SizedBox(width: 8),
                      AutoSizeText(
                        _booking.value.eProvider?.name ?? '',
                        style: Get.textTheme.bodyLarge,
                        maxLines: 1,
                        overflow: TextOverflow.fade,
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(Icons.place_outlined, color: Get.theme.focusColor),
                      SizedBox(width: 8),
                      Expanded(
                        child: AutoSizeText(
                            _booking.value.address?.address ?? '',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Get.textTheme.bodyLarge),
                      ),
                    ],
                    // spacing: 8,
                    // crossAxisAlignment: WrapCrossAlignment.center,
                  ),
                ],
              ),
            ),
            if (_booking.value.bookingAt == null)
              Container(
                width: 80,
                child: SizedBox.shrink(),
                decoration: BoxDecoration(
                  color: Get.theme.colorScheme.secondary.withOpacity(0.2),
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                ),
                padding: EdgeInsets.symmetric(horizontal: 5, vertical: 6),
              ),
            if (_booking.value.bookingAt != null)
              Container(
                width: 80,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                        DateFormat('HH:mm', Get.locale.toString())
                            .format(_booking.value.bookingAt ?? DateTime.now()),
                        maxLines: 1,
                        style: Get.textTheme.bodyMedium?.merge(
                          TextStyle(
                              color: Get.theme.colorScheme.secondary,
                              height: 1.4),
                        ),
                        softWrap: false,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.fade),
                    Text(
                        DateFormat('dd', Get.locale.toString())
                            .format(_booking.value.bookingAt ?? DateTime.now()),
                        maxLines: 1,
                        style: Get.textTheme.displaySmall?.merge(
                          TextStyle(
                              color: Get.theme.colorScheme.secondary,
                              height: 1),
                        ),
                        softWrap: false,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.fade),
                    Text(
                        DateFormat('MMM', Get.locale.toString())
                            .format(_booking.value.bookingAt ?? DateTime.now()),
                        maxLines: 1,
                        style: Get.textTheme.bodyMedium?.merge(
                          TextStyle(
                              color: Get.theme.colorScheme.secondary,
                              height: 1),
                        ),
                        softWrap: false,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.fade),
                  ],
                ),
                decoration: BoxDecoration(
                  color: Get.theme.colorScheme.secondary.withOpacity(0.2),
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                ),
                padding: EdgeInsets.symmetric(horizontal: 5, vertical: 6),
              ),
          ],
        );
      }),
    );
  }

  Container buildContactCustomer(Booking _booking) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: Ui.getBoxDecoration(),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Contact Customer".tr, style: Get.textTheme.titleSmall),
                Text('********954', style: Get.textTheme.bodySmall),
                // Text(_booking.user?.phoneNumber ?? '', style: Get.textTheme.bodySmall),
              ],
            ),
          ),
          Wrap(
            spacing: 5,
            children: [
              MaterialButton(
                onPressed: () {
                  launch("tel:${_booking.user?.phoneNumber ?? ''}");
                },
                height: 44,
                minWidth: 44,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                color: Get.theme.colorScheme.secondary.withOpacity(0.2),
                child: Icon(
                  Icons.phone_android_outlined,
                  color: Get.theme.colorScheme.secondary,
                ),
                elevation: 0,
              ),
              MaterialButton(
                onPressed: () {
                  controller.startChat();
                },
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                color: Get.theme.colorScheme.secondary.withOpacity(0.2),
                padding: EdgeInsets.zero,
                height: 44,
                minWidth: 44,
                child: Icon(
                  Icons.chat_outlined,
                  color: Get.theme.colorScheme.secondary,
                ),
                elevation: 0,
              ),
            ],
          )
        ],
      ),
    );
  }
}
