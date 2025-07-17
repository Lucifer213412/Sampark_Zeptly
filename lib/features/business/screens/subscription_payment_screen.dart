import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/common/widgets/confirmation_dialog.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_app_bar.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_button.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_image.dart';
import 'package:zapitly_store_at_door/common/widgets/footer_view.dart';
import 'package:zapitly_store_at_door/common/widgets/menu_drawer.dart';
import 'package:zapitly_store_at_door/common/widgets/web_page_title_widget.dart';
import 'package:zapitly_store_at_door/features/auth/widgets/web_registration_stepper_widget.dart';
import 'package:zapitly_store_at_door/features/business/controllers/business_controller.dart';
import 'package:zapitly_store_at_door/features/business/widgets/payment_cart_widget.dart';
import 'package:zapitly_store_at_door/features/splash/controllers/splash_controller.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/util/styles.dart';

class SubscriptionPaymentScreen extends StatefulWidget {
  final int storeId;
  final int packageId;
  const SubscriptionPaymentScreen(
      {super.key, required this.storeId, required this.packageId});

  @override
  State<SubscriptionPaymentScreen> createState() =>
      _SubscriptionPaymentScreenState();
}

class _SubscriptionPaymentScreenState extends State<SubscriptionPaymentScreen> {
  final bool _canBack = GetPlatform.isWeb ? true : false;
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
    // Get.find<BusinessController>().getPackageList(isUpdate: false);
  }

  @override
  Widget build(BuildContext context) {
    bool isDesktop = ResponsiveHelper.isDesktop(context);

    return GetBuilder<BusinessController>(builder: (businessController) {
      return PopScope(
        canPop: Navigator.canPop(context),
        onPopInvokedWithResult: (didPop, result) async {
          if (_canBack) {
          } else {
            _showBackPressedDialogue('your_business_plan_not_setup_yet'.tr);
          }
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
          body: Column(children: [
            WebScreenTitleWidget(title: 'join_as_store'.tr),
            const SizedBox(height: Dimensions.paddingSizeExtraOverLarge),
            isDesktop
                ? SizedBox(
                    width: Dimensions.webMaxWidth,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 30),
                      child: RegistrationStepperWidget(
                          status: Get.find<BusinessController>()
                              .businessPlanStatus),
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: Dimensions.paddingSizeLarge,
                        vertical: Dimensions.paddingSizeSmall),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'store_registration'.tr,
                            style: robotoMedium.copyWith(
                                fontSize: Dimensions.fontSizeLarge),
                          ),
                          Text(
                            'you_are_one_step_away_choose_your_business_plan'
                                .tr,
                            style: robotoRegular.copyWith(
                                fontSize: Dimensions.fontSizeSmall,
                                color: Theme.of(context).hintColor),
                          ),
                          const SizedBox(height: Dimensions.paddingSizeSmall),
                          LinearProgressIndicator(
                            backgroundColor: Theme.of(context).disabledColor,
                            minHeight: 2,
                            value: 0.75,
                          ),
                        ]),
                  ),
            Expanded(
              child: SingleChildScrollView(
                child: FooterView(
                  minHeight: 0.45,
                  child: SizedBox(
                    width: Dimensions.webMaxWidth,
                    child: Column(children: [
                      Container(
                        margin: EdgeInsets.only(
                            top: isDesktop ? Dimensions.paddingSizeSmall : 0),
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
                        padding: EdgeInsets.symmetric(
                          horizontal: isDesktop ? 50 : 0,
                          vertical:
                              isDesktop ? Dimensions.paddingSizeDefault : 0,
                        ),
                        child: Padding(
                          padding:
                              const EdgeInsets.all(Dimensions.paddingSizeLarge),
                          child: Column(children: [
                            Get.find<SplashController>()
                                        .configModel!
                                        .subscriptionFreeTrialStatus ??
                                    false
                                ? PaymentCartWidget(
                                    title:
                                        '${'continue_with'.tr} ${Get.find<SplashController>().configModel!.subscriptionFreeTrialDays} '
                                        '${Get.find<SplashController>().configModel!.subscriptionFreeTrialType} ${'days_free_trial'.tr}',
                                    index: 0,
                                    onTap: () {
                                      businessController.setPaymentIndex(0);
                                    },
                                  )
                                : const SizedBox(),
                            SizedBox(
                                height: Get.find<SplashController>()
                                            .configModel!
                                            .subscriptionFreeTrialStatus ??
                                        false
                                    ? Dimensions.paddingSizeExtremeLarge
                                    : 0),
                            Get.find<SplashController>()
                                    .configModel!
                                    .digitalPayment!
                                ? Column(children: [
                                    Row(children: [
                                      Text('${'pay_via_online'.tr} ',
                                          style: robotoBold.copyWith(
                                              fontSize:
                                                  Dimensions.fontSizeDefault)),
                                      Text(
                                        'faster_and_secure_way_to_pay_bill'.tr,
                                        style: robotoRegular.copyWith(
                                            fontSize: Dimensions.fontSizeSmall,
                                            color: Theme.of(context).hintColor),
                                      ),
                                    ]),
                                    SizedBox(
                                        height: isDesktop
                                            ? Dimensions.paddingSizeLarge
                                            : 0),
                                    GridView.builder(
                                      gridDelegate:
                                          SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: isDesktop
                                            ? 3
                                            : ResponsiveHelper.isTab(context)
                                                ? 2
                                                : 1,
                                        crossAxisSpacing:
                                            Dimensions.paddingSizeLarge,
                                        mainAxisSpacing:
                                            Dimensions.paddingSizeLarge,
                                        mainAxisExtent: 55,
                                      ),
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      shrinkWrap: true,
                                      itemCount: Get.find<SplashController>()
                                          .configModel!
                                          .activePaymentMethodList!
                                          .length,
                                      itemBuilder: (context, index) {
                                        bool isSelected = businessController
                                                    .paymentIndex ==
                                                1 &&
                                            Get.find<SplashController>()
                                                    .configModel!
                                                    .activePaymentMethodList![
                                                        index]
                                                    .getWay! ==
                                                businessController
                                                    .digitalPaymentName;

                                        return InkWell(
                                          onTap: () {
                                            businessController
                                                .setPaymentIndex(1);
                                            businessController
                                                .changeDigitalPaymentName(Get
                                                        .find<
                                                            SplashController>()
                                                    .configModel!
                                                    .activePaymentMethodList![
                                                        index]
                                                    .getWay!);
                                          },
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: isSelected
                                                  ? Theme.of(context)
                                                      .primaryColor
                                                      .withOpacity(0.05)
                                                  : Theme.of(context).cardColor,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      Dimensions.radiusDefault),
                                              border: isSelected
                                                  ? Border.all(
                                                      color: isSelected
                                                          ? Theme.of(context)
                                                              .primaryColor
                                                          : Theme.of(context)
                                                              .disabledColor,
                                                      width: 0.3)
                                                  : null,
                                              boxShadow: isSelected
                                                  ? null
                                                  : [
                                                      const BoxShadow(
                                                          color: Colors.black12,
                                                          spreadRadius: 1,
                                                          blurRadius: 5)
                                                    ],
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: Dimensions
                                                    .paddingSizeDefault,
                                                vertical: Dimensions
                                                    .paddingSizeDefault),
                                            child: Row(children: [
                                              Container(
                                                height: 20,
                                                width: 20,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: isSelected
                                                      ? Theme.of(context)
                                                          .primaryColor
                                                      : Theme.of(context)
                                                          .cardColor,
                                                  border: Border.all(
                                                      color: Theme.of(context)
                                                          .disabledColor),
                                                ),
                                                child: Icon(Icons.check,
                                                    color: Theme.of(context)
                                                        .cardColor,
                                                    size: 16),
                                              ),
                                              const SizedBox(
                                                  width: Dimensions
                                                      .paddingSizeDefault),
                                              Text(
                                                Get.find<SplashController>()
                                                    .configModel!
                                                    .activePaymentMethodList![
                                                        index]
                                                    .getWayTitle!,
                                                style: robotoMedium.copyWith(
                                                    fontSize: Dimensions
                                                        .fontSizeDefault),
                                              ),
                                              const Spacer(),
                                              CustomImage(
                                                height: 20,
                                                fit: BoxFit.contain,
                                                image:
                                                    '${Get.find<SplashController>().configModel!.activePaymentMethodList![index].getWayImageFullUrl}',
                                              ),
                                              const SizedBox(
                                                  width: Dimensions
                                                      .paddingSizeDefault),
                                            ]),
                                          ),
                                        );
                                      },
                                    ),
                                    SizedBox(
                                        height: !isDesktop
                                            ? Dimensions.paddingSizeLarge
                                            : 0),
                                  ])
                                : const SizedBox(),
                          ]),
                        ),
                      ),
                      SizedBox(
                          height: isDesktop
                              ? Dimensions.paddingSizeExtremeLarge
                              : 0),
                      isDesktop
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(
                                          Dimensions.radiusSmall),
                                      border: Border.all(
                                          color: Theme.of(context)
                                              .disabledColor
                                              .withOpacity(0.3)),
                                    ),
                                    width: 120,
                                    child: CustomButton(
                                      transparent: true,
                                      textColor:
                                          Theme.of(context).disabledColor,
                                      radius: Dimensions.radiusSmall,
                                      onPressed: () {
                                        Get.back();
                                      },
                                      buttonText: 'back'.tr,
                                      isBold: false,
                                      fontSize: Dimensions.fontSizeSmall,
                                    ),
                                  ),
                                  const SizedBox(
                                      width: Dimensions.paddingSizeLarge),
                                  CustomButton(
                                    textColor: Theme.of(context).cardColor,
                                    radius: Dimensions.radiusSmall,
                                    width: 140,
                                    buttonText: 'confirm'.tr,
                                    onPressed: () {
                                      businessController.submitBusinessPlan(
                                          storeId: widget.storeId,
                                          packageId: widget.packageId);
                                    },
                                    isBold: false,
                                    fontSize: Dimensions.fontSizeSmall,
                                  ),
                                ])
                          : const SizedBox(),
                    ]),
                  ),
                ),
              ),
            ),
            !isDesktop
                ? Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      boxShadow: const [
                        BoxShadow(
                            color: Colors.black12,
                            spreadRadius: 1,
                            blurRadius: 5)
                      ],
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: Dimensions.paddingSizeLarge,
                        vertical: Dimensions.paddingSizeDefault),
                    child: CustomButton(
                      buttonText: 'confirm'.tr,
                      isLoading: businessController.isLoading,
                      onPressed: () {
                        businessController.submitBusinessPlan(
                            storeId: widget.storeId,
                            packageId: widget.packageId);
                      },
                    ),
                  )
                : const SizedBox(),
          ]),
        ),
      );
    });
  }

  void _showBackPressedDialogue(String title) {
    Get.dialog(
        ConfirmationDialog(
          icon: Images.support,
          title: title,
          description: 'are_you_sure_to_go_back'.tr,
          isLogOut: true,
          onYesPressed: () {
            if (Get.isDialogOpen!) {
              Get.back();
            }
            Get.back();
          },
        ),
        useSafeArea: false);
  }
}
