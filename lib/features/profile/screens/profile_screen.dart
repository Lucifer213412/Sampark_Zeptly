import 'dart:developer';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/features/auth/widgets/auth_dialog_widget.dart';
import 'package:zapitly_store_at_door/features/profile/screens/account_setup.dart';
import 'package:zapitly_store_at_door/features/profile/widgets/notification_status_change_bottom_sheet.dart';
import 'package:zapitly_store_at_door/features/splash/controllers/splash_controller.dart';
import 'package:zapitly_store_at_door/common/controllers/theme_controller.dart';
import 'package:zapitly_store_at_door/features/profile/controllers/profile_controller.dart';
import 'package:zapitly_store_at_door/features/auth/controllers/auth_controller.dart';
import 'package:zapitly_store_at_door/helper/auth_helper.dart';
import 'package:zapitly_store_at_door/helper/date_converter.dart';
import 'package:zapitly_store_at_door/helper/price_converter.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/helper/route_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/util/styles.dart';
import 'package:zapitly_store_at_door/common/widgets/confirmation_dialog.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_image.dart';
import 'package:zapitly_store_at_door/common/widgets/footer_view.dart';
import 'package:zapitly_store_at_door/common/widgets/menu_drawer.dart';
import 'package:zapitly_store_at_door/common/widgets/web_menu_bar.dart';
import 'package:zapitly_store_at_door/features/profile/widgets/profile_button_widget.dart';
import 'package:zapitly_store_at_door/features/profile/widgets/profile_card_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zapitly_store_at_door/features/profile/widgets/web_profile_widget.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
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
    zoness = prefs?.getString('zoneid');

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

    if (AuthHelper.isLoggedIn() &&
        Get.find<ProfileController>().userInfoModel == null) {
      Get.find<ProfileController>().getUserInfo();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool showWalletCard =
        Get.find<SplashController>().configModel!.customerWalletStatus == 1 ||
            Get.find<SplashController>().configModel!.loyaltyPointStatus == 1;

    return Scaffold(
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
      // backgroundColor: Colors.red,
      backgroundColor: Theme.of(context).colorScheme.surface,
      key: UniqueKey(),
      body: GetBuilder<ProfileController>(builder: (profileController) {
        bool isLoggedIn = AuthHelper.isLoggedIn();
        return (isLoggedIn && profileController.userInfoModel == null)
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                child: FooterView(
                  minHeight: isLoggedIn
                      ? ResponsiveHelper.isDesktop(context)
                          ? 0.4
                          : 0.6
                      : 0.35,
                  child: (isLoggedIn && ResponsiveHelper.isDesktop(context))
                      ? const WebProfileWidget()
                      : Container(
                          color:
                              Theme.of(context).primaryColor.withOpacity(0.2),
                          width: Dimensions.webMaxWidth,
                          height: context.height,
                          child: Center(
                            child: Column(children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: Dimensions.paddingSizeLarge,
                                    vertical: Dimensions.paddingSizeSmall),
                                child: SafeArea(
                                  child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        !ResponsiveHelper.isDesktop(context)
                                            ? IconButton(
                                                onPressed: () => Get.back(),
                                                icon: const Icon(
                                                    Icons.arrow_back_ios),
                                              )
                                            : const SizedBox(),
                                        Text('profile'.tr,
                                            style: robotoBold.copyWith(
                                                fontSize:
                                                    Dimensions.fontSizeLarge)),
                                        const SizedBox(width: 50),
                                      ]),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(
                                    left: Dimensions.paddingSizeExtremeLarge,
                                    right: Dimensions.paddingSizeExtremeLarge,
                                    bottom: Dimensions.paddingSizeLarge),
                                child: Row(children: [
                                  ClipOval(
                                      child: CustomImage(
                                    placeholder: Images.guestIcon,
                                    image:
                                        '${(profileController.userInfoModel != null && isLoggedIn) ? profileController.userInfoModel!.imageFullUrl : ''}',
                                    height: 70,
                                    width: 70,
                                    fit: BoxFit.cover,
                                  )),
                                  const SizedBox(
                                      width: Dimensions.paddingSizeDefault),
                                  Expanded(
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            isLoggedIn
                                                ? '${profileController.userInfoModel?.fName ?? ''}  ${profileController.userInfoModel?.lName ?? ''}'
                                                : 'guest_user'.tr,
                                            style: robotoBold.copyWith(
                                                fontSize: Dimensions
                                                    .fontSizeExtraLarge),
                                          ),
                                          const SizedBox(
                                              height: Dimensions
                                                  .paddingSizeExtraSmall),
                                          isLoggedIn
                                              ? Text(
                                                  '${'joined'.tr} ${DateConverter.containTAndZToUTCFormat(profileController.userInfoModel!.createdAt!)}',
                                                  style: robotoMedium.copyWith(
                                                      fontSize: Dimensions
                                                          .fontSizeSmall,
                                                      color: Theme.of(context)
                                                          .primaryColor),
                                                )
                                              : InkWell(
                                                  onTap: () async {
                                                    if (!ResponsiveHelper
                                                        .isDesktop(context)) {
                                                      await Get.toNamed(RouteHelper
                                                          .getSignInRoute(Get
                                                              .currentRoute));
                                                      if (AuthHelper
                                                          .isLoggedIn()) {
                                                        profileController
                                                            .getUserInfo();
                                                      }
                                                    } else {
                                                      Get.dialog(const Center(
                                                          child:
                                                              AuthDialogWidget(
                                                                  exitFromApp:
                                                                      false,
                                                                  backFromThis:
                                                                      false)));
                                                    }
                                                  },
                                                  child: Text(
                                                    'login_to_view_all_feature'
                                                        .tr,
                                                    style:
                                                        robotoMedium.copyWith(
                                                            fontSize: Dimensions
                                                                .fontSizeSmall,
                                                            color: Theme.of(
                                                                    context)
                                                                .primaryColor),
                                                  ),
                                                ),
                                        ]),
                                  ),
                                  isLoggedIn
                                      ? InkWell(
                                          onTap: () => Get.toNamed(RouteHelper
                                              .getUpdateProfileRoute()),
                                          child: Container(
                                            decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color:
                                                    Theme.of(context).cardColor,
                                                boxShadow: [
                                                  BoxShadow(
                                                      color: Theme.of(context)
                                                          .primaryColor
                                                          .withOpacity(0.05),
                                                      blurRadius: 5,
                                                      spreadRadius: 1,
                                                      offset:
                                                          const Offset(3, 3))
                                                ]),
                                            padding: const EdgeInsets.all(
                                                Dimensions
                                                    .paddingSizeExtraSmall),
                                            child: const Icon(
                                                Icons.edit_outlined,
                                                size: 24,
                                                color: Colors.blue),
                                          ),
                                        )
                                      : InkWell(
                                          onTap: () async {
                                            if (!ResponsiveHelper.isDesktop(
                                                context)) {
                                              await Get.toNamed(
                                                  RouteHelper.getSignInRoute(
                                                      Get.currentRoute));
                                              if (AuthHelper.isLoggedIn()) {
                                                profileController.getUserInfo();
                                              }
                                            } else {
                                              Get.dialog(const Center(
                                                  child: AuthDialogWidget(
                                                      exitFromApp: false,
                                                      backFromThis: false)));
                                            }
                                          },
                                          child: Container(
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      Dimensions.radiusDefault),
                                              color: Theme.of(context)
                                                  .primaryColor,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                                vertical:
                                                    Dimensions.paddingSizeSmall,
                                                horizontal: Dimensions
                                                    .paddingSizeLarge),
                                            child: Text(
                                              'login'.tr,
                                              style: robotoMedium.copyWith(
                                                  color: Theme.of(context)
                                                      .cardColor),
                                            ),
                                          ),
                                        )
                                ]),
                              ),
                              Expanded(
                                child: Container(
                                  decoration: BoxDecoration(
                                      borderRadius: const BorderRadius.vertical(
                                          top: Radius.circular(
                                              Dimensions.radiusExtraLarge)),
                                      color: Theme.of(context).cardColor),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: Dimensions.paddingSizeLarge,
                                      vertical: Dimensions.paddingSizeDefault),
                                  child: Column(children: [
                                    const SizedBox(
                                        height: Dimensions.paddingSizeLarge),
                                    (showWalletCard && isLoggedIn)
                                        ? Row(children: [
                                            Get.find<SplashController>()
                                                        .configModel!
                                                        .loyaltyPointStatus ==
                                                    1
                                                ? Expanded(
                                                    child: ProfileCardWidget(
                                                    image: Images.loyaltyIcon,
                                                    data: profileController
                                                                .userInfoModel!
                                                                .loyaltyPoint !=
                                                            null
                                                        ? profileController
                                                            .userInfoModel!
                                                            .loyaltyPoint
                                                            .toString()
                                                        : '0',
                                                    title: 'loyalty_points'.tr,
                                                  ))
                                                : const SizedBox(),
                                            SizedBox(
                                                width: Get.find<SplashController>()
                                                            .configModel!
                                                            .loyaltyPointStatus ==
                                                        1
                                                    ? Dimensions
                                                        .paddingSizeSmall
                                                    : 0),
                                            isLoggedIn
                                                ? Expanded(
                                                    child: ProfileCardWidget(
                                                    image:
                                                        Images.shoppingBagIcon,
                                                    data: profileController
                                                        .userInfoModel!
                                                        .orderCount
                                                        .toString(),
                                                    title: 'total_order'.tr,
                                                  ))
                                                : const SizedBox(),
                                            SizedBox(
                                                width: Get.find<SplashController>()
                                                            .configModel!
                                                            .customerWalletStatus ==
                                                        1
                                                    ? Dimensions
                                                        .paddingSizeSmall
                                                    : 0),
                                            Get.find<SplashController>()
                                                        .configModel!
                                                        .customerWalletStatus ==
                                                    1
                                                ? Expanded(
                                                    child: ProfileCardWidget(
                                                    image: Images.walletProfile,
                                                    data: PriceConverter
                                                        .convertPrice(
                                                            profileController
                                                                .userInfoModel!
                                                                .walletBalance),
                                                    title: 'wallet_balance'.tr,
                                                  ))
                                                : const SizedBox(),
                                          ])
                                        : const SizedBox(),
                                    const SizedBox(
                                        height: Dimensions.paddingSizeDefault),
                                    // ProfileButtonWidget(
                                    //     icon: Icons.tonality_outlined,
                                    //     title: 'dark_mode'.tr,
                                    //     isButtonActive: Get.isDarkMode,
                                    //     onTap: () {
                                    //       Get.find<ThemeController>()
                                    //           .toggleTheme();
                                    //     }),
                                    const SizedBox(
                                        height: Dimensions.paddingSizeSmall),
                                    isLoggedIn
                                        ? GetBuilder<AuthController>(
                                            builder: (authController) {
                                            return ProfileButtonWidget(
                                              icon: Icons.notifications,
                                              title: 'notification'.tr,
                                              isButtonActive:
                                                  authController.notification,
                                              onTap: () {
                                                Get.bottomSheet(
                                                    const NotificationStatusChangeBottomSheet());
                                                // authController.setNotificationActive(!authController.notification);
                                              },
                                            );
                                          })
                                        : const SizedBox(),
                                    SizedBox(
                                        height: isLoggedIn
                                            ? Dimensions.paddingSizeSmall
                                            : 0),
                                    isLoggedIn &&
                                            Get.find<SplashController>()
                                                .configModel!
                                                .centralizeLoginSetup!
                                                .manualLoginStatus!
                                        ? ProfileButtonWidget(
                                            icon: Icons.lock,
                                            title: 'change_password'.tr,
                                            onTap: () {
                                              Get.toNamed(RouteHelper
                                                  .getResetPasswordRoute('', '',
                                                      'password-change'));
                                            })
                                        : const SizedBox(),
                                    SizedBox(
                                        height: isLoggedIn &&
                                                Get.find<SplashController>()
                                                    .configModel!
                                                    .centralizeLoginSetup!
                                                    .manualLoginStatus!
                                            ? Dimensions.paddingSizeSmall
                                            : 0),
                                    isLoggedIn
                                        ? ProfileButtonWidget(
                                            icon: Icons.delete,
                                            title: 'delete_account'.tr,
                                            iconImage: Images.profileDelete,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .error,
                                            onTap: () {
                                              Get.dialog(
                                                  ConfirmationDialog(
                                                    icon: Images.support,
                                                    title:
                                                        'are_you_sure_to_delete_account'
                                                            .tr,
                                                    description:
                                                        'it_will_remove_your_all_information'
                                                            .tr,
                                                    isLogOut: true,
                                                    onYesPressed: () =>
                                                        profileController
                                                            .deleteUser(),
                                                  ),
                                                  useSafeArea: false);
                                            },
                                          )
                                        : const SizedBox(),
                                    SizedBox(
                                        height: isLoggedIn &&
                                                Get.find<SplashController>()
                                                    .configModel!
                                                    .centralizeLoginSetup!
                                                    .manualLoginStatus!
                                            ? Dimensions.paddingSizeSmall
                                            : 0),
                                    ProfileButtonWidget(
                                        icon: Icons.person,
                                        title: 'Account Setup',
                                        onTap: () {
                                          if (isLoggedIn) {
                                            Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                    builder: (context) =>
                                                        AccountSetup(
                                                          userid: profileController
                                                                  .userInfoModel
                                                                  ?.id
                                                                  .toString() ??
                                                              '',
                                                        )));
                                          } else {
                                            Get.toNamed(
                                                RouteHelper.getSignInRoute(
                                                    Get.currentRoute));
                                          }
                                        }),

                                    SizedBox(
                                        height: isLoggedIn
                                            ? Dimensions.paddingSizeLarge
                                            : 0),
                                  ]),
                                ),
                              )
                            ]),
                          ),
                        ),
                ),
              );
      }),
    );
  }
}
