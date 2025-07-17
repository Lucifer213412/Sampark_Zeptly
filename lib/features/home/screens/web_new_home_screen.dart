import 'dart:convert';
import 'dart:developer';

import 'package:geolocator/geolocator.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/common/models/module_model.dart';
import 'package:zapitly_store_at_door/features/address/domain/models/address_model.dart';
import 'package:zapitly_store_at_door/features/banner/controllers/banner_controller.dart';
import 'package:zapitly_store_at_door/features/home/screens/checkuimodel.dart';
import 'package:zapitly_store_at_door/features/home/screens/es.dart';
import 'package:zapitly_store_at_door/features/home/screens/home_society_markets.dart';
import 'package:zapitly_store_at_door/features/home/screens/list_of_scoiety_all.dart';
import 'package:zapitly_store_at_door/features/home/screens/location_model.dart';
import 'package:zapitly_store_at_door/features/home/screens/shared_pref_data_store.dart';
import 'package:zapitly_store_at_door/features/home/widgets/all_store_filter_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/web/web_brands_view_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/web/web_highlight_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/web/web_top_offers_near_me.dart';
import 'package:zapitly_store_at_door/features/item/controllers/campaign_controller.dart';
import 'package:zapitly_store_at_door/features/category/controllers/category_controller.dart';
import 'package:zapitly_store_at_door/features/flash_sale/controllers/flash_sale_controller.dart';
import 'package:zapitly_store_at_door/features/location/controllers/location_controller.dart';
import 'package:zapitly_store_at_door/features/store/controllers/store_controller.dart';
import 'package:zapitly_store_at_door/features/splash/controllers/splash_controller.dart';
import 'package:zapitly_store_at_door/features/home/widgets/web/middle_section_multiple_banner_view_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/web/module_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/web/web_basic_medicine_nearby_view_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/web/web_best_review_item_view_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/web/web_best_store_nearby_view_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/web/web_category_view_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/web/web_common_condition_view_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/web/web_coupon_banner_view_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/web/web_featured_categories_view_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/web/web_flash_sale_view_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/web/web_item_that_you_love_view_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/web/web_just_for_you_view_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/web/web_most_popular_item_banner_view_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/web/web_most_popular_item_view_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/web/web_new_banner_view_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/web/web_new_on_mart_view_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/web/web_new_on_view_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/web/web_populer_store_view_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/web/web_promotional_banner_view_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/web/web_recomanded_store_view_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/web/web_special_offer_view_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/web/web_visit_again_view_widget.dart';
import 'package:zapitly_store_at_door/features/store/screens/store_screen.dart';
import 'package:zapitly_store_at_door/helper/auth_helper.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/common/widgets/footer_view.dart';
import 'package:zapitly_store_at_door/common/widgets/item_view.dart';
import 'package:zapitly_store_at_door/common/widgets/paginated_list_view.dart';
import 'package:zapitly_store_at_door/features/dashboard/widgets/address_bottom_sheet_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zapitly_store_at_door/features/home/widgets/bad_weather_widget.dart';
import 'package:http/http.dart' as http;

class Checkuiscreen extends StatefulWidget {
  final GlobalKey? globalkey;
  final dynamic lat;
  final dynamic lng;
  final ScrollController scrollController;

  Checkuiscreen({
    super.key,
    this.globalkey,
    required this.scrollController,
    this.lat,
    this.lng,
  });

  @override
  State<Checkuiscreen> createState() => _CheckuiscreenState();
}

class _CheckuiscreenState extends State<Checkuiscreen> {
  Checkuimodelsss? check;
  bool showvalue = true;

  var idz;
  var namez;
  var latitude;
  var longitude;
  var notres = false;
  var store;
  var origzones;
  SharedPreferences? prefs;
  String? zoness;

