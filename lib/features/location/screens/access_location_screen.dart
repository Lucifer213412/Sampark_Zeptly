import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/common/widgets/address_widget.dart';
import 'package:zapitly_store_at_door/features/location/controllers/location_controller.dart';
import 'package:zapitly_store_at_door/features/address/controllers/address_controller.dart';
import 'package:zapitly_store_at_door/features/address/domain/models/address_model.dart';
import 'package:zapitly_store_at_door/features/location/domain/models/zone_response_model.dart';
import 'package:zapitly_store_at_door/helper/address_helper.dart';
import 'package:zapitly_store_at_door/helper/auth_helper.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/helper/route_helper.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/util/styles.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_app_bar.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_button.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_loader.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_snackbar.dart';
import 'package:zapitly_store_at_door/common/widgets/footer_view.dart';
import 'package:zapitly_store_at_door/common/widgets/menu_drawer.dart';
import 'package:zapitly_store_at_door/common/widgets/no_data_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zapitly_store_at_door/features/location/screens/pick_map_screen.dart';
import 'package:zapitly_store_at_door/features/location/screens/web_landing_page.dart';

class AccessLocationScreen extends StatefulWidget {
  final bool fromSignUp;
  final bool fromHome;
  final String? route;
  const AccessLocationScreen(
      {super.key,
      required this.fromSignUp,
      required this.fromHome,
      required this.route});

  @override
  State<AccessLocationScreen> createState() => _AccessLocationScreenState();
}

class _AccessLocationScreenState extends State<AccessLocationScreen> {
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

  bool _canExit = GetPlatform.isWeb ? true : false;

