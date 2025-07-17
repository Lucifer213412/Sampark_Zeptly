import 'dart:developer';

import 'package:expandable_bottom_sheet/expandable_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/features/refer_and_earn/widgets/bottom_sheet_view_widget.dart';
import 'package:zapitly_store_at_door/features/splash/controllers/splash_controller.dart';
import 'package:zapitly_store_at_door/features/profile/controllers/profile_controller.dart';
import 'package:zapitly_store_at_door/helper/auth_helper.dart';
import 'package:zapitly_store_at_door/helper/price_converter.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/util/styles.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_app_bar.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_snackbar.dart';
import 'package:zapitly_store_at_door/common/widgets/footer_view.dart';
import 'package:zapitly_store_at_door/common/widgets/menu_drawer.dart';
import 'package:zapitly_store_at_door/common/widgets/not_logged_in_screen.dart';
import 'package:zapitly_store_at_door/common/widgets/web_page_title_widget.dart';

class ReferAndEarnScreen extends StatefulWidget {
  const ReferAndEarnScreen({super.key});

  @override
  State<ReferAndEarnScreen> createState() => _ReferAndEarnScreenState();
}

class _ReferAndEarnScreenState extends State<ReferAndEarnScreen> {
  GlobalKey<ExpandableBottomSheetState> key = GlobalKey();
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
    _initCall();
  }

  void _initCall() {
    if (AuthHelper.isLoggedIn() &&
        Get.find<ProfileController>().userInfoModel == null) {
      Get.find<ProfileController>().getUserInfo();
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isLoggedIn = AuthHelper.isLoggedIn();
    return Scaffold(
      endDrawer: const MenuDrawer(),
      endDrawerEnableOpenDragGesture: false,
      appBar: CustomAppBar(
          lang: longitude,
          lat: latitude,
          address: prefs?.getString('name') ?? 'your_location',
          title: 'refer_and_earn'.tr),
      body: ExpandableBottomSheet(
        background: isLoggedIn
            ? SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveHelper.isDesktop(context)
                        ? 0
                        : Dimensions.paddingSizeLarge),
                child: Column(
                  children: [
                    WebScreenTitleWidget(title: 'refer_and_earn'.tr),
                    FooterView(
                      child: Center(
                        child: SizedBox(
                          width: Dimensions.webMaxWidth,
                          child: GetBuilder<ProfileController>(
                              builder: (profileController) {
                            return Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Image.asset(
                                    Images.referImage,
                                    width: 500,
                                    height: ResponsiveHelper.isDesktop(context)
                                        ? 250
                                        : 150,
                                    fit: BoxFit.contain,
                                  ),
                                  const SizedBox(
                                      height: Dimensions.paddingSizeExtraLarge),
                                  ResponsiveHelper.isDesktop(context)
                                      ? const SizedBox()
                                      : Text('earn_money_on_every_referral'.tr,
                                          style: robotoRegular.copyWith(
                                              color: Theme.of(context)
                                                  .primaryColor,
                                              fontSize:
                                                  Dimensions.fontSizeSmall)),
                                  ResponsiveHelper.isDesktop(context)
                                      ? const SizedBox()
                                      : const SizedBox(
                                          height:
                                              Dimensions.paddingSizeExtraSmall),
                                  ResponsiveHelper.isDesktop(context)
                                      ? const SizedBox()
                                      : Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                              Text(
                                                '${'one_referral'.tr}= ',
                                                style: robotoBold.copyWith(
                                                    fontSize: Dimensions
                                                        .fontSizeDefault),
                                              ),
                                              Text(
                                                PriceConverter.convertPrice(
                                                    Get.find<SplashController>()
                                                                .configModel !=
                                                            null
                                                        ? Get.find<
                                                                SplashController>()
                                                            .configModel!
                                                            .refEarningExchangeRate!
                                                            .toDouble()
                                                        : 0.0),
                                                style: robotoBold.copyWith(
                                                    fontSize: Dimensions
                                                        .fontSizeDefault),
                                                textDirection:
                                                    TextDirection.ltr,
                                              ),
                                            ]),
                                  ResponsiveHelper.isDesktop(context)
                                      ? const SizedBox()
                                      : const SizedBox(height: 40),
                                  Text('invite_friends_and_business'.tr,
                                      style: robotoBold.copyWith(
                                          fontSize:
                                              Dimensions.fontSizeOverLarge),
                                      textAlign: TextAlign.center),
                                  const SizedBox(
                                      height: Dimensions.paddingSizeSmall),
                                  ResponsiveHelper.isDesktop(context)
                                      ? Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                              Text(
                                                '${'one_referral'.tr}= ',
                                                style: robotoMedium.copyWith(
                                                    fontSize: Dimensions
                                                        .fontSizeSmall),
                                              ),
                                              Text(
                                                PriceConverter.convertPrice(
                                                    Get.find<SplashController>()
                                                                .configModel !=
                                                            null
                                                        ? Get.find<
                                                                SplashController>()
                                                            .configModel!
                                                            .refEarningExchangeRate!
                                                            .toDouble()
                                                        : 0.0),
                                                style: robotoMedium.copyWith(
                                                    fontSize: Dimensions
                                                        .fontSizeSmall),
                                                textDirection:
                                                    TextDirection.ltr,
                                              ),
                                            ])
                                      : const SizedBox(),
                                  ResponsiveHelper.isDesktop(context)
                                      ? const SizedBox(height: 40)
                                      : const SizedBox(),
                                  ResponsiveHelper.isDesktop(context)
                                      ? const SizedBox()
                                      : Text(
                                          'copy_your_code_share_it_with_your_friends'
                                              .tr,
                                          style: robotoRegular.copyWith(
                                              fontSize:
                                                  Dimensions.fontSizeSmall),
                                          textAlign: TextAlign.center),
                                  ResponsiveHelper.isDesktop(context)
                                      ? const SizedBox()
                                      : const SizedBox(
                                          height:
                                              Dimensions.paddingSizeExtraLarge),
                                  ResponsiveHelper.isDesktop(context)
                                      ? Align(
                                          alignment: Alignment.topLeft,
                                          child: Text('your_personal_code'.tr,
                                              style: robotoRegular.copyWith(
                                                  fontSize:
                                                      Dimensions.fontSizeSmall),
                                              textAlign: TextAlign.center),
                                        )
                                      : const SizedBox(),
                                  ResponsiveHelper.isDesktop(context)
                                      ? const SizedBox()
                                      : Text('your_personal_code'.tr,
                                          style: robotoRegular.copyWith(
                                              fontSize:
                                                  Dimensions.fontSizeSmall,
                                              color:
                                                  Theme.of(context).hintColor),
                                          textAlign: TextAlign.center),
                                  const SizedBox(
                                      height: Dimensions.paddingSizeSmall),
                                  DottedBorder(
                                    color: Theme.of(context).primaryColor,
                                    strokeWidth: 1,
                                    strokeCap: StrokeCap.butt,
                                    dashPattern: const [8, 5],
                                    padding: const EdgeInsets.all(0),
                                    borderType: BorderType.RRect,
                                    radius: Radius.circular(
                                        ResponsiveHelper.isDesktop(context)
                                            ? Dimensions.radiusDefault
                                            : 50),
                                    child: SizedBox(
                                      height: 50,
                                      child: (profileController.userInfoModel !=
                                              null)
                                          ? Row(children: [
                                              Expanded(
                                                child: Padding(
                                                  padding: const EdgeInsets
                                                      .only(
                                                      left: Dimensions
                                                          .paddingSizeLarge,
                                                      right: Dimensions
                                                          .paddingSizeLarge),
                                                  child: Text(
                                                    profileController
                                                                .userInfoModel !=
                                                            null
                                                        ? profileController
                                                                .userInfoModel!
                                                                .refCode ??
                                                            ''
                                                        : '',
                                                    style: robotoMedium.copyWith(
                                                        fontSize: Dimensions
                                                            .fontSizeExtraLarge),
                                                  ),
                                                ),
                                              ),
                                              InkWell(
                                                onTap: () {
                                                  if (profileController
                                                      .userInfoModel!
                                                      .refCode!
                                                      .isNotEmpty) {
                                                    Clipboard.setData(ClipboardData(
                                                        text:
                                                            '${profileController.userInfoModel != null ? profileController.userInfoModel!.refCode : ''}'));
                                                    showCustomSnackBar(
                                                        'referral_code_copied'
                                                            .tr,
                                                        isError: false);
                                                  }
                                                },
                                                child: Container(
                                                  alignment: Alignment.center,
                                                  decoration: BoxDecoration(
                                                      color: Theme.of(context)
                                                          .primaryColor,
                                                      borderRadius: BorderRadius
                                                          .circular(ResponsiveHelper
                                                                  .isDesktop(
                                                                      context)
                                                              ? Dimensions
                                                                  .radiusDefault
                                                              : 50)),
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: Dimensions
                                                          .paddingSizeExtraLarge),
                                                  margin: const EdgeInsets.all(
                                                      Dimensions
                                                          .paddingSizeExtraSmall),
                                                  child: Text('copy'.tr,
                                                      style: robotoMedium.copyWith(
                                                          color:
                                                              Theme.of(context)
                                                                  .cardColor,
                                                          fontSize: Dimensions
                                                              .fontSizeDefault)),
                                                ),
                                              ),
                                            ])
                                          : const CircularProgressIndicator(),
                                    ),
                                  ),
                                  const SizedBox(
                                      height: Dimensions.paddingSizeLarge),
                                  Wrap(children: [
                                    InkWell(
                                      onTap: () {
                                        Share.share(
                                          Get.find<SplashController>()
                                                      .configModel
                                                      ?.appUrlAndroid !=
                                                  null
                                              ? '${AppConstants.appName} ${'referral_code'.tr}: ${profileController.userInfoModel!.refCode} \n${'download_app_from_this_link'.tr}: ${Get.find<SplashController>().configModel?.appUrlAndroid}'
                                              : '${AppConstants.appName} ${'referral_code'.tr}: ${profileController.userInfoModel!.refCode}',
                                        );
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Theme.of(context).cardColor,
                                          boxShadow: [
                                            BoxShadow(
                                                color: Theme.of(context)
                                                    .primaryColor
                                                    .withOpacity(0.2),
                                                blurRadius: 5)
                                          ],
                                        ),
                                        padding: const EdgeInsets.all(7),
                                        child: const Icon(Icons.share),
                                      ),
                                    )
                                  ]),
                                  ResponsiveHelper.isDesktop(context)
                                      ? const Padding(
                                          padding: EdgeInsets.only(
                                              top: Dimensions
                                                  .paddingSizeExtraLarge),
                                          child: BottomSheetViewWidget(),
                                        )
                                      : const SizedBox(),
                                ]);
                          }),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : NotLoggedInScreen(callBack: (value) {
                _initCall();
                setState(() {});
              }),
        key: key,
        persistentHeader: ResponsiveHelper.isDesktop(context)
            ? null
            : InkWell(
                onTap: () {
                  if (key.currentState?.expansionStatus ==
                      ExpansionStatus.expanded) {
                    setState(() {
                      key.currentState!.contract();
                    });
                  } else {
                    setState(() {
                      key.currentState!.expand();
                    });
                  }
                },
                child: Container(
                  constraints: const BoxConstraints.expand(height: 60),
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.only(
                        topLeft:
                            Radius.circular(Dimensions.paddingSizeExtraLarge),
                        topRight:
                            Radius.circular(Dimensions.paddingSizeExtraLarge)),
                    color: Theme.of(context).primaryColor.withOpacity(0.1),
                    border: Border(
                      top: BorderSide(
                          color: Theme.of(context).primaryColor, width: 0.3),
                    ),
                  ),
                  child: Column(children: [
                    Center(
                      child: Container(
                        margin: const EdgeInsets.only(
                            top: Dimensions.paddingSizeDefault),
                        height: 3,
                        width: 40,
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor,
                          borderRadius: BorderRadius.circular(
                              Dimensions.paddingSizeExtraSmall),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(
                          left: Dimensions.paddingSizeDefault,
                          top: Dimensions.paddingSizeSmall,
                          right: Dimensions.paddingSizeDefault),
                      child: Row(children: [
                        const Icon(Icons.error_outline, size: 16),
                        const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                        Text('how_it_works'.tr,
                            style: robotoMedium.copyWith(
                                fontSize: Dimensions.fontSizeDefault),
                            textAlign: TextAlign.center),
                      ]),
                    ),
                  ]),
                ),
              ),
        expandableContent: ResponsiveHelper.isDesktop(context) || !isLoggedIn
            ? const SizedBox()
            : const BottomSheetViewWidget(),
      ),
    );
  }
}
