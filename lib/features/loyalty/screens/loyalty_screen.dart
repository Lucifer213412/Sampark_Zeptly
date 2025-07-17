import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:just_the_tooltip/just_the_tooltip.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/features/loyalty/controllers/loyalty_controller.dart';
import 'package:zapitly_store_at_door/features/loyalty/widgets/loyalty_bottom_sheet_widget.dart';
import 'package:zapitly_store_at_door/features/loyalty/widgets/loyalty_card_widget.dart';
import 'package:zapitly_store_at_door/features/loyalty/widgets/loyalty_history_widget.dart';
import 'package:zapitly_store_at_door/features/profile/controllers/profile_controller.dart';
import 'package:zapitly_store_at_door/helper/auth_helper.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/helper/route_helper.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/styles.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_app_bar.dart';
import 'package:zapitly_store_at_door/common/widgets/footer_view.dart';
import 'package:zapitly_store_at_door/common/widgets/menu_drawer.dart';
import 'package:zapitly_store_at_door/common/widgets/not_logged_in_screen.dart';
import 'package:zapitly_store_at_door/common/widgets/web_page_title_widget.dart';

class LoyaltyScreen extends StatefulWidget {
  final bool fromNotification;
  const LoyaltyScreen({super.key, required this.fromNotification});

  @override
  State<LoyaltyScreen> createState() => _LoyaltyScreenState();
}

