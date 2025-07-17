import 'dart:convert';
import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart';
import 'package:geolocator/geolocator.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upgrader/upgrader.dart';
import 'package:zapitly_store_at_door/api/api_client.dart';
import 'package:zapitly_store_at_door/common/controllers/theme_controller.dart';
import 'package:zapitly_store_at_door/features/address/domain/models/address_model.dart';
import 'package:zapitly_store_at_door/features/banner/controllers/banner_controller.dart';
import 'package:zapitly_store_at_door/features/brands/controllers/brands_controller.dart';
import 'package:zapitly_store_at_door/features/cart/domain/models/online_cart_model.dart';
import 'package:zapitly_store_at_door/features/home/controllers/advertisement_controller.dart';
import 'package:zapitly_store_at_door/features/home/controllers/home_controller.dart';
import 'package:zapitly_store_at_door/features/home/screens/all_markets.dart';
import 'package:zapitly_store_at_door/features/home/screens/barcode_scanner.dart';
import 'package:zapitly_store_at_door/features/home/screens/checkuimodel.dart';
import 'package:zapitly_store_at_door/features/home/screens/home_society_markets.dart';
import 'package:zapitly_store_at_door/features/home/screens/list_of_scoiety_all.dart';
import 'package:zapitly_store_at_door/features/home/screens/location_model.dart';
import 'package:zapitly_store_at_door/features/home/screens/modules/all_market_Stores.dart';
import 'package:zapitly_store_at_door/features/home/screens/modules/scoiety_stores_model.dart';
import 'package:zapitly_store_at_door/features/home/screens/shared_pref_data_store.dart';
import 'package:zapitly_store_at_door/features/home/screens/user_subscription.dart';
import 'package:zapitly_store_at_door/features/home/widgets/all_store_filter_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/cashback_logo_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/cashback_dialog_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/refer_bottom_sheet_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/web/web_special_offer_view_widget.dart';
import 'package:zapitly_store_at_door/features/item/controllers/campaign_controller.dart';
import 'package:zapitly_store_at_door/features/category/controllers/category_controller.dart';
import 'package:zapitly_store_at_door/features/coupon/controllers/coupon_controller.dart';
import 'package:zapitly_store_at_door/features/flash_sale/controllers/flash_sale_controller.dart';
import 'package:zapitly_store_at_door/features/language/controllers/language_controller.dart';
import 'package:zapitly_store_at_door/features/location/controllers/location_controller.dart';
import 'package:zapitly_store_at_door/features/notification/controllers/notification_controller.dart';
import 'package:zapitly_store_at_door/features/item/controllers/item_controller.dart';
import 'package:zapitly_store_at_door/features/store/controllers/store_controller.dart';
import 'package:zapitly_store_at_door/features/splash/controllers/splash_controller.dart';
import 'package:zapitly_store_at_door/features/profile/controllers/profile_controller.dart';
import 'package:zapitly_store_at_door/features/address/controllers/address_controller.dart';
import 'package:zapitly_store_at_door/features/home/screens/modules/food_home_screen.dart';
import 'package:zapitly_store_at_door/features/home/screens/modules/grocery_home_screen.dart';
import 'package:zapitly_store_at_door/features/home/screens/modules/pharmacy_home_screen.dart';
import 'package:zapitly_store_at_door/features/home/screens/modules/shop_home_screen.dart';
import 'package:zapitly_store_at_door/features/parcel/controllers/parcel_controller.dart';
import 'package:zapitly_store_at_door/features/store/screens/store_screen.dart';
import 'package:zapitly_store_at_door/helper/address_helper.dart';
import 'package:zapitly_store_at_door/helper/auth_helper.dart';
import 'package:zapitly_store_at_door/helper/module_helper.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/helper/route_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/util/styles.dart';
import 'package:zapitly_store_at_door/common/widgets/item_view.dart';
import 'package:http/http.dart' as http;

