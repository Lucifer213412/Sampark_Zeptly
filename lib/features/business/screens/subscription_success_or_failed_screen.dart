import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_app_bar.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_asset_image_widget.dart';
import 'package:zapitly_store_at_door/common/widgets/footer_view.dart';
import 'package:zapitly_store_at_door/common/widgets/menu_drawer.dart';
import 'package:zapitly_store_at_door/common/widgets/web_page_title_widget.dart';
import 'package:zapitly_store_at_door/features/auth/widgets/web_registration_stepper_widget.dart';
import 'package:zapitly_store_at_door/features/business/controllers/business_controller.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/helper/route_helper.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/util/styles.dart';

class SubscriptionSuccessOrFailedScreen extends StatefulWidget {
  final bool success;
  final bool fromSubscription;
  final int? storeId;
  const SubscriptionSuccessOrFailedScreen(
      {super.key,
      required this.success,
      required this.fromSubscription,
      this.storeId});

  @override
  State<SubscriptionSuccessOrFailedScreen> createState() =>
      _SubscriptionSuccessOrFailedScreenState();
}

class _SubscriptionSuccessOrFailedScreenState
    extends State<SubscriptionSuccessOrFailedScreen> {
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
    // Yahan initialization code likhen
  }

  @override
  Widget build(BuildContext context) {
    bool isDesktop = ResponsiveHelper.isDesktop(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        Get.offAllNamed(RouteHelper.getInitialRoute());
      },
      child: Scaffold(
        appBar: isDesktop
            ? CustomAppBar(
                lang: longitude,
                lat: latitude,
                address: prefs?.getString('name') ?? 'your_location',
                title: 'store_registration'.tr)
            : null,
        endDrawer: const MenuDrawer(),
        endDrawerEnableOpenDragGesture: false,
        body: SingleChildScrollView(
          child: FooterView(
            child: Column(children: [
              WebScreenTitleWidget(title: 'join_as_store'.tr),
              SizedBox(
                  width: Dimensions.webMaxWidth,
                  child: Center(
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                              height: isDesktop
                                  ? Dimensions.paddingSizeExtremeLarge
                                  : 0),
                          isDesktop
                              ? GetBuilder<BusinessController>(
                                  builder: (businessController) {
                                  return const SizedBox(
                                    width: Dimensions.webMaxWidth,
                                    child: RegistrationStepperWidget(
                                        status: 'complete'),
                                  );
                                })
                              : Padding(
                                  padding: const EdgeInsets.only(
                                    left: Dimensions.paddingSizeLarge,
                                    right: Dimensions.paddingSizeLarge,
                                    top: Dimensions.paddingSizeExtraOverLarge,
                                    bottom: Dimensions.paddingSizeLarge,
                                  ),
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'store_registration'.tr,
                                          style: robotoMedium.copyWith(
                                              fontSize:
                                                  Dimensions.fontSizeLarge),
                                        ),
                                        Text(
                                          widget.success
                                              ? 'registration_success'.tr
                                              : 'transaction_failed'.tr,
                                          style: robotoRegular.copyWith(
                                              fontSize:
                                                  Dimensions.fontSizeSmall,
                                              color:
                                                  Theme.of(context).hintColor),
                                        ),
                                        const SizedBox(
                                            height:
                                                Dimensions.paddingSizeSmall),
                                        LinearProgressIndicator(
                                          backgroundColor:
                                              Theme.of(context).disabledColor,
                                          minHeight: 2,
                                          value: widget.success ? 1 : 0.75,
                                        ),
                                      ]),
                                ),
                          SizedBox(
                              height: isDesktop
                                  ? Dimensions.paddingSizeExtraOverLarge
                                  : context.height * 0.2),
                          Container(
                            width: Dimensions.webMaxWidth,
                            padding: EdgeInsets.all(isDesktop ? 40 : 0),
                            decoration: isDesktop
                                ? BoxDecoration(
                                    color: Theme.of(context).cardColor,
                                    borderRadius: BorderRadius.circular(
                                        Dimensions.radiusDefault),
                                    boxShadow: const [
                                      BoxShadow(
                                          color: Colors.black12,
                                          spreadRadius: 1,
                                          blurRadius: 5)
                                    ],
                                  )
                                : null,
                            child: Column(children: [
                              CustomAssetImageWidget(
                                widget.success
                                    ? Images.checkGif
                                    : Images.cancelGif,
                                height: isDesktop ? 100 : 100,
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: Dimensions.paddingSizeLarge),
                                child: widget.success
                                    ? Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                            const SizedBox(
                                                height: Dimensions
                                                    .paddingSizeSmall),
                                            Text(
                                              '${'congratulations'.tr}!',
                                              style: robotoBold.copyWith(
                                                  fontSize: Dimensions
                                                      .fontSizeExtraLarge),
                                            ),
                                            const SizedBox(
                                                height: Dimensions
                                                    .paddingSizeSmall),
                                            SizedBox(
                                              width: isDesktop
                                                  ? 500
                                                  : context.width,
                                              child: RichText(
                                                textAlign: TextAlign.center,
                                                text: TextSpan(
                                                    style:
                                                        robotoRegular.copyWith(
                                                            color: Theme.of(
                                                                    context)
                                                                .hintColor,
                                                            height: 1.7),
                                                    children: [
                                                      TextSpan(
                                                          text: widget
                                                                  .fromSubscription
                                                              ? '${'subscription_success_message'.tr} '
                                                              : '${'commission_base_success_message'.tr} '),
                                                    ]),
                                              ),
                                            ),
                                            const SizedBox(
                                                height: Dimensions
                                                    .paddingSizeExtremeLarge),
                                            TextButton(
                                              onPressed: () => Get.offAllNamed(
                                                  RouteHelper
                                                      .getInitialRoute()),
                                              child: Text(
                                                'continue_to_home_page'.tr,
                                                style: robotoMedium.copyWith(
                                                    color: Theme.of(context)
                                                        .primaryColor,
                                                    fontSize: Dimensions
                                                        .fontSizeDefault,
                                                    decoration: TextDecoration
                                                        .underline,
                                                    decorationColor:
                                                        Theme.of(context)
                                                            .primaryColor),
                                              ),
                                            ),
                                          ])
                                    : Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                            const SizedBox(
                                                height: Dimensions
                                                    .paddingSizeLarge),
                                            Text(
                                              '${'transaction_failed'.tr}!',
                                              style: robotoBold.copyWith(
                                                  fontSize: Dimensions
                                                      .fontSizeExtraLarge),
                                            ),
                                            const SizedBox(
                                                height: Dimensions
                                                    .paddingSizeSmall),
                                            SizedBox(
                                              width: isDesktop
                                                  ? 500
                                                  : context.width,
                                              child: Text(
                                                'sorry_your_transaction_can_not_be_completed_please_choose_another_payment_method_or_try_again'
                                                    .tr,
                                                style: robotoRegular.copyWith(
                                                    color: Theme.of(context)
                                                        .hintColor,
                                                    fontSize: Dimensions
                                                        .fontSizeDefault),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                            const SizedBox(
                                                height: Dimensions
                                                    .paddingSizeDefault),
                                            TextButton(
                                              onPressed: () {
                                                // Get.toNamed(RouteHelper.getBusinessPlanRoute(widget.storeId));
                                              },
                                              child: Text(
                                                'try_again'.tr,
                                                style: robotoMedium.copyWith(
                                                    color: Theme.of(context)
                                                        .primaryColor,
                                                    fontSize: Dimensions
                                                        .fontSizeDefault,
                                                    decoration: TextDecoration
                                                        .underline,
                                                    decorationColor:
                                                        Theme.of(context)
                                                            .primaryColor),
                                              ),
                                            ),
                                          ]),
                              ),
                            ]),
                          ),
                        ]),
                  )),
            ]),
          ),
        ),
      ),
    );
  }
}