  Future<Map<String, String?>> fetchFullLocation() async {
    // Get the SharedPreferences instance
    prefs = await SharedPreferences.getInstance();

    // Retrieve the values stored in SharedPreferences
    String? id = prefs?.getString('id');
    String? name = prefs?.getString('name');
    String? latitude = prefs?.getString('latitude');
    String? zoneid = prefs?.getString('zoneid');
    zoness = prefs?.getString('zoneid');
    String? country = prefs?.getString('country');
    String? state = prefs?.getString('state');
    String? city = prefs?.getString('city');
    String? pincode = prefs?.getString('pincode');
    String? address = prefs?.getString('address');
    String? createdat = prefs?.getString('createdat');
    String? updatedAt = prefs?.getString('updatedAt');
    String? distance = prefs?.getString('distance');
    log(" %%%%% iddddddddddd ${id} ${name} ${latitude} ${zoneid}");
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

  List<Homesocietymarkets>? homescoiety;

  Future<void> homelocationmarket({var lat, var long}) async {
    try {
      log("the %%%%%%% Numberdaar numberdaar ${lat} and ${long}");
      var response = await http.get(Uri.parse(
          "${AppConstants.baseUrl}${AppConstants.listOfApartments}?radius=5000&lat=${lat.toString()}&lng=${long.toString()}&type_of_place=2"));
      if (response.statusCode == 200) {
        log("Numberdaar numberdaar ${response.statusCode}");
        var jsondecodes = jsonDecode(response.body);
        notres = false;
        // log("---------------${jsondecodes['name']}");
        if (jsondecodes[0]['name'] != null) {
          homescoiety =
              homesocietymarketsFromJson(jsonDecode(jsonEncode(response.body)));
          log("ahiri ${homescoiety}");

          store = true;
          log("Numberdaar numberdaar ${homescoiety?[0].address} ");

          setState(() {});
        } else {
          store = false;
          log("the data is not found Numberdaar numberdaar");
          setState(() {});
        }
        log("check society response Numberdaar numberdaar$jsondecodes");
      } else {
        notres = true;
        log("check society response Numberdaar numberdaar${response.statusCode}");
        setState(() {});
      }
    } catch (e) {
      log("the answers Numberdaar numberdaar ${e}");
      setState(() {});
    }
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
    origzones = prefs.getString("zoneid");
    log("tttttttttttttttttttttttttt ${latitude}");
    log("tttttttttttttttttttttttttt ${longitude}");

    if (latitude != null && longitude != null) {
      locationchecksss(latitude, longitude);

      await homelocationmarket(lat: latitude, long: longitude);
    }
    log("the lll ${latitude} ${longitude}");
    if (prefs.getString('latitude') == null ||
        prefs.getString('longitude') == null ||
        prefs.getString('name') == null ||
        prefs.getString('id') == null) {
      getUserCurrentLocation();
    }
    setState(() {});
  }

  Future<void> getUserCurrentLocation() async {
    await Geolocator.requestPermission()
        .then((value) {})
        .onError((error, stackTrace) async {
      await Geolocator.requestPermission();
      print("ERROR" + error.toString());
    });
    Position postion = await Geolocator.getCurrentPosition();
    await SharedPreferencesHelpersavedata()
        .savelatlng(postion.latitude, postion.longitude);
    double? lats = postion.latitude;
    double? longs = postion.longitude;
    log("%%%% logs ahiri ${lats}");
    if (lats != null && longs != null) {
      locationchecksss(lats, longs);
    }
    // showDialogBox(context, lats: postion.latitude, los: postion.longitude);
  }

  void showDialogBox(BuildContext context, {var lats, var los}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          child: Container(
            width: 250, // Set the width of the dialog
            height: 370, // Set the height of the dialog
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Lottie.asset('assets/map/Animation - 1731498323359.json',
                    width: 200, height: 250, fit: BoxFit.fill),

                const Padding(
                  padding: EdgeInsets.fromLTRB(8.0, 8, 8, 0),
                  child: Text(
                    'Select Society',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text(
                    'Please choose your nearby society',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 15,
                        color: Colors.green,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                InkWell(
                  onTap: () {
                    log("the latitude and longitude system ${lats}  ${los}");
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Listofthesociety(
                          lat: lats,
                          long: los,
                        ),
                      ),
                      (route) =>
                          false, // This removes all routes from the stack, leaving only Listofthesociety
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                        borderRadius:
                            BorderRadius.circular(10), // Uniform radius
                        color: Colors.green),
                    child: const Padding(
                        padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
                        child: Text(
                          "OK",
                          style: TextStyle(color: Colors.white),
                        )),
                  ),
                )
                // TextButton(
                //   child: Text('Click OK'),
                //   onPressed: () {
                //     Navigator.of(context).pop(); // Close the dialog
                //   },
                // ),
              ],
            ),
          ),
        );
      },
    );
  }

  var c = 0;
  List<Locationmodel>? locationdart;

  void locationchecksss(var lat, var long) async {
    try {
      log("the %%%%%%% ${lat} and ${long}");
      var response = await http.get(Uri.parse(
          "${AppConstants.baseUrl}${AppConstants.listOfApartments}?lat=${lat.toString()}&lng=${long.toString()}&radius=500"));
      if (response.statusCode == 200) {
        var jsondecodes = jsonDecode(response.body);
        notres = false;
        // log("---------------${jsondecodes['name']}");
        if (jsondecodes[0]['name'] != null) {
          c = 1;
          locationdart =
              locationmodelFromJson(jsonDecode(jsonEncode(response.body)));
          log("%%%%%%% ahiri ${locationdart}");

          store = true;
          setState(() {});
        } else {
          c = 2;
          store = false;
          log("%%%%%%% the data is not found ");
          setState(() {});
        }
        log("%%%%%%% check society response $jsondecodes");
      } else {
        c = 2;

        notres = true;
        log("%%%%%%% check society response ${response.statusCode}");
        setState(() {});
      }
    } catch (e) {
      notres = true;
      c = 2;

      log("%%%%%%% the answers ${e}");
      setState(() {});
    }
  }

  AddressModel? addressModel;
  AddressModel? getUserAddressFromSharedPref() {
    SharedPreferences sharedPreferences = Get.find<SharedPreferences>();
    AddressModel? addressModel;
    try {
      addressModel = AddressModel.fromJson(
          jsonDecode(sharedPreferences.getString(AppConstants.userAddress)!));
      log('Address Catch exception : ${addressModel.latitude}');
      // if (ResponsiveHelper.isMobile(context)) {
      log("the latitude and longitude kakl ${addressModel.latitude}   ${addressModel.longitude}");
      fetchAndStoreAPIData(
          latitude: addressModel.latitude, longitude: addressModel.longitude);
      // }
    } catch (e) {
      if (!GetPlatform.isWeb) {
        log('Address Catch exception : $e');
      }
    }
    return addressModel;
  }

  Future<void> fetchAndStoreAPIData({var latitude, var longitude}) async {
    final url = Uri.parse(
      'https://demo.aidigitalmart.com/grocery/api/v1/stores/get-stores/all?offset=0&limit=1',
    );

    try {
      final response = await http.get(url, headers: {
        "moduleId": '1',
        "zoneId": '[1]',
        "X-localization": "en",
        "latitude": '${latitude}',
        "longitude": '${longitude}'
      });

      if (response.statusCode == 200) {
        final jsonString = response.body;
        check = checkuimodelsssFromJson(jsonDecode(jsonEncode(response.body)));
        log("check kr length kitne aayi hai ${latitude} ${longitude} ${check?.totalSize}");
        showvalue = false;
        setState(() {});
        if ((int.tryParse(check?.totalSize.toString() ?? '0') ?? 0) < 2) {
          fetchLatLng();
        }
      } else {
        // Future.delayed(Duration(seconds: 0), () {
        showvalue = false;

        log("the length aha ${Get.find<BannerController>().featuredBannerDataList?.length}");
        setState(() {});
        // });
        print(" Data stored successfully. API error: ${response.statusCode}");
      }
    } catch (e) {
      // Future.delayed(Duration(seconds: 0), () {
      showvalue = false;

      log("the length aha ${Get.find<BannerController>().featuredBannerDataList?.length}");
      setState(() {});
      // });
      print(" Data stored successfully.Exception: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    getUserAddressFromSharedPref();
    // fetchAndStoreAPIData();
  }

  @override
  Widget build(BuildContext context) {
    return check == null
        ? const Center(child: CircularProgressIndicator())
        : (int.tryParse(check?.totalSize.toString() ?? '0') ?? 0) == 1
            ? StoreScreen(
                comefrom: true,
                comefromweb: true,
                store: check?.stores?[0],
                fromModule: true,
              )
            : WebNewHomeScreen(
                globalkey: widget.globalkey,
                scrollController: widget.scrollController,
              );
  }
}

class WebNewHomeScreen extends StatefulWidget {
  final GlobalKey? globalkey;

  final ScrollController scrollController;
  const WebNewHomeScreen(
      {super.key, this.globalkey, required this.scrollController});

  @override
  State<WebNewHomeScreen> createState() => _WebNewHomeScreenState();
}

class _WebNewHomeScreenState extends State<WebNewHomeScreen> {
  late bool _isLogin;
  bool active = false;

  void _scrollToSection(GlobalKey key) {
    final context = key.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(context,
          duration: Duration(seconds: 1), curve: Curves.easeInOut);
    }
  }

  @override
  void initState() {
    super.initState();
    _isLogin = AuthHelper.isLoggedIn();
    Get.find<SplashController>().getWebSuggestedLocationStatus();

    // if (_isLogin) {
    //   suggestAddressBottomSheet();
    // }
  }

  // Future<void> suggestAddressBottomSheet() async {
  //   active = await Get.find<LocationController>().checkLocationActive();
  //   if (!Get.find<SplashController>().webSuggestedLocation && active) {
  //     Future.delayed(const Duration(seconds: 1), () {
  //       Get.dialog(const Center(
  //           child: SizedBox(
  //               height: 470,
  //               width: 550,
  //               child: AddressBottomSheetWidget(fromDialog: true))));
  //     });
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    bool isPharmacy = Get.find<SplashController>().module != null &&
        Get.find<SplashController>().module!.moduleType.toString() ==
            AppConstants.pharmacy;
    bool isFood = Get.find<SplashController>().module != null &&
        Get.find<SplashController>().module!.moduleType.toString() ==
            AppConstants.food;
    bool isShop = Get.find<SplashController>().module != null &&
        Get.find<SplashController>().module!.moduleType.toString() ==
            AppConstants.ecommerce;
    Get.find<BannerController>().setCurrentIndex(0, false);
    bool isLoggedIn = AuthHelper.isLoggedIn();

    return Stack(clipBehavior: Clip.none, children: [
      SizedBox(height: context.height),
      CustomScrollView(
        controller: widget.scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Center(
              child: SizedBox(
                  width: Dimensions.webMaxWidth,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 3,
                                child: GetBuilder<BannerController>(
                                    builder: (bannerController) {
                                  return bannerController.bannerImageList ==
                                          null
                                      ? const WebNewBannerViewWidget(
                                          isFeatured: false)
                                      : bannerController
                                              .bannerImageList!.isEmpty
                                          ? const SizedBox()
                                          : const WebNewBannerViewWidget(
                                              isFeatured: false);
                                }),
                              ),
                              const SizedBox(
                                  width: Dimensions.paddingSizeDefault),
                              GetBuilder<StoreController>(
                                  builder: (storeController) {
                                return GetBuilder<FlashSaleController>(
                                    builder: (flashController) {
                                  bool isFlashSaleActive = (flashController
                                              .flashSaleModel?.activeProducts !=
                                          null &&
                                      flashController.flashSaleModel!
                                          .activeProducts!.isNotEmpty);
                                  return Expanded(
                                    flex: 1,
                                    child: isFlashSaleActive
                                        ? const WebFlashSaleViewWidget()
                                        : const WebRecommendedStoreView(),
                                  );
                                });
                              }),
                            ]),
                        const BadWeatherWidget(),
                        GetBuilder<CategoryController>(
                            builder: (categoryController) {
                          return categoryController.categoryList == null
                              ? WebCategoryViewWidget(
                                  categoryController: categoryController)
                              : categoryController.categoryList!.isEmpty
                                  ? const SizedBox()
                                  : WebCategoryViewWidget(
                                      categoryController: categoryController);
                        }),
                        // _isLogin
                        //     ? WebVisitAgainView(fromFood: isFood)
                        //     : const SizedBox(),
                        isPharmacy
                            ? const WebBasicMedicineNearbyViewWidget()
                            : isShop
                                ? const WebMostPopularItemViewWidget(
                                    isShop: true, isFood: false)
                                : const WebSpecialOfferView(
                                    isFood: false, isShop: false),
                        const WebHighlightWidget(),
                        (isPharmacy || isShop)
                            ? const MiddleSectionMultipleBannerViewWidget()
                            : isFood
                                ? const WebBestReviewItemViewWidget()
                                : const WebBestStoreNearbyViewWidget(),
                        isPharmacy
                            ? const WebBestStoreNearbyViewWidget()
                            : isFood
                                ? const WebNewOnViewWidget(isFood: true)
                                : isShop
                                    ? const WebPopularStoresView()
                                    : const WebMostPopularItemViewWidget(
                                        isFood: false, isShop: false),
                        isShop
                            ? const WebBrandsViewWidget()
                            : (isPharmacy || isFood)
                                ? const SizedBox()
                                : const SizedBox(),
                        isPharmacy
                            ? const WebJustForYouViewWidget()
                            : isFood
                                ? const WebItemThatYouLoveViewWidget()
                                : isShop
                                    ? const WebSpecialOfferView(
                                        isFood: false, isShop: true)
                                    : GetBuilder<CampaignController>(
                                        builder: (campaignController) {
                                        return campaignController
                                                    .basicCampaignList ==
                                                null
                                            ? WebMostPopularItemBannerViewWidget(
                                                campaignController:
                                                    campaignController)
                                            : campaignController
                                                    .basicCampaignList!.isEmpty
                                                ? const SizedBox()
                                                : WebMostPopularItemBannerViewWidget(
                                                    campaignController:
                                                        campaignController);
                                      }),
                        isPharmacy
                            ? const WebNewOnViewWidget()
                            : isFood
                                ? const WebMostPopularItemViewWidget(
                                    isFood: true, isShop: false)
                                : isShop
                                    ? const WebBestReviewItemViewWidget()
                                    : const WebBestReviewItemViewWidget(),
                        isPharmacy
                            ? const WebCommonConditionViewWidget()
                            : isFood
                                ? const WebJustForYouViewWidget()
                                : isShop
                                    ? const WebJustForYouViewWidget()
                                    : const SizedBox(),
                        // WebTopOffersNearMe(
                        //     isFood: isFood,
                        //     isPharmacy: isPharmacy,
                        //     isShop: isShop),
                        isPharmacy
                            ? const SizedBox()
                            : isFood
                                ? const WebNewOnMartViewWidget()
                                : isShop
                                    ? const WebFeaturedCategoriesViewWidget()
                                    : const WebJustForYouViewWidget(),
                        (isPharmacy || isFood)
                            ? const SizedBox()
                            : isShop
                                ? const SizedBox()
                                : const WebItemThatYouLoveViewWidget(),
                        (isPharmacy || isFood)
                            ? const SizedBox()
                            : isShop
                                ? const WebItemThatYouLoveForShop()
                                : isLoggedIn
                                    ? const WebCouponBannerViewWidget()
                                    : const SizedBox(),
                        (isPharmacy || isFood)
                            ? const SizedBox()
                            : isShop
                                ? const WebNewOnViewWidget()
                                : const WebNewOnMartViewWidget(),
                        // isFood
                        //     ? const SizedBox()
                        //     : const WebPromotionalBannerView(),
                      ])),
            ),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: SliverDelegate(
              height: 120,
              child: const Column(
                children: [
                  SizedBox(
                    height: 20,
                  ),
                  AllStoreFilterWidget(),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: GetBuilder<StoreController>(builder: (storeController) {
              return FooterView(
                minHeight: 0.30,
                child: Container(
                  // height: 10,
                  color: Colors.grey.shade100,
                  key: widget.globalkey,
                  width: Dimensions.webMaxWidth,
                  child: PaginatedListView(
                    scrollController: widget.scrollController,
                    totalSize: storeController.storeModel?.totalSize,
                    offset: storeController.storeModel?.offset,
                    onPaginate: (int? offset) async =>
                        await storeController.getStoreList(offset!, false),
                    itemView: ItemsView(
                      isStore: true,
                      items: null,
                      stores: storeController.storeModel?.stores,
                      padding: EdgeInsets.symmetric(
                        horizontal: ResponsiveHelper.isDesktop(context)
                            ? Dimensions.paddingSizeExtraSmall
                            : Dimensions.paddingSizeSmall,
                        vertical: ResponsiveHelper.isDesktop(context)
                            ? Dimensions.paddingSizeExtraSmall
                            : 0,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
      const Positioned(
          right: 0, top: 0, bottom: 0, child: Center(child: ModuleWidget())),
    ]);
  }
}

class SliverDelegate extends SliverPersistentHeaderDelegate {
  Widget child;
  double height;

  SliverDelegate({required this.child, this.height = 50});

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return child;
  }

  @override
  double get maxExtent => height;

  @override
  double get minExtent => height;

  @override
  bool shouldRebuild(SliverDelegate oldDelegate) {
    return oldDelegate.maxExtent != height ||
        oldDelegate.minExtent != height ||
        child != oldDelegate.child;
  }
}
