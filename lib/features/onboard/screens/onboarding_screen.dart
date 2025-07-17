import 'dart:developer';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/features/auth/controllers/auth_controller.dart';
import 'package:zapitly_store_at_door/features/location/controllers/location_controller.dart';
import 'package:zapitly_store_at_door/features/splash/controllers/splash_controller.dart';
import 'package:zapitly_store_at_door/features/onboard/controllers/onboard_controller.dart';
import 'package:zapitly_store_at_door/helper/address_helper.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/helper/route_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/styles.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_button.dart';
import 'package:zapitly_store_at_door/common/widgets/web_menu_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OnBoardingScreen extends StatefulWidget {
  const OnBoardingScreen({super.key});

  @override
  State<OnBoardingScreen> createState() => _OnBoardingScreenState();
}

class _OnBoardingScreenState extends State<OnBoardingScreen> {
  final PageController _pageController = PageController();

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

  void fetchlatlong() async {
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
    zoness = prefs?.getString('zoneid');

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

  var zoness;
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
  @override
  void initState() {
    super.initState();
    fetchLatLng();
    fetchlatlong();

    Get.find<OnBoardingController>().getOnBoardingList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ResponsiveHelper.isDesktop(context)
          ? WebMenuBar(
              lang: longitude,
              lat: latitude,
              num: "1",
              token: '${prefs?.getString(AppConstants.token)}',
              zones: zoness,
              address: prefs?.getString('name') ?? '',
            )
          : null,
      body: SafeArea(
        child: GetBuilder<OnBoardingController>(
          builder: (onBoardingController) {
            bool showIndicatorAndButton = onBoardingController.selectedIndex <
                onBoardingController.onBoardingList.length - 1;
            return onBoardingController.onBoardingList.isNotEmpty
                ? SafeArea(
                    child: Center(
                        child: SizedBox(
                            width: Dimensions.webMaxWidth,
                            child: Column(children: [
                              Expanded(
                                  child: PageView.builder(
                                itemCount:
                                    onBoardingController.onBoardingList.length,
                                controller: _pageController,
                                // physics: const BouncingScrollPhysics(),
                                itemBuilder: (context, index) {
                                  return Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        showIndicatorAndButton &&
                                                onBoardingController
                                                        .onBoardingList[index]
                                                        .imageUrl !=
                                                    ''
                                            ? Padding(
                                                padding: EdgeInsets.all(
                                                    context.height * 0.05),
                                                child: Image.asset(
                                                    onBoardingController
                                                        .onBoardingList[index]
                                                        .imageUrl,
                                                    height:
                                                        context.height * 0.4),
                                              )
                                            : const SizedBox(),
                                        Text(
                                          onBoardingController
                                              .onBoardingList[index].title,
                                          style: robotoMedium.copyWith(
                                              fontSize: context.height * 0.022),
                                          textAlign: TextAlign.center,
                                        ),
                                        SizedBox(
                                            height: context.height * 0.025),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal:
                                                  Dimensions.paddingSizeLarge),
                                          child: Text(
                                            onBoardingController
                                                .onBoardingList[index]
                                                .description,
                                            style: robotoRegular.copyWith(
                                                fontSize:
                                                    context.height * 0.015,
                                                color: Theme.of(context)
                                                    .disabledColor),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ]);
                                },
                                onPageChanged: (index) {
                                  onBoardingController.changeSelectIndex(index);
                                  if (onBoardingController.selectedIndex == 3) {
                                    _configureToRouteInitialPage();
                                  }
                                },
                              )),
                              showIndicatorAndButton
                                  ? Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: _pageIndicators(
                                          onBoardingController, context),
                                    )
                                  : const SizedBox(),
                              SizedBox(height: context.height * 0.05),
                              showIndicatorAndButton
                                  ? Padding(
                                      padding: const EdgeInsets.all(
                                          Dimensions.paddingSizeSmall),
                                      child: Row(children: [
                                        onBoardingController.selectedIndex == 2
                                            ? const SizedBox()
                                            : Expanded(
                                                child: CustomButton(
                                                  transparent: true,
                                                  onPressed: () {
                                                    _configureToRouteInitialPage();
                                                  },
                                                  buttonText: 'skip'.tr,
                                                ),
                                              ),
                                        Expanded(
                                          child: CustomButton(
                                            buttonText: onBoardingController
                                                        .selectedIndex !=
                                                    2
                                                ? 'next'.tr
                                                : 'get_started'.tr,
                                            onPressed: () {
                                              if (onBoardingController
                                                      .selectedIndex !=
                                                  2) {
                                                _pageController.nextPage(
                                                    duration: const Duration(
                                                        seconds: 1),
                                                    curve: Curves.ease);
                                              } else {
                                                _configureToRouteInitialPage();
                                              }
                                            },
                                          ),
                                        ),
                                      ]),
                                    )
                                  : const SizedBox(),
                            ]))),
                  )
                : const SizedBox();
          },
        ),
      ),
    );
  }

  List<Widget> _pageIndicators(
      OnBoardingController onBoardingController, BuildContext context) {
    List<Container> indicators = [];

    for (int i = 0; i < onBoardingController.onBoardingList.length - 1; i++) {
      indicators.add(
        Container(
          width: 7,
          height: 7,
          margin: const EdgeInsets.only(right: 10),
          decoration: BoxDecoration(
            color: i == onBoardingController.selectedIndex
                ? Theme.of(context).primaryColor
                : Theme.of(context).disabledColor,
            borderRadius: i == onBoardingController.selectedIndex
                ? BorderRadius.circular(50)
                : BorderRadius.circular(25),
          ),
        ),
      );
    }
    return indicators;
  }

  void _configureToRouteInitialPage() async {
    Get.find<SplashController>().disableIntro();
    await Get.find<AuthController>().guestLogin();
    if (AddressHelper.getUserAddressFromSharedPref() != null) {
      Get.offNamed(RouteHelper.getInitialRoute(fromSplash: true));
    } else {
      Get.find<LocationController>()
          .navigateToLocationScreen(RouteHelper.onBoarding, offNamed: true)
          .then((v) {
        _pageController.jumpToPage(
            Get.find<OnBoardingController>().onBoardingList.length - 2);
      });
    }
  }
}
