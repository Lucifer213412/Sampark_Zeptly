import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_app_bar.dart';
import 'package:zapitly_store_at_door/common/widgets/footer_view.dart';
import 'package:zapitly_store_at_door/common/widgets/item_view.dart';
import 'package:zapitly_store_at_door/common/widgets/menu_drawer.dart';
import 'package:zapitly_store_at_door/common/widgets/web_page_title_widget.dart';
import 'package:zapitly_store_at_door/features/brands/controllers/brands_controller.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';

class BrandsItemScreen extends StatefulWidget {
  final int brandId;
  final String brandName;
  const BrandsItemScreen(
      {super.key, required this.brandId, required this.brandName});

  @override
  State<BrandsItemScreen> createState() => _BrandsItemScreenState();
}

class _BrandsItemScreenState extends State<BrandsItemScreen> {
  final ScrollController scrollController = ScrollController();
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
    Get.find<BrandsController>().getBrandItemList(widget.brandId, 1, false);
    scrollController.addListener(() {
      if (scrollController.position.pixels ==
              scrollController.position.maxScrollExtent &&
          Get.find<BrandsController>().brandItems != null &&
          !Get.find<BrandsController>().isLoading) {
        int pageSize = (Get.find<BrandsController>().pageSize! / 10).ceil();
        if (Get.find<BrandsController>().offset < pageSize) {
          if (kDebugMode) {
            print('end of the page');
          }
          Get.find<BrandsController>().showBottomLoader();
          Get.find<BrandsController>().getBrandItemList(
              widget.brandId, Get.find<BrandsController>().offset + 1, true);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isDesktop = ResponsiveHelper.isDesktop(context);

    return Scaffold(
      appBar: CustomAppBar(
          lang: longitude,
          lat: latitude,
          address: prefs?.getString('name') ?? 'your_location',
          title: widget.brandName),
      endDrawer: const MenuDrawer(),
      endDrawerEnableOpenDragGesture: false,
      body: GetBuilder<BrandsController>(builder: (brandsController) {
        return SingleChildScrollView(
          controller: scrollController,
          child: FooterView(
            child: Column(children: [
              WebScreenTitleWidget(title: widget.brandName),
              SizedBox(
                width: Dimensions.webMaxWidth,
                child: brandsController.brandItems != null
                    ? brandsController.brandItems!.isNotEmpty
                        ? ItemsView(
                            isStore: false,
                            items: brandsController.brandItems,
                            stores: null,
                            noDataText: 'no_brand_item_found'.tr)
                        : Center(
                            child: Padding(
                                padding: EdgeInsets.only(
                                    top: isDesktop
                                        ? context.height * 0.3
                                        : context.height * 0.4),
                                child: Text('no_brand_item_found'.tr)))
                    : const BrandItemScreenShimmer(),
              ),
              brandsController.isLoading
                  ? Center(
                      child: Padding(
                      padding:
                          const EdgeInsets.all(Dimensions.paddingSizeSmall),
                      child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                              Theme.of(context).primaryColor)),
                    ))
                  : const SizedBox(),
            ]),
          ),
        );
      }),
    );
  }
}

class BrandItemScreenShimmer extends StatelessWidget {
  const BrandItemScreenShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveHelper.isDesktop(context)
        ? GridView.builder(
            shrinkWrap: true,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisExtent: 150,
            ),
            itemCount: 12,
            itemBuilder: (context, index) {
              return Shimmer(
                duration: const Duration(seconds: 2),
                enabled: true,
                colorOpacity: 0.1,
                child: Container(
                  height: 100,
                  margin: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                  padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                  decoration: BoxDecoration(
                    color: Get.isDarkMode
                        ? Colors.white.withOpacity(0.05)
                        : Colors.grey[300],
                    borderRadius:
                        BorderRadius.circular(Dimensions.radiusDefault),
                    boxShadow: [
                      BoxShadow(
                          color: Get.isDarkMode
                              ? Colors.black12
                              : Colors.grey.withOpacity(0.1),
                          spreadRadius: 1,
                          blurRadius: 5,
                          offset: const Offset(0, 1))
                    ],
                  ),
                  child: Row(children: [
                    Container(
                      height: 80,
                      width: 80,
                      decoration: BoxDecoration(
                        borderRadius:
                            BorderRadius.circular(Dimensions.radiusDefault),
                        color: Get.isDarkMode
                            ? Theme.of(context).disabledColor.withOpacity(0.2)
                            : Theme.of(context).cardColor,
                      ),
                    ),
                    const SizedBox(width: Dimensions.paddingSizeSmall),
                    Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                                height: 20,
                                width: double.maxFinite,
                                color: Get.isDarkMode
                                    ? Theme.of(context)
                                        .disabledColor
                                        .withOpacity(0.2)
                                    : Theme.of(context).cardColor),
                            const SizedBox(height: Dimensions.paddingSizeSmall),
                            Container(
                                height: 15,
                                width: double.maxFinite,
                                color: Get.isDarkMode
                                    ? Theme.of(context)
                                        .disabledColor
                                        .withOpacity(0.2)
                                    : Theme.of(context).cardColor),
                            const SizedBox(height: Dimensions.paddingSizeSmall),
                            Container(
                                height: 15,
                                width: double.maxFinite,
                                color: Get.isDarkMode
                                    ? Theme.of(context)
                                        .disabledColor
                                        .withOpacity(0.2)
                                    : Theme.of(context).cardColor),
                          ]),
                    ),
                  ]),
                ),
              );
            },
          )
        : ListView.builder(
            itemCount: 8,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              return Shimmer(
                duration: const Duration(seconds: 2),
                enabled: true,
                colorOpacity: 0.1,
                child: Container(
                  height: 100,
                  margin: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                  padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                  decoration: BoxDecoration(
                    color: Get.isDarkMode
                        ? Colors.white.withOpacity(0.05)
                        : Colors.grey[300],
                    borderRadius:
                        BorderRadius.circular(Dimensions.radiusDefault),
                    boxShadow: [
                      BoxShadow(
                          color: Get.isDarkMode
                              ? Colors.black12
                              : Colors.grey.withOpacity(0.1),
                          spreadRadius: 1,
                          blurRadius: 5,
                          offset: const Offset(0, 1))
                    ],
                  ),
                  child: Row(children: [
                    Container(
                      height: 80,
                      width: 80,
                      decoration: BoxDecoration(
                        borderRadius:
                            BorderRadius.circular(Dimensions.radiusDefault),
                        color: Get.isDarkMode
                            ? Theme.of(context).disabledColor.withOpacity(0.2)
                            : Theme.of(context).cardColor,
                      ),
                    ),
                    const SizedBox(width: Dimensions.paddingSizeSmall),
                    Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                                height: 20,
                                width: double.maxFinite,
                                color: Get.isDarkMode
                                    ? Theme.of(context)
                                        .disabledColor
                                        .withOpacity(0.2)
                                    : Theme.of(context).cardColor),
                            const SizedBox(height: Dimensions.paddingSizeSmall),
                            Container(
                                height: 15,
                                width: double.maxFinite,
                                color: Get.isDarkMode
                                    ? Theme.of(context)
                                        .disabledColor
                                        .withOpacity(0.2)
                                    : Theme.of(context).cardColor),
                            const SizedBox(height: Dimensions.paddingSizeSmall),
                            Container(
                                height: 15,
                                width: double.maxFinite,
                                color: Get.isDarkMode
                                    ? Theme.of(context)
                                        .disabledColor
                                        .withOpacity(0.2)
                                    : Theme.of(context).cardColor),
                          ]),
                    ),
                  ]),
                ),
              );
            },
          );
  }
}