import 'package:zapitly_store_at_door/common/widgets/menu_drawer.dart';
import 'package:zapitly_store_at_door/common/widgets/paginated_list_view.dart';
import 'package:zapitly_store_at_door/common/widgets/web_menu_bar.dart';
import 'package:zapitly_store_at_door/features/home/screens/web_new_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zapitly_store_at_door/features/home/widgets/module_view.dart';
import 'package:zapitly_store_at_door/features/parcel/screens/parcel_category_screen.dart';
import 'package:zapitly_store_at_door/features/cart/controllers/cart_controller.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static Future<void> loadData(bool reload, {bool fromModule = false}) async {
    Get.find<LocationController>().syncZoneData();
    Get.find<FlashSaleController>().setEmptyFlashSale(fromModule: fromModule);
    // print('------------call from home');
    // await Get.find<CartController>().getCartDataOnline();
    if (AuthHelper.isLoggedIn()) {
      Get.find<StoreController>()
          .getVisitAgainStoreList(fromModule: fromModule);
    }
    if (Get.find<SplashController>().module != null &&
        !Get.find<SplashController>()
            .configModel!
            .moduleConfig!
            .module!
            .isParcel!) {
      Get.find<BannerController>().getBannerList(reload);
      Get.find<StoreController>().getRecommendedStoreList();
      if (Get.find<SplashController>().module!.moduleType.toString() ==
          AppConstants.grocery) {
        Get.find<FlashSaleController>().getFlashSale(reload, false);
      }
      if (Get.find<SplashController>().module!.moduleType.toString() ==
          AppConstants.ecommerce) {
        Get.find<ItemController>().getFeaturedCategoriesItemList(false, false);
        Get.find<FlashSaleController>().getFlashSale(reload, false);
        Get.find<BrandsController>().getBrandList();
      }
      Get.find<BannerController>().getPromotionalBannerList(reload);
      Get.find<ItemController>().getDiscountedItemList(reload, false, 'all');
      Get.find<CategoryController>().getCategoryList(reload);
      Get.find<StoreController>().getPopularStoreList(reload, 'all', false);
      Get.find<CampaignController>().getBasicCampaignList(reload);
      Get.find<CampaignController>().getItemCampaignList(reload);
      Get.find<ItemController>().getPopularItemList(reload, 'all', false);
      Get.find<StoreController>().getLatestStoreList(reload, 'all', false);
      Get.find<StoreController>().getTopOfferStoreList(reload, false);
      Get.find<ItemController>().getReviewedItemList(reload, 'all', false);
      Get.find<ItemController>().getRecommendedItemList(reload, 'all', false);
      Get.find<StoreController>().getStoreList(1, reload);
      Get.find<AdvertisementController>().getAdvertisementList();
    }
    if (AuthHelper.isLoggedIn()) {
      // Get.find<StoreController>().getVisitAgainStoreList(fromModule: fromModule);
      await Get.find<ProfileController>().getUserInfo();
      Get.find<NotificationController>().getNotificationList(reload);
      Get.find<CouponController>().getCouponList();
    }
    Get.find<SplashController>().getModules();
    if (Get.find<SplashController>().module == null &&
        Get.find<SplashController>().configModel!.module == null) {
      Get.find<BannerController>().getFeaturedBanner();
      Get.find<StoreController>().getFeaturedStoreList();
      if (AuthHelper.isLoggedIn()) {
        Get.find<AddressController>().getAddressList();
      }
    }
    if (Get.find<SplashController>().module != null &&
        Get.find<SplashController>()
            .configModel!
            .moduleConfig!
            .module!
            .isParcel!) {
      Get.find<ParcelController>().getParcelCategoryList();
    }
    if (Get.find<SplashController>().module != null &&
        Get.find<SplashController>().module!.moduleType.toString() ==
            AppConstants.pharmacy) {
      Get.find<ItemController>().getBasicMedicine(reload, false);
      Get.find<StoreController>().getFeaturedStoreList();
      await Get.find<ItemController>().getCommonConditions(false);
      if (Get.find<ItemController>().commonConditions!.isNotEmpty) {
        Get.find<ItemController>().getConditionsWiseItem(
            Get.find<ItemController>().commonConditions![0].id!, false);
      }
    }
  }

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  bool searchBgShow = false;
  final GlobalKey _headerKey = GlobalKey();
  var locate, valuecheck;
  SharedPreferences? prefs;
  ApiClient? apiClient;
  SharedPreferences? sharedPreferences;

  String? zoness;
  Future<Map<String, String?>> fetchFullLocation() async {
    // Get the SharedPreferences instance
    prefs = await SharedPreferences.getInstance();

    // Retrieve the values stored in SharedPreferences
    String? id = prefs?.getString('id');
    String? name = prefs?.getString('name');
    log("rao rao rao r4 qqqqqqqq ${prefs?.getString('name')}");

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

  Scoietystores? scoietystores;
  void location({var lat, var long}) async {
    try {
      log("the %%%%%%% ${lat} and ${long}");
      var response = await http.get(Uri.parse(
          "${AppConstants.baseUrl}${AppConstants.listOfApartments}?lat=${lat.toString()}&lng=${long.toString()}&type_of_place=2"));
      if (response.statusCode == 200) {
        var jsondecodes = jsonDecode(response.body);
        notres = false;
        // log("---------------${jsondecodes['name']}");
        if (jsondecodes[0]['name'] != null) {
          locationdart =
              locationmodelFromJson(jsonDecode(jsonEncode(response.body)));
          log("ahiri ${locationdart}");

          store = true;
          setState(() {});
        } else {
          store = false;
          log("the data is not found ");
          setState(() {});
        }
        log("check society response $jsondecodes");
      } else {
        notres = true;
        log("check society response ${response.statusCode}");
        setState(() {});
      }
    } catch (e) {
      log("the answers ${e}");
      setState(() {});
    }
  }

  var idz;
  var namez;
  var latitude;
  var longitude;
  var notres = false;
  var store;
  var origzones;
  List<Locationmodel>? locationdart;
  var c = 0;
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

  final GlobalKey globalkeyscroll = GlobalKey();
  final GlobalKey _key =
      GlobalKey(); // GlobalKey to track the height of the container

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
    showDialogBox(context, lats: postion.latitude, los: postion.longitude);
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

  void datas() async {
    Map<String, String?> data =
        await SharedPreferencesHelpersavedata().getData();
    locate = data['name'];
    valuecheck = data['valuesave'];
    log('ID rassoss: ${data['id']}, Name: ${data['name']} value ${data['valuesave']}');
  }

  var marketnotes = false;
  List<Locationmodel>? market;
  var markets = false;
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

  int? myValue;
  bool showvalue = true;
  Future<void> checkValueAndNavigate() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? value = prefs.getInt('myValue');

    // if (value == 1) {
    // Simulate loading, then update to 2 and navigate
    await Future.delayed(Duration(seconds: 2));
    await prefs.setInt('myValue', 2);
    value = prefs.getInt('myValue');

    setState(() {
      myValue = value;
    });
    // }
  }

  Checkuimodelsss? check;
  AddressModel? addressModel;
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
        log("check kr length kitne aayi hai ${check?.totalSize}");
        showvalue = false;
        setState(() {});
        // if (check?.totalSize.toString() != '1') {
        fetchLatLng();
        // }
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

  AddressModel? getUserAddressFromSharedPref() {
    SharedPreferences sharedPreferences = Get.find<SharedPreferences>();
    AddressModel? addressModel;
    try {
      addressModel = AddressModel.fromJson(
          jsonDecode(sharedPreferences.getString(AppConstants.userAddress)!));
      log('Address Catch exception : ${addressModel.latitude}');
      // if (ResponsiveHelper.isMobile(context)) {
      log("the latitude and longitude ${addressModel.latitude}   ${addressModel.longitude}");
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getUserAddressFromSharedPref();

      checkValueAndNavigate();
      log("ahirs length kitne aayi ${Get.find<BannerController>().featuredBannerDataList?.length}");
      Get.find<CartController>().cartList;
      datas();

      HomeScreen.loadData(false).then((value) {
        Get.find<SplashController>().getReferBottomSheetStatus();

        if ((Get.find<ProfileController>().userInfoModel?.isValidForDiscount ??
                false) &&
            Get.find<SplashController>().showReferBottomSheet) {
          _showReferBottomSheet();
        }
      });
    });

    if (!ResponsiveHelper.isWeb()) {
      Get.find<LocationController>().getZone(
          AddressHelper.getUserAddressFromSharedPref()!.latitude,
          AddressHelper.getUserAddressFromSharedPref()!.longitude,
          false,
          updateInAddress: true);
    }

    _scrollController.addListener(() {
      if (_scrollController.position.userScrollDirection ==
          ScrollDirection.reverse) {
        if (Get.find<HomeController>().showFavButton) {
          Get.find<HomeController>().changeFavVisibility();
          Future.delayed(const Duration(milliseconds: 800),
              () => Get.find<HomeController>().changeFavVisibility());
        }
      } else {
        if (Get.find<HomeController>().showFavButton) {
          Get.find<HomeController>().changeFavVisibility();
          Future.delayed(const Duration(milliseconds: 800),
              () => Get.find<HomeController>().changeFavVisibility());
        }
      }
    });
  }

  @override
  void dispose() {
    super.dispose();
    _scrollController.dispose();
  }

  void _showReferBottomSheet() {
    ResponsiveHelper.isDesktop(context)
        ? Get.dialog(
            Dialog(
              shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(Dimensions.radiusExtraLarge)),
              insetPadding: const EdgeInsets.all(22),
              clipBehavior: Clip.antiAliasWithSaveLayer,
              child: const ReferBottomSheetWidget(),
            ),
            useSafeArea: false,
          ).then((value) =>
            Get.find<SplashController>().saveReferBottomSheetStatus(false))
        : showModalBottomSheet(
            isScrollControlled: true,
            useRootNavigator: true,
            context: Get.context!,
            backgroundColor: Colors.white,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(Dimensions.radiusExtraLarge),
                  topRight: Radius.circular(Dimensions.radiusExtraLarge)),
            ),
            builder: (context) {
              return ConstrainedBox(
                constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.8),
                child: const ReferBottomSheetWidget(),
              );
            },
          ).then((value) =>
            Get.find<SplashController>().saveReferBottomSheetStatus(false));
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SplashController>(builder: (splashController) {
      if (splashController.moduleList != null &&
          splashController.moduleList!.length == 1) {
        splashController.switchModule(0, true);
      }
      bool showMobileModule = !ResponsiveHelper.isDesktop(context) &&
          splashController.module == null &&
          splashController.configModel!.module == null;
      log("the module of the mobile is the ${showMobileModule} ---respnseive ${!ResponsiveHelper.isDesktop(context)}  ---> safety ${splashController.module?.moduleName ?? ""}  last--> ${splashController.configModel!.module?.moduleName ?? ""}");
      bool isParcel = splashController.module != null &&
          splashController.configModel!.moduleConfig!.module!.isParcel!;
      bool isPharmacy = splashController.module != null &&
          splashController.module!.moduleType.toString() ==
              AppConstants.pharmacy;
      bool isFood = splashController.module != null &&
          splashController.module!.moduleType.toString() == AppConstants.food;
      bool isShop = splashController.module != null &&
          splashController.module!.moduleType.toString() ==
              AppConstants.ecommerce;
      bool isGrocery = splashController.module != null &&
          splashController.module!.moduleType.toString() ==
              AppConstants.grocery;

      return GetBuilder<HomeController>(builder: (homeController) {
        log("rao rao rao r4 ${prefs?.getString('name')}");
        return Scaffold(
          appBar: ResponsiveHelper.isDesktop(context)
              ? WebMenuBar(
                  store: "Choose Your Store Before Proceeding",
                  num: "1",
                  lang: longitude,
                  lat: latitude,
                  token: '${prefs?.getString(AppConstants.token)}',
                  zones: zoness,
                  address: prefs?.getString('name') ?? ' ',
                )
              : null,
          endDrawer: const MenuDrawer(),
          endDrawerEnableOpenDragGesture: false,
          backgroundColor: Theme.of(context).colorScheme.surface,
          body: UpgradeAlert(
            child: SafeArea(
              child: showvalue == true
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Colors.green,
                      ),
                    )
                  :
                  // ||
                  //         Get.find<BannerController>()
                  //                 .featuredBannerDataList
                  //                 ?.length ==
                  //             1
                  // ? const Center(
                  //     child: CircularProgressIndicator(),
                  //   )
                  // :
                  isParcel
                      ? const ParcelCategoryScreen()
                      : SafeArea(
                          child: RefreshIndicator(
                            onRefresh: () async {
                              splashController.setRefreshing(true);
                              if (Get.find<SplashController>().module != null) {
                                await Get.find<LocationController>()
                                    .syncZoneData();
                                await Get.find<BannerController>()
                                    .getBannerList(true);
                                if (isGrocery) {
                                  await Get.find<FlashSaleController>()
                                      .getFlashSale(true, true);
                                }
                                await Get.find<BannerController>()
                                    .getPromotionalBannerList(true);
                                await Get.find<ItemController>()
                                    .getDiscountedItemList(true, false, 'all');
                                await Get.find<CategoryController>()
                                    .getCategoryList(true);
                                await Get.find<StoreController>()
                                    .getPopularStoreList(true, 'all', false);
                                await Get.find<CampaignController>()
                                    .getItemCampaignList(true);
                                Get.find<CampaignController>()
                                    .getBasicCampaignList(true);
                                await Get.find<ItemController>()
                                    .getPopularItemList(true, 'all', false);
                                await Get.find<StoreController>()
                                    .getLatestStoreList(true, 'all', false);
                                await Get.find<StoreController>()
                                    .getTopOfferStoreList(true, false);
                                await Get.find<ItemController>()
                                    .getReviewedItemList(true, 'all', false);
                                await Get.find<StoreController>()
                                    .getStoreList(1, true);
                                Get.find<AdvertisementController>()
                                    .getAdvertisementList();
                                if (AuthHelper.isLoggedIn()) {
                                  await Get.find<ProfileController>()
                                      .getUserInfo();
                                  await Get.find<NotificationController>()
                                      .getNotificationList(true);
                                  Get.find<CouponController>().getCouponList();
                                }
                                if (isPharmacy) {
                                  Get.find<ItemController>()
                                      .getBasicMedicine(true, true);
                                  Get.find<ItemController>()
                                      .getCommonConditions(true);
                                }
                                if (isShop) {
                                  await Get.find<FlashSaleController>()
                                      .getFlashSale(true, true);
                                  Get.find<ItemController>()
                                      .getFeaturedCategoriesItemList(
                                          true, true);
                                  Get.find<BrandsController>().getBrandList();
                                }
                              } else {
                                await Get.find<BannerController>()
                                    .getFeaturedBanner();
                                await Get.find<SplashController>().getModules();
                                if (AuthHelper.isLoggedIn()) {
                                  await Get.find<AddressController>()
                                      .getAddressList();
                                }
                                await Get.find<StoreController>()
                                    .getFeaturedStoreList();
                              }
                              splashController.setRefreshing(false);
                            },
                            child: ResponsiveHelper.isDesktop(context)
                                ?
                                // check?.totalSize.toString() == '1'
                                //     ? StoreScreen(
                                //         comefrom: true,
                                //         comefromweb: true,
                                //         store: check?.stores?[0],
                                //         fromModule: true,
                                //       )
                                //     : WebNewHomeScreen(
                                //         globalkey: globalkeyscroll,
                                //         scrollController: _scrollController,
                                //       )
                                Checkuiscreen(
                                    lat:
                                        addressModel?.latitude.toString() ?? "",
                                    lng: addressModel?.longitude.toString() ??
                                        "",
                                    globalkey: globalkeyscroll,
                                    scrollController: _scrollController,
                                  )
                                : CustomScrollView(
                                    controller: _scrollController,
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    slivers: [
                                      /// App Bar
                                      SliverAppBar(
                                        floating: true,
                                        elevation: 0,
                                        automaticallyImplyLeading: false,
                                        surfaceTintColor: Theme.of(context)
                                            .colorScheme
                                            .surface,
                                        backgroundColor:
                                            ResponsiveHelper.isDesktop(context)
                                                ? Colors.transparent
                                                : Theme.of(context)
                                                    .colorScheme
                                                    .surface,
                                        title: Center(
                                            child: Container(
                                          width: Dimensions.webMaxWidth,
                                          height:
                                              Get.find<LocalizationController>()
                                                      .isLtr
                                                  ? 60
                                                  : 70,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .surface,
                                          child: Row(children: [
                                            (splashController.module != null &&
                                                    splashController
                                                            .configModel!
                                                            .module ==
                                                        null &&
                                                    splashController
                                                            .moduleList !=
                                                        null &&
                                                    splashController.moduleList!
                                                            .length !=
                                                        1)
                                                ? InkWell(
                                                    onTap: () {
                                                      splashController
                                                          .removeModule();
                                                      Get.find<
                                                              StoreController>()
                                                          .resetStoreData();
                                                    },
                                                    child: Image.asset(
                                                        Images.moduleIcon,
                                                        height: 25,
                                                        width: 25,
                                                        color: Theme.of(context)
                                                            .textTheme
                                                            .bodyLarge!
                                                            .color),
                                                  )
                                                : const SizedBox(),
                                            SizedBox(
                                                width: (splashController
                                                                .module !=
                                                            null &&
                                                        splashController
                                                                .configModel!
                                                                .module ==
                                                            null &&
                                                        splashController
                                                                .moduleList !=
                                                            null &&
                                                        splashController
                                                                .moduleList!
                                                                .length !=
                                                            1)
                                                    ? Dimensions
                                                        .paddingSizeSmall
                                                    : 0),
                                            Expanded(
                                                child: Padding(
                                              padding: EdgeInsets.symmetric(
                                                vertical:
                                                    Dimensions.paddingSizeSmall,
                                                horizontal:
                                                    ResponsiveHelper.isDesktop(
                                                            context)
                                                        ? Dimensions
                                                            .paddingSizeSmall
                                                        : 0,
                                              ),
                                              child: GetBuilder<
                                                      LocationController>(
                                                  builder:
                                                      (locationController) {
                                                return Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      InkWell(
                                                        onTap: () {
                                                          Navigator.push(
                                                            context,
                                                            MaterialPageRoute(
                                                              builder: (context) =>
                                                                  Listofthesociety(
                                                                lat: latitude,
                                                                long: longitude,
                                                              ),
                                                            ),
                                                          );
                                                        },
                                                        child: Text(
                                                          // AuthHelper.isLoggedIn()
                                                          //     ? AddressHelper
                                                          //             .getUserAddressFromSharedPref()!
                                                          //         .addressType!
                                                          //         .tr
                                                          prefs?.getString(
                                                                  'name') ??
                                                              'Your Location',
                                                          style: robotoMedium.copyWith(
                                                              color: Theme.of(
                                                                      context)
                                                                  .textTheme
                                                                  .bodyLarge!
                                                                  .color,
                                                              fontSize: Dimensions
                                                                  .fontSizeDefault),
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        ),
                                                      ),
                                                      Row(children: [
                                                        Flexible(
                                                          child: Text(
                                                            // AddressHelper
                                                            //         .getUserAddressFromSharedPref()!
                                                            //     .address!,
                                                            prefs?.getString(
                                                                    'name') ??
                                                                'Your Location',

                                                            style: robotoRegular.copyWith(
                                                                color: Theme.of(
                                                                        context)
                                                                    .disabledColor,
                                                                fontSize: Dimensions
                                                                    .fontSizeSmall),
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                          ),
                                                        ),
                                                        Icon(Icons.expand_more,
                                                            color: Theme.of(
                                                                    context)
                                                                .disabledColor,
                                                            size: 18),
                                                      ]),
                                                    ]);
                                              }),
                                            )),
                                            AuthHelper.isLoggedIn()
                                                ? InkWell(
                                                    onTap: () {
                                                      // Ensure you have an instance of the AddressController

                                                      Navigator.push(
                                                          context,
                                                          MaterialPageRoute(
                                                              builder: (context) =>
                                                                  UserSubscriptions(
                                                                    initialTabIndex:
                                                                        0,
                                                                    latitude:
                                                                        latitude,
                                                                    longitude:
                                                                        longitude,
                                                                    zoneid:
                                                                        zoness,
                                                                    token:
                                                                        '${prefs?.getString(AppConstants.token)}',
                                                                  )));
                                                    },
                                                    child: const Padding(
                                                      padding:
                                                          EdgeInsets.all(8.0),
                                                      child: Icon(
                                                          Icons.calendar_month),
                                                    ))
                                                : const SizedBox(),
                                            const SizedBox(width: 10),
                                            InkWell(
                                                onTap: () {
                                                  Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                          builder: (context) =>
                                                              const Barcodeui()));
                                                },
                                                child:
                                                    const Icon(Icons.qr_code)),
                                            const SizedBox(width: 10),
                                            InkWell(
                                              child: GetBuilder<
                                                      NotificationController>(
                                                  builder:
                                                      (notificationController) {
                                                return Stack(children: [
                                                  Icon(CupertinoIcons.bell,
                                                      size: 25,
                                                      color: Theme.of(context)
                                                          .textTheme
                                                          .bodyLarge!
                                                          .color),
                                                  notificationController
                                                          .hasNotification
                                                      ? Positioned(
                                                          top: 0,
                                                          right: 0,
                                                          child: Container(
                                                            height: 10,
                                                            width: 10,
                                                            decoration:
                                                                BoxDecoration(
                                                              color: Theme.of(
                                                                      context)
                                                                  .primaryColor,
                                                              shape: BoxShape
                                                                  .circle,
                                                              border: Border.all(
                                                                  width: 1,
                                                                  color: Theme.of(
                                                                          context)
                                                                      .cardColor),
                                                            ),
                                                          ))
                                                      : const SizedBox(),
                                                ]);
                                              }),
                                              onTap: () => Get.toNamed(
                                                  RouteHelper
                                                      .getNotificationRoute()),
                                            ),
                                          ]),
                                        )),
                                        actions: const [SizedBox(width: 10)],
                                      ),

                                      /// Search Button
                                      !showMobileModule
                                          ? SliverPersistentHeader(
                                              pinned: true,
                                              delegate: SliverDelegate(
                                                  callback: (val) {},
                                                  child: Center(
                                                      child: Container(
                                                    height: 50,
                                                    width:
                                                        Dimensions.webMaxWidth,
                                                    color: searchBgShow
                                                        ? Get.find<ThemeController>()
                                                                .darkTheme
                                                            ? Theme.of(context)
                                                                .colorScheme
                                                                .surface
                                                            : Theme.of(context)
                                                                .cardColor
                                                        : null,
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: Dimensions
                                                            .paddingSizeSmall),
                                                    child: InkWell(
                                                      onTap: () => Get.toNamed(
                                                          RouteHelper
                                                              .getSearchRoute()),
                                                      child: Container(
                                                        padding: const EdgeInsets
                                                            .symmetric(
                                                            horizontal: Dimensions
                                                                .paddingSizeSmall),
                                                        margin: const EdgeInsets
                                                            .symmetric(
                                                            vertical: 3),
                                                        decoration:
                                                            BoxDecoration(
                                                          color:
                                                              Theme.of(context)
                                                                  .cardColor,
                                                          border: Border.all(
                                                              color: Theme.of(
                                                                      context)
                                                                  .primaryColor
                                                                  .withOpacity(
                                                                      0.2),
                                                              width: 1),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(25),
                                                          boxShadow: const [
                                                            BoxShadow(
                                                                color: Colors
                                                                    .black12,
                                                                blurRadius: 5,
                                                                spreadRadius: 1)
                                                          ],
                                                        ),
                                                        child: Row(children: [
                                                          Icon(
                                                            CupertinoIcons
                                                                .search,
                                                            size: 25,
                                                            color: Theme.of(
                                                                    context)
                                                                .primaryColor,
                                                          ),
                                                          const SizedBox(
                                                              width: Dimensions
                                                                  .paddingSizeExtraSmall),
                                                          Expanded(
                                                              child: Text(
                                                            Get.find<SplashController>()
                                                                    .configModel!
                                                                    .moduleConfig!
                                                                    .module!
                                                                    .showRestaurantText!
                                                                ? 'search_food_or_restaurant'
                                                                    .tr
                                                                : 'search_item_or_store'
                                                                    .tr,
                                                            style: robotoRegular
                                                                .copyWith(
                                                              fontSize: Dimensions
                                                                  .fontSizeSmall,
                                                              color: Theme.of(
                                                                      context)
                                                                  .hintColor,
                                                            ),
                                                          )),
                                                        ]),
                                                      ),
                                                    ),
                                                  ))),
                                            )
                                          : const SliverToBoxAdapter(),

                                      SliverToBoxAdapter(
                                        child: Center(
                                            child: SizedBox(
                                          width: Dimensions.webMaxWidth,
                                          child: !showMobileModule
                                              ? Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                      isGrocery
                                                          ? GroceryHomeScreen(
                                                              lat: latitude,
                                                              long: longitude,
                                                              id: idz,
                                                              moduleid:
                                                                  splashController
                                                                      .moduleList![
                                                                          0]
                                                                      .id
                                                                      .toString(),
                                                            )
                                                          : isPharmacy
                                                              ? PharmacyHomeScreen(
                                                                  lat: latitude,
                                                                  long:
                                                                      longitude,
                                                                  id: idz,
                                                                  moduleid: splashController
                                                                      .moduleList![
                                                                          1]
                                                                      .id
                                                                      .toString(),
                                                                )
                                                              : isFood
                                                                  ? FoodHomeScreen(
                                                                      lat:
                                                                          latitude,
                                                                      long:
                                                                          longitude,
                                                                      id: idz,
                                                                      moduleid: splashController
                                                                          .moduleList![
                                                                              2]
                                                                          .id
                                                                          .toString(),
                                                                    )
                                                                  // : isShop
                                                                  //     ? ShopHomeScreen(
                                                                  //         // id: idz,
                                                                  //         // moduleid: splashController
                                                                  //         //     .moduleList![
                                                                  //         //         2]
                                                                  //         //     .id
                                                                  //         //     .toString(),
                                                                  //         )
                                                                  : SizedBox(),
                                                    ])
                                              : Column(
                                                  children: [
                                                    ModuleView(
                                                        splashController:
                                                            splashController),
                                                    homescoiety == null
                                                        ? const SizedBox()
                                                        : Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                    .all(8.0),
                                                            child: Column(
                                                              children: [
                                                                Row(
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .spaceBetween,
                                                                  children: [
                                                                    const Text(
                                                                      "Markets",
                                                                      style: TextStyle(
                                                                          fontSize:
                                                                              16,
                                                                          fontWeight:
                                                                              FontWeight.bold),
                                                                    ),
                                                                    InkWell(
                                                                      onTap:
                                                                          () {
                                                                        Navigator.push(
                                                                            context,
                                                                            MaterialPageRoute(
                                                                                builder: (context) => AllMarketsui(
                                                                                      homes: homescoiety,
                                                                                      // id: widget.id,
                                                                                      // moduleid: widget.moduleid,
                                                                                    )));
                                                                      },
                                                                      child:
                                                                          const Text(
                                                                        "See All",
                                                                        style: TextStyle(
                                                                            fontSize: 13,
                                                                            fontWeight: FontWeight.w500,
                                                                            decoration: TextDecoration.underline, // Yeh underline add karega
                                                                            decorationColor: Color.fromARGB(255, 48, 181, 136), // Underline ka color red

                                                                            color: Color.fromARGB(255, 48, 181, 136)),
                                                                      ),
                                                                    )
                                                                  ],
                                                                ),
                                                                LayoutBuilder(
                                                                    builder:
                                                                        (context,
                                                                            constraints) {
                                                                  bool
                                                                      isOverflowing =
                                                                      constraints
                                                                              .maxHeight <
                                                                          220;
                                                                  double
                                                                      containerHeight =
                                                                      isOverflowing
                                                                          ? 240.0
                                                                          : 200.0;

                                                                  return Container(
                                                                    key:
                                                                        _key, // Assign GlobalKey to the container

                                                                    height:
                                                                        containerHeight,
                                                                    child: ListView.builder(
                                                                        scrollDirection: Axis.horizontal,
                                                                        // shrinkWrap: true,
                                                                        itemCount: (homescoiety?.length ?? 0) > 4 ? 4 : homescoiety?.length,
                                                                        // itemCount: 4,
                                                                        itemBuilder: (context, index) {
                                                                          return InkWell(
                                                                            onTap:
                                                                                () {
                                                                              Navigator.push(
                                                                                  context,
                                                                                  MaterialPageRoute(
                                                                                      builder: (context) => AllMaketstoresui(
                                                                                            id: homescoiety?[index].id.toString(),
                                                                                          )));
                                                                            },
                                                                            child:
                                                                                Padding(
                                                                              padding: const EdgeInsets.fromLTRB(0, 8, 16, 8),
                                                                              child: Container(
                                                                                // height: 10,
                                                                                width: 200,
                                                                                decoration: BoxDecoration(border: Border.all(width: 0.5, color: Colors.grey.shade300)),
                                                                                child: Column(
                                                                                  children: [
                                                                                    index == 0
                                                                                        ? ClipRRect(
                                                                                            child: Image.network(
                                                                                              'https://prateekgroup.com/Views/lp_grandcity/images/about_img1.jpg',
                                                                                              height: 100,
                                                                                              width: 210,
                                                                                              fit: BoxFit.cover,
                                                                                            ),
                                                                                          )
                                                                                        : index == 1
                                                                                            ? ClipRRect(
                                                                                                child: Image.asset(
                                                                                                  '${Images.mar1}',
                                                                                                  height: 100,
                                                                                                  width: 210,
                                                                                                  fit: BoxFit.cover,
                                                                                                ),
                                                                                              )
                                                                                            : ClipRRect(
                                                                                                child: Image.asset(
                                                                                                  '${Images.mar2}',
                                                                                                  height: 100,
                                                                                                  width: 210,
                                                                                                  fit: BoxFit.cover,
                                                                                                ),
                                                                                              ),
                                                                                    const Spacer(),
                                                                                    Align(
                                                                                        alignment: Alignment.topLeft,
                                                                                        child: Padding(
                                                                                          padding: EdgeInsets.fromLTRB(8, 0, 8, 0),
                                                                                          child: Text(
                                                                                            homescoiety?[index].name ?? "",
                                                                                            maxLines: 2,
                                                                                            overflow: TextOverflow.ellipsis,
                                                                                            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
                                                                                          ),
                                                                                        )),
                                                                                    const Spacer(),
                                                                                    Padding(
                                                                                      padding: EdgeInsets.fromLTRB(8, 0, 8, 0),
                                                                                      child: Align(
                                                                                          alignment: Alignment.topLeft,
                                                                                          child: Text(
                                                                                            homescoiety?[index].address ?? "",
                                                                                            maxLines: 2,
                                                                                            overflow: TextOverflow.ellipsis,
                                                                                            style: const TextStyle(fontWeight: FontWeight.normal, fontSize: 12),
                                                                                          )),
                                                                                    ),
                                                                                    const Spacer(),
                                                                                    Padding(
                                                                                      padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
                                                                                      child: Align(
                                                                                          alignment: Alignment.topLeft,
                                                                                          child: Text(
                                                                                            "Distance : ${homescoiety?[index].distance?.toStringAsFixed(2) ?? ""} km",
                                                                                            maxLines: 2,
                                                                                            overflow: TextOverflow.ellipsis,
                                                                                            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
                                                                                          )),
                                                                                    ),
                                                                                  ],
                                                                                ),
                                                                              ),
                                                                            ),
                                                                          );
                                                                        }),
                                                                  );
                                                                }),
                                                                const SizedBox(
                                                                    width: 500,
                                                                    height: 70)
                                                              ],
                                                            ),
                                                          )
                                                  ],
                                                ),
                                        )),
                                      ),

                                      !showMobileModule
                                          ? SliverPersistentHeader(
                                              key: _headerKey,
                                              pinned: true,
                                              delegate: SliverDelegate(
                                                height: 85,
                                                callback: (val) {
                                                  searchBgShow = val;
                                                },
                                                child:
                                                    const AllStoreFilterWidget(),
                                              ),
                                            )
                                          : const SliverToBoxAdapter(),

                                      SliverToBoxAdapter(
                                          child: !showMobileModule
                                              ? Center(
                                                  child: GetBuilder<
                                                          StoreController>(
                                                      builder:
                                                          (storeController) {
                                                    return Padding(
                                                      padding: EdgeInsets.only(
                                                          bottom: ResponsiveHelper
                                                                  .isDesktop(
                                                                      context)
                                                              ? 0
                                                              : 60),
                                                      child: PaginatedListView(
                                                        scrollController:
                                                            _scrollController,
                                                        totalSize:
                                                            storeController
                                                                .storeModel
                                                                ?.totalSize,
                                                        offset: storeController
                                                            .storeModel?.offset,
                                                        onPaginate: (int?
                                                                offset) async =>
                                                            await storeController
                                                                .getStoreList(
                                                                    offset!,
                                                                    false),
                                                        itemView: ItemsView(
                                                          isStore: true,
                                                          items: null,
                                                          isFoodOrGrocery:
                                                              (isFood ||
                                                                  isGrocery),
                                                          stores:
                                                              storeController
                                                                  .storeModel
                                                                  ?.stores,
                                                          padding: EdgeInsets
                                                              .symmetric(
                                                            horizontal: ResponsiveHelper
                                                                    .isDesktop(
                                                                        context)
                                                                ? Dimensions
                                                                    .paddingSizeExtraSmall
                                                                : Dimensions
                                                                    .paddingSizeSmall,
                                                            vertical: ResponsiveHelper
                                                                    .isDesktop(
                                                                        context)
                                                                ? Dimensions
                                                                    .paddingSizeExtraSmall
                                                                : Dimensions
                                                                    .paddingSizeDefault,
                                                          ),
                                                        ),
                                                      ),
                                                    );
                                                  }),
                                                )
                                              : const SizedBox()),
                                    ],
                                  ),
                          ),
                        ),
            ),
          ),
          floatingActionButton: AuthHelper.isLoggedIn() &&
                  homeController.cashBackOfferList != null &&
                  homeController.cashBackOfferList!.isNotEmpty
              ? homeController.showFavButton
                  ? Padding(
                      padding: EdgeInsets.only(
                          bottom: 50.0,
                          right: ResponsiveHelper.isDesktop(context) ? 50 : 0),
                      child: InkWell(
                        onTap: () => Get.dialog(const CashBackDialogWidget()),
                        child: const CashBackLogoWidget(),
                      ),
                    )
                  : null
              : null,
        );
      });
    });
  }
}

class SliverDelegate extends SliverPersistentHeaderDelegate {
  Widget child;
  double height;
  Function(bool isPinned)? callback;
  bool isPinned = false;

  SliverDelegate({required this.child, this.height = 50, this.callback});

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    isPinned = shrinkOffset == maxExtent /*|| shrinkOffset < maxExtent*/;
    callback!(isPinned);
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
