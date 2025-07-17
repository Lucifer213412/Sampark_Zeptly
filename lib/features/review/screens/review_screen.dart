import 'dart:developer';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/common/widgets/web_page_title_widget.dart';
import 'package:zapitly_store_at_door/features/review/controllers/review_controller.dart';
import 'package:zapitly_store_at_door/features/review/widgets/rating_widget.dart';
import 'package:zapitly_store_at_door/features/review/widgets/review_list_widget.dart';
import 'package:zapitly_store_at_door/features/store/domain/models/store_model.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_app_bar.dart';
import 'package:zapitly_store_at_door/common/widgets/footer_view.dart';
import 'package:zapitly_store_at_door/common/widgets/menu_drawer.dart';
import 'package:zapitly_store_at_door/common/widgets/no_data_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ReviewScreen extends StatefulWidget {
  final String? storeName;
  final String? storeID;
  final Store? store;
  const ReviewScreen(
      {super.key, required this.storeID, this.storeName, this.store});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  final ScrollController _scrollController = ScrollController();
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
    Get.find<ReviewController>().getStoreReviewList(widget.storeID);
  }

  @override
  Widget build(BuildContext context) {
    bool isDesktop = ResponsiveHelper.isDesktop(context);

    return Scaffold(
      appBar: CustomAppBar(
          lang: longitude,
          lat: latitude,
          address: prefs?.getString('name') ?? 'your_location',
          title: widget.storeName ?? 'store_reviews'.tr),
      endDrawer: const MenuDrawer(),
      endDrawerEnableOpenDragGesture: false,
      body: GetBuilder<ReviewController>(builder: (reviewController) {
        return reviewController.storeReviewList != null
            ? reviewController.storeReviewList!.isNotEmpty
                ? RefreshIndicator(
                    onRefresh: () async {
                      await reviewController.getStoreReviewList(widget.storeID);
                    },
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: FooterView(
                        child: Column(children: [
                          WebScreenTitleWidget(
                              title: widget.storeName ?? 'store_reviews'.tr),
                          Center(
                              child: SizedBox(
                            width: Dimensions.webMaxWidth,
                            child: Padding(
                              padding: const EdgeInsets.all(
                                  Dimensions.paddingSizeDefault),
                              child: isDesktop
                                  ? Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                          Expanded(
                                              flex: 4,
                                              child: RatingWidget(
                                                  averageRating:
                                                      widget.store?.avgRating ??
                                                          0,
                                                  ratingCount: widget
                                                          .store?.ratingCount ??
                                                      0,
                                                  reviewCommentCount: widget
                                                          .store
                                                          ?.reviewsCommentsCount ??
                                                      0,
                                                  ratings:
                                                      widget.store?.ratings)),
                                          const SizedBox(
                                              width:
                                                  Dimensions.paddingSizeLarge),
                                          Expanded(
                                            flex: 6,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 40),
                                              height: 600,
                                              decoration: BoxDecoration(
                                                color:
                                                    Theme.of(context).cardColor,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        Dimensions.radiusSmall),
                                                boxShadow: [
                                                  BoxShadow(
                                                      color: Colors.grey
                                                          .withOpacity(0.1),
                                                      spreadRadius: 1,
                                                      blurRadius: 10,
                                                      offset:
                                                          const Offset(0, 1))
                                                ],
                                              ),
                                              child: ReviewListWidget(
                                                  reviewController:
                                                      reviewController,
                                                  storeName: widget.storeName),
                                            ),
                                          ),
                                        ])
                                  : Column(children: [
                                      RatingWidget(
                                          averageRating:
                                              widget.store?.avgRating ?? 0,
                                          ratingCount:
                                              widget.store?.ratingCount ?? 0,
                                          reviewCommentCount: widget.store
                                                  ?.reviewsCommentsCount ??
                                              0,
                                          ratings: widget.store?.ratings),
                                      const SizedBox(
                                          height: Dimensions.paddingSizeLarge),
                                      ReviewListWidget(
                                          reviewController: reviewController,
                                          storeName: widget.storeName),
                                    ]),
                            ),
                          )),
                        ]),
                      ),
                    ),
                  )
                : Center(
                    child: NoDataScreen(
                        text: 'no_review_found'.tr, showFooter: true))
            : const Center(child: CircularProgressIndicator());
      }),
    );
  }
}