class _LoyaltyScreenState extends State<LoyaltyScreen> {
  final ScrollController scrollController = ScrollController();
  final tooltipController = JustTheController();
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
    initCall();
  }

  void initCall() {
    if (AuthHelper.isLoggedIn()) {
      Get.find<ProfileController>().getUserInfo();

      Get.find<LoyaltyController>().getLoyaltyTransactionList('1', false);

      Get.find<LoyaltyController>().setOffset(1);

      scrollController.addListener(() {
        if (scrollController.position.pixels ==
                scrollController.position.maxScrollExtent &&
            Get.find<LoyaltyController>().transactionList != null &&
            !Get.find<LoyaltyController>().isLoading) {
          int pageSize =
              (Get.find<LoyaltyController>().popularPageSize! / 10).ceil();
          if (Get.find<LoyaltyController>().offset < pageSize) {
            Get.find<LoyaltyController>()
                .setOffset(Get.find<LoyaltyController>().offset + 1);
            if (kDebugMode) {
              print('end of the page');
            }
            Get.find<LoyaltyController>().showBottomLoader();
            Get.find<LoyaltyController>().getLoyaltyTransactionList(
                Get.find<LoyaltyController>().offset.toString(), false);
          }
        }
      });
    }
  }

  @override
  void dispose() {
    super.dispose();

    scrollController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isLoggedIn = AuthHelper.isLoggedIn();

    return PopScope(
      canPop: Navigator.canPop(context),
      onPopInvokedWithResult: (didPop, result) {
        if (widget.fromNotification) {
          Get.offAllNamed(RouteHelper.getInitialRoute());
        } else {
          return;
        }
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).cardColor,
        endDrawer: const MenuDrawer(),
        endDrawerEnableOpenDragGesture: false,
        appBar: CustomAppBar(
            lang: longitude,
            lat: latitude,
            address: prefs?.getString('name') ?? 'your_location',
            title: 'loyalty_points'.tr,
            backButton: true,
            onBackPressed: () {
              if (widget.fromNotification) {
                Get.offAllNamed(RouteHelper.getInitialRoute());
              } else {
                Get.back();
              }
            }),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton: isLoggedIn && !ResponsiveHelper.isDesktop(context)
            ? FloatingActionButton.extended(
                backgroundColor: Theme.of(context).primaryColor,
                label: Text('convert_to_wallet_money'.tr,
                    style: robotoBold.copyWith(
                        color: Colors.white,
                        fontSize: Dimensions.fontSizeDefault)),
                onPressed: () {
                  Get.dialog(
                    Dialog(
                        backgroundColor: Colors.transparent,
                        child: LoyaltyBottomSheetWidget(
                          amount: Get.find<ProfileController>()
                                      .userInfoModel!
                                      .loyaltyPoint ==
                                  null
                              ? '0'
                              : Get.find<ProfileController>()
                                  .userInfoModel!
                                  .loyaltyPoint
                                  .toString(),
                        )),
                  );
                },
              )
            : null,
        body: GetBuilder<ProfileController>(builder: (profileController) {
          return isLoggedIn
              ? profileController.userInfoModel != null
                  ? SafeArea(
                      child: RefreshIndicator(
                        onRefresh: () async {
                          Get.find<LoyaltyController>()
                              .getLoyaltyTransactionList('1', true);
                          Get.find<ProfileController>().getUserInfo();
                        },
                        child: SingleChildScrollView(
                          controller: scrollController,
                          child: Column(
                            children: [
                              WebScreenTitleWidget(title: 'loyalty_points'.tr),
                              FooterView(
                                child: SizedBox(
                                  width: Dimensions.webMaxWidth,
                                  child: GetBuilder<LoyaltyController>(
                                      builder: (loyaltyController) {
                                    return ResponsiveHelper.isDesktop(context)
                                        ? Padding(
                                            padding: const EdgeInsets.only(
                                                top: Dimensions
                                                    .paddingSizeDefault),
                                            child: Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Expanded(
                                                      flex: 4,
                                                      child: Column(
                                                        children: [
                                                          Container(
                                                            decoration: ResponsiveHelper
                                                                    .isDesktop(
                                                                        context)
                                                                ? BoxDecoration(
                                                                    color: Theme.of(
                                                                            context)
                                                                        .cardColor,
                                                                    borderRadius:
                                                                        BorderRadius.circular(
                                                                            Dimensions.radiusSmall),
                                                                    boxShadow: const [
                                                                      BoxShadow(
                                                                          color: Colors
                                                                              .black12,
                                                                          blurRadius:
                                                                              5,
                                                                          spreadRadius:
                                                                              1)
                                                                    ],
                                                                  )
                                                                : null,
                                                            padding:
                                                                const EdgeInsets
                                                                    .all(
                                                                    Dimensions
                                                                        .paddingSizeLarge),
                                                            child: LoyaltyCardWidget(
                                                                tooltipController:
                                                                    tooltipController),
                                                          ),
                                                        ],
                                                      )),
                                                  const SizedBox(
                                                      width: Dimensions
                                                          .paddingSizeDefault),
                                                  Expanded(
                                                      flex: 6,
                                                      child: Column(children: [
                                                        Container(
                                                          decoration:
                                                              ResponsiveHelper
                                                                      .isDesktop(
                                                                          context)
                                                                  ? BoxDecoration(
                                                                      color: Theme.of(
                                                                              context)
                                                                          .cardColor,
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              Dimensions.radiusSmall),
                                                                      boxShadow: const [
                                                                        BoxShadow(
                                                                            color: Colors
                                                                                .black12,
                                                                            blurRadius:
                                                                                5,
                                                                            spreadRadius:
                                                                                1)
                                                                      ],
                                                                    )
                                                                  : null,
                                                          padding: const EdgeInsets
                                                              .all(Dimensions
                                                                  .paddingSizeLarge),
                                                          child:
                                                              const LoyaltyHistoryWidget(),
                                                        ),
                                                      ])),
                                                ]),
                                          )
                                        : Column(children: [
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                  top: Dimensions
                                                      .paddingSizeDefault,
                                                  left: Dimensions
                                                      .paddingSizeDefault,
                                                  right: Dimensions
                                                      .paddingSizeDefault),
                                              child: LoyaltyCardWidget(
                                                  tooltipController:
                                                      tooltipController),
                                            ),
                                            const Padding(
                                              padding: EdgeInsets.symmetric(
                                                  horizontal: Dimensions
                                                      .paddingSizeLarge),
                                              child: LoyaltyHistoryWidget(),
                                            )
                                          ]);
                                  }),
                                ),
                              )
                            ],
                          ),
                        ),
                      ),
                    )
                  : const Center(child: CircularProgressIndicator())
              : NotLoggedInScreen(callBack: (value) {
                  initCall();
                  setState(() {});
                });
        }),
      ),
    );
  }
}