  @override
  void initState() {
    super.initState();
    fetchLatLng();
    fetchLonglat();
    if (AuthHelper.isLoggedIn()) {
      Get.find<AddressController>().getAddressList();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) async {
        if (_canExit) {
          if (GetPlatform.isAndroid) {
            SystemNavigator.pop();
          } else if (GetPlatform.isIOS) {
            exit(0);
          } else {
            Navigator.pushNamed(context, RouteHelper.getInitialRoute());
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('back_press_again_to_exit'.tr,
                style: const TextStyle(color: Colors.white)),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
            margin: const EdgeInsets.all(Dimensions.paddingSizeSmall),
          ));
          _canExit = true;
          Timer(const Duration(seconds: 2), () {
            _canExit = false;
          });
        }
      },
      child: Scaffold(
        appBar: CustomAppBar(
            lang: longitude,
            lat: latitude,
            address: prefs?.getString('name') ?? 'your_location',
            title: 'set_location'.tr,
            backButton: widget.fromHome),
        endDrawer: const MenuDrawer(),
        endDrawerEnableOpenDragGesture: false,
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: SafeArea(
            child: Padding(
          padding: ResponsiveHelper.isDesktop(context)
              ? EdgeInsets.zero
              : const EdgeInsets.all(Dimensions.paddingSizeSmall),
          child: GetBuilder<AddressController>(builder: (locationController) {
            bool isLoggedIn = AuthHelper.isLoggedIn();
            return (ResponsiveHelper.isDesktop(context) &&
                    AddressHelper.getUserAddressFromSharedPref() == null)
                ? Center(
                    child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: FooterView(
                        child: SizedBox(
                            width: 700,
                            child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(Images.deliveryLocation,
                                      height: 220),
                                  const SizedBox(
                                      height: Dimensions.paddingSizeLarge),
                                  Text('find_stores_and_items'.tr.toUpperCase(),
                                      textAlign: TextAlign.center,
                                      style: robotoMedium.copyWith(
                                          fontSize:
                                              Dimensions.fontSizeExtraLarge)),
                                  Padding(
                                    padding: const EdgeInsets.all(
                                        Dimensions.paddingSizeLarge),
                                    child: Text(
                                      'by_allowing_location_access'.tr,
                                      textAlign: TextAlign.center,
                                      style: robotoRegular.copyWith(
                                          fontSize: Dimensions.fontSizeSmall,
                                          color:
                                              Theme.of(context).disabledColor),
                                    ),
                                  ),
                                  const SizedBox(
                                      height: Dimensions.paddingSizeLarge),
                                  Padding(
                                    padding: ResponsiveHelper.isWeb()
                                        ? EdgeInsets.zero
                                        : const EdgeInsets.symmetric(
                                            horizontal:
                                                Dimensions.paddingSizeLarge),
                                    child: BottomButton(
                                        fromSignUp: widget.fromSignUp,
                                        route: widget.route),
                                  ),
                                ]))),
                  ))
                : isLoggedIn
                    ? Column(children: [
                        Expanded(
                            child: SingleChildScrollView(
                          child: FooterView(
                              child: Column(
                                  mainAxisAlignment:
                                      (locationController.addressList != null &&
                                              locationController
                                                  .addressList!.isNotEmpty)
                                          ? MainAxisAlignment.start
                                          : MainAxisAlignment.center,
                                  children: [
                                locationController.addressList != null
                                    ? locationController.addressList!.isNotEmpty
                                        ? ListView.builder(
                                            physics:
                                                const NeverScrollableScrollPhysics(),
                                            shrinkWrap: true,
                                            itemCount: locationController
                                                .addressList!.length,
                                            itemBuilder: (context, index) {
                                              return Center(
                                                  child: SizedBox(
                                                      width: 700,
                                                      child: AddressWidget(
                                                        address:
                                                            locationController
                                                                    .addressList![
                                                                index],
                                                        fromAddress: false,
                                                        onTap: () {
                                                          Get.dialog(
                                                              const CustomLoaderWidget(),
                                                              barrierDismissible:
                                                                  false);
                                                          AddressModel address =
                                                              locationController
                                                                      .addressList![
                                                                  index];
                                                          Get.find<
                                                                  LocationController>()
                                                              .saveAddressAndNavigate(
                                                            address,
                                                            widget.fromSignUp,
                                                            widget.route,
                                                            widget.route !=
                                                                null,
                                                            ResponsiveHelper
                                                                .isDesktop(
                                                                    context),
                                                          );
                                                        },
                                                      )));
                                            },
                                          )
                                        : NoDataScreen(
                                            text: 'no_saved_address_found'.tr)
                                    : const Center(
                                        child: CircularProgressIndicator()),
                                const SizedBox(
                                    height: Dimensions.paddingSizeLarge),
                                ResponsiveHelper.isDesktop(context)
                                    ? BottomButton(
                                        fromSignUp: widget.fromSignUp,
                                        route: widget.route)
                                    : const SizedBox(),
                              ])),
                        )),
                        ResponsiveHelper.isDesktop(context)
                            ? const SizedBox()
                            : BottomButton(
                                fromSignUp: widget.fromSignUp,
                                route: widget.route),
                      ])
                    : Center(
                        child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: FooterView(
                            child: SizedBox(
                                width: 700,
                                child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Image.asset(Images.deliveryLocation,
                                          height: 220),
                                      const SizedBox(
                                          height: Dimensions.paddingSizeLarge),
                                      Text(
                                          'find_stores_and_items'
                                              .tr
                                              .toUpperCase(),
                                          textAlign: TextAlign.center,
                                          style: robotoMedium.copyWith(
                                              fontSize: Dimensions
                                                  .fontSizeExtraLarge)),
                                      Padding(
                                        padding: const EdgeInsets.all(
                                            Dimensions.paddingSizeLarge),
                                        child: Text(
                                          'by_allowing_location_access'.tr,
                                          textAlign: TextAlign.center,
                                          style: robotoRegular.copyWith(
                                              fontSize:
                                                  Dimensions.fontSizeSmall,
                                              color: Theme.of(context)
                                                  .disabledColor),
                                        ),
                                      ),
                                      const SizedBox(
                                          height: Dimensions.paddingSizeLarge),
                                      Padding(
                                        padding: ResponsiveHelper.isWeb()
                                            ? EdgeInsets.zero
                                            : const EdgeInsets.symmetric(
                                                horizontal: Dimensions
                                                    .paddingSizeLarge),
                                        child: BottomButton(
                                            fromSignUp: widget.fromSignUp,
                                            route: widget.route),
                                      ),
                                    ]))),
                      ));
          }),
        )),
      ),
    );
  }
}

