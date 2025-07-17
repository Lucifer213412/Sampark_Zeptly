import 'dart:async';
import 'dart:developer';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/features/auth/widgets/auth_dialog_widget.dart';
import 'package:zapitly_store_at_door/features/cart/controllers/cart_controller.dart';
import 'package:zapitly_store_at_door/features/splash/controllers/splash_controller.dart';
import 'package:zapitly_store_at_door/common/controllers/theme_controller.dart';
import 'package:zapitly_store_at_door/features/location/domain/models/zone_response_model.dart';
import 'package:zapitly_store_at_door/features/auth/controllers/auth_controller.dart';
import 'package:zapitly_store_at_door/features/order/controllers/order_controller.dart';
import 'package:zapitly_store_at_door/helper/address_helper.dart';
import 'package:zapitly_store_at_door/helper/auth_helper.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/helper/route_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/util/styles.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_button.dart';
import 'package:zapitly_store_at_door/common/widgets/footer_view.dart';
import 'package:zapitly_store_at_door/common/widgets/menu_drawer.dart';
import 'package:zapitly_store_at_door/common/widgets/web_menu_bar.dart';
import 'package:zapitly_store_at_door/features/checkout/widgets/payment_failed_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OrderSuccessfulScreen extends StatefulWidget {
  final String? orderID;
  final String? contactPersonNumber;
  final bool? createAccount;
  final String guestId;
  const OrderSuccessfulScreen(
      {super.key,
      required this.orderID,
      this.contactPersonNumber,
      this.createAccount = false,
      required this.guestId});

  @override
  State<OrderSuccessfulScreen> createState() => _OrderSuccessfulScreenState();
}

class _OrderSuccessfulScreenState extends State<OrderSuccessfulScreen> {
  bool? _isCashOnDeliveryActive = false;
  String? orderId;
  SharedPreferences? prefs;
  Future<Map<String, String?>> fetchFullLocation() async {
    // Get the SharedPreferences instance
    prefs = await SharedPreferences.getInstance();

    // Retrieve the values stored in SharedPreferences
    String? id = prefs?.getString('id');
    String? name = prefs?.getString('name');
    String? latitude = prefs?.getString('latitude');
    String? zoneid = prefs?.getString('zoneid');
    String? country = prefs?.getString('country');
    String? state = prefs?.getString('state');
    String? city = prefs?.getString('city');
    String? pincode = prefs?.getString('pincode');
    String? address = prefs?.getString('address');
    String? createdat = prefs?.getString('createdat');
    String? updatedAt = prefs?.getString('updatedAt');
    String? distance = prefs?.getString('distance');
    log(" %%%%% iddddddddddd ${id} ${name} ${latitude}");
    // Return the values as a map
    return {
      'id': id,
      'name': name,
      'latitude': latitude,
      'zoneid': zoneid,
      'country': country,
      'state': state,
      'city': city,
      'pincode': pincode,
      'address': address,
      'createdat': createdat,
      'updatedAt': updatedAt,
      'distance': distance,
    };
  }

  void fetchLatLng() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    Map<String, String?> locationData = await fetchFullLocation();

    log("IDz: ${locationData['id']}");
    log("Namez: ${namez} ${locationData['name']}");

    log("Latitudez: ${locationData['latitude']}");
    log("Zone IDz: ${locationData['zoneid']}");
    log("Countryz: ${locationData['country']}");
    namez = locationData['name'];
    idz = locationData['id'];
    // Fetch the saved latitude and longitude
    latitude = prefs.getString('latitude');
    longitude = prefs.getString('longitude');
    log("tttttttttttttttttttttttttt ${latitude}");
    log("tttttttttttttttttttttttttt ${longitude}");