class BottomButton extends StatelessWidget {
  final bool fromSignUp;
  final String? route;
  const BottomButton(
      {super.key, required this.fromSignUp, required this.route});

  @override
  Widget build(BuildContext context) {
    return Center(
        child: SizedBox(
            width: 700,
            child: Column(children: [
              CustomButton(
                buttonText: 'user_current_location'.tr,
                onPressed: () async {
                  Get.find<LocationController>().checkPermission(() async {
                    Get.dialog(const CustomLoaderWidget(),
                        barrierDismissible: false);
                    AddressModel address = await Get.find<LocationController>()
                        .getCurrentLocation(true);
                    ZoneResponseModel response =
                        await Get.find<LocationController>().getZone(
                            address.latitude, address.longitude, false);
                    if (response.isSuccess) {
                      Get.find<LocationController>().saveAddressAndNavigate(
                        address,
                        fromSignUp,
                        route,
                        route != null,
                        ResponsiveHelper.isDesktop(Get.context),
                      );
                    } else {
                      Get.back();
                      if (ResponsiveHelper.isDesktop(Get.context)) {
                        showGeneralDialog(
                            context: Get.context!,
                            pageBuilder: (_, __, ___) {
                              return SizedBox(
                                  height: 300,
                                  width: 300,
                                  child: PickMapScreen(
                                      fromSignUp: fromSignUp,
                                      canRoute: route != null,
                                      fromAddAddress: false,
                                      route:
                                          route ?? RouteHelper.accessLocation));
                            });
                      } else {
                        Get.toNamed(RouteHelper.getPickMapRoute(
                            route ?? RouteHelper.accessLocation,
                            route != null));
                        showCustomSnackBar(
                            'service_not_available_in_current_location'.tr);
                      }
                    }
                  });
                },
                icon: Icons.my_location,
              ),
              const SizedBox(height: Dimensions.paddingSizeSmall),
              // TextButton(
              //   style: TextButton.styleFrom(
              //     shape: RoundedRectangleBorder(
              //       side: BorderSide(
              //           width: 1, color: Theme.of(context).primaryColor),
              //       borderRadius:
              //           BorderRadius.circular(Dimensions.radiusDefault),
              //     ),
              //     minimumSize: const Size(Dimensions.webMaxWidth, 50),
              //     padding: EdgeInsets.zero,
              //   ),
              //   onPressed: () {
              //     if (ResponsiveHelper.isDesktop(Get.context)) {
              //       showGeneralDialog(
              //           context: Get.context!,
              //           pageBuilder: (_, __, ___) {
              //             return SizedBox(
              //                 height: 300,
              //                 width: 300,
              //                 child: PickMapScreen(
              //                     fromSignUp: fromSignUp,
              //                     canRoute: route != null,
              //                     fromAddAddress: false,
              //                     route: route ?? RouteHelper.accessLocation));
              //           });
              //     } else {
              //       Get.toNamed(RouteHelper.getPickMapRoute(
              //         route ??
              //             (fromSignUp
              //                 ? RouteHelper.signUp
              //                 : RouteHelper.accessLocation),
              //         route != null,
              //       ));
              //     }
              //   },
              //   child:
              //       Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              //     Padding(
              //       padding: const EdgeInsets.only(
              //           right: Dimensions.paddingSizeExtraSmall),
              //       child:
              //           Icon(Icons.map, color: Theme.of(context).primaryColor),
              //     ),
              //     Text('set_from_map'.tr,
              //         textAlign: TextAlign.center,
              //         style: robotoBold.copyWith(
              //           color: Theme.of(context).primaryColor,
              //           fontSize: Dimensions.fontSizeLarge,
              //         )),
              //   ]),
              // ),
            ])));
  }
}