    if (latitude != null && longitude != null) {
      // locationchecksss(latitude, longitude);

      // await homelocationmarket(lat: latitude, long: longitude);
    }
    log("the lll ${latitude} ${longitude}");
    if (prefs.getString('latitude') == null ||
        prefs.getString('longitude') == null ||
        prefs.getString('name') == null ||
        prefs.getString('id') == null) {
      // getUserCurrentLocation();
    }
    setState(() {});
  }

  var idz;
  var namez;
  var latitude;
  var longitude;
  var notres = false;
  var store;
  var zoness;
  void fetchLonglat() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    Map<String, String?> locationData = await fetchFullLocation();

    log("IDz: ${locationData['id']}");
    log("Namez: ${namez} ${locationData['name']}");

    log("Latitudez: ${locationData['latitude']}");
    log("Zone IDz: ${locationData['zoneid']}");
    log("Countryz: ${locationData['country']}");
    namez = locationData['name'];
    idz = locationData['id'];
    // Fetch the saved latitude and longitude
    latitude = prefs.getString('latitude');
    longitude = prefs.getString('longitude');
    zoness = prefs?.getString('zoneid');

    log("tttttttttttttttttttttttttt ${latitude}");
    log("tttttttttttttttttttttttttt ${longitude}");

    if (latitude != null && longitude != null) {
      // locationchecksss(latitude, longitude);

      // await homelocationmarket(lat: latitude, long: longitude);
    }
    log("the lll ${latitude} ${longitude}");
    if (prefs.getString('latitude') == null ||
        prefs.getString('longitude') == null) {
      // getUserCurrentLocation();
    }
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    fetchLatLng();
    fetchLonglat();

    orderId = widget.orderID!;
    if (widget.orderID != null) {
      if (widget.orderID!.contains('?')) {
        var parts = widget.orderID!.split('?');
        String id = parts[0].trim();
        orderId = id;
      }
    }

    Get.find<OrderController>().trackOrder(orderId.toString(), null, false,
        contactNumber: widget.contactPersonNumber);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        await Get.offAllNamed(RouteHelper.getInitialRoute());
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).cardColor,
        appBar: ResponsiveHelper.isDesktop(context)
            ? WebMenuBar(
                num: "1",
                token: '${prefs?.getString(AppConstants.token)}',
                zones: zoness,
                lang: longitude,
                lat: latitude,
                address: prefs?.getString('name') ?? '',
              )
            : null,
        endDrawer: const MenuDrawer(),
        endDrawerEnableOpenDragGesture: false,
        body: GetBuilder<OrderController>(builder: (orderController) {
          double total = 0;
          bool success = true;
          bool parcel = false;

          double? maximumCodOrderAmount;
          if (orderController.trackModel != null) {
            total = ((orderController.trackModel!.orderAmount! / 100) *
                Get.find<SplashController>()
                    .configModel!
                    .loyaltyPointItemPurchasePoint!);
            success = orderController.trackModel!.paymentStatus == 'paid' ||
                orderController.trackModel!.paymentMethod ==
                    'cash_on_delivery' ||
                orderController.trackModel!.paymentMethod == 'partial_payment';
            parcel = orderController.trackModel!.paymentMethod == 'parcel';
            for (ZoneData zData
                in AddressHelper.getUserAddressFromSharedPref()!.zoneData!) {
              for (Modules m in zData.modules!) {
                if (m.id == Get.find<SplashController>().module!.id) {
                  maximumCodOrderAmount = m.pivot!.maximumCodOrderAmount;
                  break;
                }
              }
              if (zData.id ==
                  AddressHelper.getUserAddressFromSharedPref()!.zoneId) {
                _isCashOnDeliveryActive = zData.cashOnDelivery;
              }
            }

            if (!success &&
                !Get.isDialogOpen! &&
                orderController.trackModel!.orderStatus != 'canceled' &&
                Get.currentRoute.startsWith(RouteHelper.orderSuccess)) {
              Future.delayed(const Duration(seconds: 1), () {
                Get.dialog(
                  WillPopScope(
                    onWillPop: () async => false, // Disable back button
                    child: PaymentFailedDialog(
                      orderID: orderId,
                      isCashOnDelivery: _isCashOnDeliveryActive,
                      orderAmount: total,
                      maxCodOrderAmount: maximumCodOrderAmount,
                      orderType: parcel ? 'parcel' : 'delivery',
                      guestId: widget.guestId,
                    ),
                  ),
                  barrierDismissible: false, // Disable tap outside to close
                );
              });
            }
          }

          return orderController.trackModel != null
              ? Center(
                  child: SingleChildScrollView(
                    child: FooterView(
                        child: SizedBox(
                            width: Dimensions.webMaxWidth,
                            child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                      success ? Images.checked : Images.warning,
                                      width: 100,
                                      height: 100),
                                  const SizedBox(
                                      height: Dimensions.paddingSizeLarge),
                                  success
                                      ? Text(
                                          success
                                              ? parcel
                                                  ? 'you_placed_the_parcel_request_successfully'
                                                      .tr
                                                  : 'you_placed_the_order_successfully'
                                                      .tr
                                              : ''.tr,
                                          style: robotoMedium.copyWith(
                                              fontSize:
                                                  Dimensions.fontSizeLarge),
                                        )
                                      : CircularProgressIndicator(),
                                  const SizedBox(
                                      height: Dimensions.paddingSizeSmall),
                                  widget.createAccount!
                                      ? Padding(
                                          padding: const EdgeInsets.only(
                                              bottom:
                                                  Dimensions.paddingSizeSmall),
                                          child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  'and_create_account_successfully'
                                                      .tr,
                                                  style: robotoMedium,
                                                ),
                                                InkWell(
                                                  onTap: () {
                                                    if (ResponsiveHelper
                                                        .isDesktop(context)) {
                                                      Get.dialog(const Center(
                                                          child:
                                                              AuthDialogWidget(
                                                                  exitFromApp:
                                                                      false,
                                                                  backFromThis:
                                                                      false)));
                                                    } else {
                                                      Get.toNamed(RouteHelper
                                                          .getSignInRoute(
                                                              RouteHelper
                                                                  .splash));
                                                    }
                                                  },
                                                  child: Padding(
                                                    padding: const EdgeInsets
                                                        .all(Dimensions
                                                            .paddingSizeExtraSmall),
                                                    child: Text('sign_in'.tr,
                                                        style: robotoMedium
                                                            .copyWith(
                                                                color: Theme.of(
                                                                        context)
                                                                    .primaryColor)),
                                                  ),
                                                ),
                                              ]),
                                        )
                                      : const SizedBox(),
                                  AuthHelper.isGuestLoggedIn()
                                      ? SelectableText(
                                          '${'order_id'.tr}: $orderId',
                                          style: robotoMedium.copyWith(
                                              fontSize:
                                                  Dimensions.fontSizeLarge,
                                              color: Theme.of(context)
                                                  .primaryColor),
                                        )
                                      : const SizedBox(),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: Dimensions.paddingSizeLarge,
                                        vertical: Dimensions.paddingSizeSmall),
                                    child: success
                                        ? Text(
                                            success
                                                ? parcel
                                                    ? 'your_parcel_request_is_placed_successfully'
                                                        .tr
                                                    : 'your_order_is_placed_successfully'
                                                        .tr
                                                : 'your_order_is_failed_to_place_because'
                                                    .tr,
                                            style: robotoMedium.copyWith(
                                                fontSize:
                                                    Dimensions.fontSizeSmall,
                                                color: Theme.of(context)
                                                    .disabledColor),
                                            textAlign: TextAlign.center,
                                          )
                                        : SizedBox(),
                                  ),
                                  ResponsiveHelper.isDesktop(context) &&
                                          (success &&
                                              Get.find<SplashController>()
                                                      .configModel!
                                                      .loyaltyPointStatus ==
                                                  1 &&
                                              total.floor() > 0) &&
                                          AuthHelper.isLoggedIn()
                                      ? Column(children: [
                                          Image.asset(
                                              Get.find<ThemeController>()
                                                      .darkTheme
                                                  ? Images.congratulationDark
                                                  : Images.congratulationLight,
                                              width: 150,
                                              height: 150),
                                          Text('congratulations'.tr,
                                              style: robotoMedium.copyWith(
                                                  fontSize: Dimensions
                                                      .fontSizeLarge)),
                                          const SizedBox(
                                              height:
                                                  Dimensions.paddingSizeSmall),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: Dimensions
                                                    .paddingSizeLarge),
                                            child: Text(
                                              '${'you_have_earned'.tr} ${total.floor().toString()} ${'points_it_will_add_to'.tr}',
                                              style: robotoRegular.copyWith(
                                                  fontSize:
                                                      Dimensions.fontSizeLarge,
                                                  color: Theme.of(context)
                                                      .disabledColor),
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        ])
                                      : const SizedBox.shrink(),
                                  const SizedBox(height: 30),
                                  Padding(
                                    padding: const EdgeInsets.all(
                                        Dimensions.paddingSizeSmall),
                                    child: success
                                        ? CustomButton(
                                            width: ResponsiveHelper.isDesktop(
                                                    context)
                                                ? 300
                                                : double.infinity,
                                            buttonText: 'back_to_home'.tr,
                                            onPressed: () {
                                              log("the order type is the ${orderController.trackModel!.paymentStatus}");
                                              log("the order type  payment is the  ${orderController.trackModel!.paymentMethod}");
                                              if (success) {
                                                log("the payment is the rao sabh is the ${success} and the parcel is the ${parcel}");

                                                // if (parcel) {
                                                log("the payment is the rao sabh is the ${success} and the parcel is the ${parcel}");
                                                Get.find<CartController>()
                                                    .clearCartList();
                                                // }
                                              }
                                              if (orderController.trackModel!
                                                          .paymentStatus ==
                                                      'paid' &&
                                                  orderController.trackModel!
                                                          .paymentMethod ==
                                                      "razor_pay") {
                                                Get.find<CartController>()
                                                    .clearCartList();
                                              }
                                              if (AuthHelper.isLoggedIn()) {
                                                Get.find<AuthController>()
                                                    .saveEarningPoint(total
                                                        .toStringAsFixed(0));
                                              }
                                              Get.offAllNamed(RouteHelper
                                                  .getInitialRoute());
                                            })
                                        : SizedBox(),
                                  ),
                                ]))),
                  ),
                )
              : const Center(child: CircularProgressIndicator());
        }),
      ),
    );
  }
}
