import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:expandable_bottom_sheet/expandable_bottom_sheet.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/common/enums/data_source_enum.dart';
import 'package:zapitly_store_at_door/common/models/module_model.dart';
import 'package:zapitly_store_at_door/features/address/controllers/address_controller.dart';
import 'package:zapitly_store_at_door/features/address/domain/models/address_model.dart';
import 'package:zapitly_store_at_door/features/banner/controllers/banner_controller.dart';
import 'package:zapitly_store_at_door/features/brands/controllers/brands_controller.dart';
import 'package:zapitly_store_at_door/features/cart/controllers/cart_controller.dart';
import 'package:zapitly_store_at_door/features/cart/screens/cart_screen.dart';
import 'package:zapitly_store_at_door/features/category/controllers/category_controller.dart';
import 'package:zapitly_store_at_door/features/category/domain/models/category_model.dart';
import 'package:zapitly_store_at_door/features/category/domain/reposotories/category_repository.dart';
import 'package:zapitly_store_at_door/features/coupon/controllers/coupon_controller.dart';
import 'package:zapitly_store_at_door/features/dashboard/widgets/store_registration_success_bottom_sheet.dart';
import 'package:zapitly_store_at_door/features/flash_sale/controllers/flash_sale_controller.dart';
import 'package:zapitly_store_at_door/features/home/controllers/advertisement_controller.dart';
import 'package:zapitly_store_at_door/features/home/controllers/home_controller.dart';
import 'package:zapitly_store_at_door/features/home/screens/checkuimodel.dart';
import 'package:zapitly_store_at_door/features/home/screens/home_society_markets.dart';
import 'package:zapitly_store_at_door/features/home/screens/list_of_scoiety_all.dart';
import 'package:zapitly_store_at_door/features/home/screens/location_model.dart';
import 'package:zapitly_store_at_door/features/home/screens/shared_pref_data_store.dart';
import 'package:zapitly_store_at_door/features/home/widgets/refer_bottom_sheet_widget.dart';
import 'package:zapitly_store_at_door/features/item/controllers/campaign_controller.dart';
import 'package:zapitly_store_at_door/features/item/controllers/item_controller.dart';
import 'package:zapitly_store_at_door/features/location/controllers/location_controller.dart';
import 'package:zapitly_store_at_door/features/notification/controllers/notification_controller.dart';
import 'package:zapitly_store_at_door/features/profile/controllers/profile_controller.dart';
import 'package:zapitly_store_at_door/features/splash/controllers/splash_controller.dart';
import 'package:zapitly_store_at_door/features/order/controllers/order_controller.dart';
import 'package:zapitly_store_at_door/features/order/domain/models/order_model.dart';
import 'package:zapitly_store_at_door/features/address/screens/address_screen.dart';
import 'package:zapitly_store_at_door/features/auth/controllers/auth_controller.dart';
import 'package:zapitly_store_at_door/features/dashboard/widgets/bottom_nav_item_widget.dart';
import 'package:zapitly_store_at_door/features/parcel/controllers/parcel_controller.dart';
import 'package:zapitly_store_at_door/features/store/controllers/store_controller.dart';
import 'package:zapitly_store_at_door/features/store/screens/store_screen.dart';
import 'package:zapitly_store_at_door/helper/auth_helper.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/helper/route_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/common/widgets/cart_widget.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_dialog.dart';
import 'package:zapitly_store_at_door/features/checkout/widgets/congratulation_dialogue.dart';
import 'package:zapitly_store_at_door/features/dashboard/widgets/address_bottom_sheet_widget.dart';
import 'package:zapitly_store_at_door/features/dashboard/widgets/parcel_bottom_sheet_widget.dart';
import 'package:zapitly_store_at_door/features/favourite/screens/favourite_screen.dart';
import 'package:zapitly_store_at_door/features/home/screens/home_screen.dart';
import 'package:zapitly_store_at_door/features/menu/screens/menu_screen.dart';
import 'package:zapitly_store_at_door/features/order/screens/order_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import 'package:zapitly_store_at_door/features/store/domain/models/store_model.dart';

import '../widgets/running_order_view_widget.dart';

class DashboardScreen extends StatefulWidget {
  final int pageIndex;
  final bool fromSplash;
  const DashboardScreen(
      {super.key, required this.pageIndex, this.fromSplash = false});

  @override
  DashboardScreenState createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen> {
  PageController? _pageController;
  int _pageIndex = 0;
  var raosab = false;
  var lengthss;
  late List<Widget> _screens;
  final GlobalKey<ScaffoldMessengerState> _scaffoldKey = GlobalKey();
  bool _canExit = GetPlatform.isWeb ? true : false;

  GlobalKey<ExpandableBottomSheetState> key = GlobalKey();

  late bool _isLogin;
  bool active = false;
  bool showBottomNav = true;
  Timer? _bottomNavTimer;
  bool rao = false;
  void ahir() async {
    final startTime = DateTime.now(); // ✅ Start Time

    await Get.find<CategoryController>().getCategoryList(true);
    final storeController = Get.find<StoreController>();
    await Get.find<StoreController>().getStoreItemList(
        storeController.featuredStoreList?[0].id, 1, 'all', false);
    var storeList = storeController.featuredStoreList;
    // log("the hadinwal sabh ji hai qqqqqq storecontrollerss ---------${storeController.featuredStoreList?[0].id} ");

    lengthss = storeList?.length;
    // log("Rahul sabh hhhhhhh ${Get.find<CategoryController>().categoryList?[0].name ?? 0} ${storeController.store} ${storeController.store?.name ?? ""}");
    if (Get.find<CategoryController>().categoryList != null &&
        storeController.store != null &&
        storeController.store?.name != null) {
      // log("bhai null nhi hhqttt");
      Get.find<StoreController>().setCategoryList();

      final endTime = DateTime.now(); // ✅ End Time
      final duration = endTime.difference(startTime).inMilliseconds;
      // log("⏱️ Time taken till here: ${duration / 1000} seconds"); // ✅ Print in seconds
    }
  }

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
      // await
      Get.find<ProfileController>().getUserInfo();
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
      // await
      Get.find<ItemController>().getCommonConditions(false);
      if (Get.find<ItemController>().commonConditions!.isNotEmpty) {
        Get.find<ItemController>().getConditionsWiseItem(
            Get.find<ItemController>().commonConditions![0].id!, false);
      }
    }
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

  late final CategoryController categoryController;
  var routeName;
  Future<String?> raosabh() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    // routeName =;
    // log("the route name is the index ${routeName}");
    return prefs.getString('routesnamesvariable');
  }

  int? myValue;
  bool showvalue = true;
  Checkuimodelsss? check;

  var idz;
  var namez;
  var latitude;
  var longitude;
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
    // log(" %%%%% iddddddddddd ${id} ${name} ${latitude} ${zoneid}");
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

  var origzones;
  var notres = false;
  var store;

  var c = 0;
  List<Locationmodel>? locationdart;

  void locationchecksss(var lat, var long) async {
    try {
      // log("the %%%%%%% ${lat} and ${long}");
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
          // log("%%%%%%% ahiri ${locationdart}");

          store = true;
          setState(() {});
        } else {
          c = 2;
          store = false;
          // log("%%%%%%% the data is not found ");
          setState(() {});
        }
        // log("%%%%%%% check society response $jsondecodes");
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

  List<Homesocietymarkets>? homescoiety;

  Future<void> homelocationmarket({var lat, var long}) async {
    try {
      // log("the %%%%%%% Numberdaar numberdaar ${lat} and ${long}");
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

  void fetchLatLng({var latitudesss, var longitudesss}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    Map<String, String?> locationData = await fetchFullLocation();

    log("IDz: wawaw ${locationData['id']}");
    log("Namez: wawaw ${namez} ${locationData['name']}");

    log("Latitudez: wawaw ${locationData['latitude']}");
    log("Zone IDz:  wawaw ${locationData['zoneid']}");
    log("Countryz: wawaw ${locationData['country']}");
    namez = locationData['name'];
    idz = locationData['id'];
    // Fetch the saved latitude and longitude
    latitude = prefs.getString('latitude');
    longitude = prefs.getString('longitude');
    origzones = prefs.getString("zoneid");
    log("tttttttttttttttttttttttttt wawaw ${latitude}");
    log("tttttttttttttttttttttttttt wawaw ${longitude}");

    // if (latitude != null && longitude != null) {
    //   locationchecksss(latitude, longitude);

    //   await homelocationmarket(lat: latitude, long: longitude);
    // }
    log("the lll ${latitude} ${longitude}");
    if (prefs.getString('latitude') == null ||
        prefs.getString('longitude') == null ||
        prefs.getString('name') == null ||
        prefs.getString('id') == null) {
      getUserCurrentLocation(
          latitudess: latitudesss, longitudess: longitudesss);
    }
    setState(() {});
  }

  Future<void> getUserCurrentLocation({var latitudess, var longitudess}) async {
    showDialogBox(context, lats: latitudess, los: longitudess);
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
              ],
            ),
          ),
        );
      },
    );
  }

  var answers;
  Future<int?> storelistdata() async {
    SharedPreferences sharedPreferences = Get.find<SharedPreferences>();
    AddressModel? addressModel;
    addressModel = AddressModel.fromJson(
        jsonDecode(sharedPreferences.getString(AppConstants.userAddress)!));
    log('Address Catch exception kalu ram wawaw: ${addressModel.latitude} ${addressModel.longitude}');
    // if (ResponsiveHelper.isMobile(context)) {
    log('Address Catch exception kalu ram gihsaram : ${addressModel.latitude} ${addressModel.longitude}');
    log("the latitude and longitude Address Catch exception kalu ram : --------- ${addressModel.latitude}   ${addressModel.longitude}");

    SharedPreferences prefs = await SharedPreferences.getInstance();
    final String baseUrl =
        'https://demo.aidigitalmart.com/grocery/api/v1/customer/cart/list';

    String guestIdParam = '';
    if (!AuthHelper.isLoggedIn()) {
      String? guestId = AuthHelper.getGuestId();
      if (guestId != null && guestId.isNotEmpty) {
        guestIdParam = '?guest_id=$guestId';
      } else {
        log("❌ Guest ID is null or empty");
        return null;
      }
    }

    final Uri url = Uri.parse('$baseUrl$guestIdParam');

    try {
      final response = await http.get(
        url,
        headers: {
          "moduleId": '1',
          "zoneId": '[1]',
          "X-localization": "en",
          "latitude": '${addressModel.latitude}',
          "longitude": '${addressModel.longitude}',
          "Authorization": 'Bearer ${prefs.getString(AppConstants.token)}',
        },
      );

      final responseBody = jsonDecode(response.body);
      log("📦 API Response: $responseBody");

      if (response.statusCode == 200) {
        if (responseBody is List && responseBody.isNotEmpty) {
          var storeId = responseBody[0]['item']?['store_id'];
          log("✅ Extracted store_id: $storeId");

          if (mounted) setState(() {});
          return storeId; // 🔁 Return the store_id here
        } else {
          log("⚠️ Empty or unexpected response");
          return null;
        }
      } else {
        log("❌ API returned error status: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      showvalue = false;
      log("❌ Exception occurred: $e");
      if (mounted) setState(() {});
      return null;
    }
  }

  Future<void> fetchAndStoreAPIData({var latitude, var longitude}) async {
    final url = Uri.parse(
      'https://demo.aidigitalmart.com/grocery/api/v1/stores/get-stores/all?offset=0&limit=1',
    );
    fetchLatLng(latitudesss: latitude, longitudesss: longitude);

    try {
      final response = await http.get(url, headers: {
        "moduleId": '1',
        "zoneId": '[1]',
        "X-localization": "en",
        "latitude": '${latitude}',
        "longitude": '${longitude}'
      });
      log("check kr length kitne aayi hai rinnnnnnnss qq yyyyy qqqq---{}-${jsonDecode(response.body)}---- ${latitude} ${longitude} ${check?.stores?[0].name} ${check?.stores?[0].id}");

      if (response.statusCode == 200) {
        log("check kr length kitne aayi hai mmmmmmm rinnnnnnnss qq yyyyy qqqq----${jsonDecode(response.body)}---- ${latitude} ${longitude} ${check?.stores?[0].name} ${check?.stores?[0].id}");

        check = checkuimodelsssFromJson(response.body);
        showvalue = false;
        var iditemid = await storelistdata();

        log("check kr length kitne aayi hai rarara rinnnnnnnss @@@@@ ${check?.totalSize} @@@@ ${check?.stores?[0].id} 000000 ${iditemid} 00000000 qaqaqa qq yyyyy qqqq----${jsonDecode(response.body)}---- ${latitude} ${longitude} ${check?.stores?[0].name} ${check?.stores?[0].id}");
        if (check?.totalSize == 1) {
          if (check?.stores?[0].id != iditemid) {
            log("the answers check the store id and itemid qaqaqa ${check?.stores?[0].id} -------  ${iditemid}");
            Get.find<CartController>().clearCartList();
            setState(() {});
          }
        }
        if (check?.totalSize == 0) {
          // if (check?.stores?[0].id != iditemid) {
          log("the answers check the store id and itemid qaqaqa ${check?.stores?[0].id} -------  ${iditemid}");
          Get.find<CartController>().clearCartList();
          setState(() {});
          // }
        }
        setState(() {});
      } else {
        // Future.delayed(Duration(seconds: 0), () {
        showvalue = false;
        // fetchLatLng();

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
      log('Address Catch exception kalu ram wawaw: ${addressModel.latitude} ${addressModel.longitude}');
      // if (ResponsiveHelper.isMobile(context)) {
      log('Address Catch exception kalu ram gihsaram : ${addressModel.latitude} ${addressModel.longitude}');
      log("the latitude and longitude Address Catch exception kalu ram : --------- ${addressModel.latitude}   ${addressModel.longitude}");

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

    // raosabh();
    getUserAddressFromSharedPref();
    Get.find<StoreController>().getFeaturedStoreList();
    _isLogin = AuthHelper.isLoggedIn();
    loadData(false).then((value) {
      Get.find<SplashController>().getReferBottomSheetStatus();

      if ((Get.find<ProfileController>().userInfoModel?.isValidForDiscount ??
              false) &&
          Get.find<SplashController>().showReferBottomSheet) {
        _showReferBottomSheet();
      }
    });

    _showRegistrationSuccessBottomSheet();

    if (_isLogin) {
      if (Get.find<SplashController>().configModel!.loyaltyPointStatus == 1 &&
          Get.find<AuthController>().getEarningPint().isNotEmpty &&
          !ResponsiveHelper.isDesktop(Get.context)) {
        if (Get.find<AuthController>().getEarningPint() != '0') {
          Future.delayed(
              const Duration(seconds: 1),
              () => showAnimatedDialog(
                  Get.context!, const CongratulationDialogue()));
        }
      }
      Get.find<OrderController>().getRunningOrders(1, fromDashboard: true);
    }

    // Function call
    _pageIndex = widget.pageIndex;

    // log("the route name the page index  is  ahirs sahirs    ${routeName}");

    _pageController = PageController(initialPage: widget.pageIndex);
    final storeController = Get.find<StoreController>();
    final splashController = Get.find<SplashController>();
    var storeList = storeController.featuredStoreList;
    // log(" the hadinwal sabh ji hai ----${storeController.featuredStoreList?[0].id}-----${storeList?.length} ");

    lengthss = storeList?.length;

    var storenumber;
    if (raosab == false) {
      if (storeList?.length == 1) {
        bool isFeatured = true;
        raosab = true;
        if (isFeatured && splashController.moduleList != null) {
          for (ModuleModel module in splashController.moduleList!) {
            // if (module.id == 1) {
            splashController.setModule(module);
            break;
            // }
          }
        }

        storenumber = storeController.featuredStoreList?.isNotEmpty == true
            ? storeController.featuredStoreList![0]
            : null;
        ahir();
        // log("bhai null nhi hhq ${Get.find<CategoryController>().categoryList?[0].name}");
      }
    }
    _screens = [
      (int.tryParse(check?.totalSize.toString() ?? '0') ?? 0) == 1
          ? StoreScreen(
              comefrom: true,
              // idds: check?.stores?[0].id.toString(),
              store: check?.stores?[0],
              fromModule: true)
          : const HomeScreen(),
      const FavouriteScreen(),
      const SizedBox(),
      const OrderScreen(),
      const MenuScreen()
    ];
    showBottomNav = true;

    // Start timer to hide bottom nav after 5 seconds
    _bottomNavTimer = Timer(const Duration(seconds: 3), () {
      datatype = true;
      setState(() {});

      // 3 sec ke baad yeh timer start hoga, jo 15 sec baad chalega
      Timer(const Duration(seconds: 3), () {
        if (mounted) {
          rao = true;
          datatype = false;
          setState(() {});
        }
      });
    });
  }

  bool datatype = false;
  @override
  void dispose() {
    _bottomNavTimer?.cancel();
    super.dispose();
  }

  var lengthofstore;

  _showRegistrationSuccessBottomSheet() {
    bool canShowBottomSheet =
        Get.find<HomeController>().getRegistrationSuccessfulSharedPref();
    if (canShowBottomSheet) {
      Future.delayed(const Duration(seconds: 1), () {
        ResponsiveHelper.isDesktop(Get.context)
            ? Get.dialog(
                    const Dialog(child: StoreRegistrationSuccessBottomSheet()))
                .then((value) {
                Get.find<HomeController>()
                    .saveRegistrationSuccessfulSharedPref(false);
                Get.find<HomeController>()
                    .saveIsStoreRegistrationSharedPref(false);
                setState(() {});
              })
            : showModalBottomSheet(
                context: Get.context!,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (con) => const StoreRegistrationSuccessBottomSheet(),
              ).then((value) {
                Get.find<HomeController>()
                    .saveRegistrationSuccessfulSharedPref(false);
                Get.find<HomeController>()
                    .saveIsStoreRegistrationSharedPref(false);
                setState(() {});
              });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    bool keyboardVisible = MediaQuery.of(context).viewInsets.bottom != 0;
    return GetBuilder<SplashController>(builder: (splashController) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) async {
          if (_pageIndex != 0) {
            _setPage(0);
          } else {
            if (!ResponsiveHelper.isDesktop(context) &&
                Get.find<SplashController>().module != null &&
                Get.find<SplashController>().configModel!.module == null) {
              Get.find<SplashController>().setModule(null);
              Get.find<StoreController>().resetStoreData();
            } else {
              if (_canExit) {
                if (GetPlatform.isAndroid) {
                  SystemNavigator.pop();
                } else if (GetPlatform.isIOS) {
                  exit(0);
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
            }
          }
        },
        child: GetBuilder<OrderController>(builder: (orderController) {
          List<OrderModel> runningOrder =
              orderController.runningOrderModel != null
                  ? orderController.runningOrderModel!.orders!
                  : [];

          List<OrderModel> reversOrder = List.from(runningOrder.reversed);

          return Scaffold(
              key: _scaffoldKey,
              body: check?.limit == null
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Colors.green,
                      ),
                    )
                  : ExpandableBottomSheet(
                      background: Stack(children: [
                        PageView.builder(
                          controller: _pageController,
                          itemCount: _screens.length,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (context, index) {
                            return _screens[index];
                          },
                        ),
                        // Show bottom navigation only for first 5 seconds
                        if (showBottomNav &&
                            !ResponsiveHelper.isDesktop(context) &&
                            !keyboardVisible)
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: GetBuilder<SplashController>(
                              builder: (splashController) {
                                bool isParcel =
                                    splashController.module != null &&
                                        splashController.configModel!
                                            .moduleConfig!.module!.isParcel!;
                                final storeController =
                                    Get.find<StoreController>();
                                var storeList =
                                    storeController.featuredStoreList;
                                // log(" the hadinwal sabh ji hai qqq storecontrollersss phla ---------${storeList?.length} id --${storeController.featuredStoreList?[0].id}");
                                lengthofstore = storeList?.length;
                                var storenumber;
                                if (raosab == false) {
                                  if (storeList?.length == 1) {
                                    bool isFeatured = true;
                                    raosab = true;
                                    // getUserAddressFromSharedPref();

                                    if (isFeatured &&
                                        splashController.moduleList != null) {
                                      for (ModuleModel module
                                          in splashController.moduleList!) {
                                        // if (module.id == 1) {
                                        splashController.setModule(module);
                                        break;
                                        // }
                                      }
                                    }
                                    storenumber = storeController
                                                .featuredStoreList
                                                ?.isNotEmpty ==
                                            true
                                        ? storeController.featuredStoreList![0]
                                        : null;
                                    Get.find<CategoryController>()
                                        .getCategoryList(true);
                                    ahir();
                                  }
                                }
                                // log(" the hadinwal sabh ji hai rinnnnnnnss qq yyyyy yyyyy ---------${storeController.featuredStoreList![0].id} ");

                                _screens = [
                                  (int.tryParse(check?.totalSize.toString() ??
                                                  '0') ??
                                              0) ==
                                          1
                                      ? StoreScreen(
                                          comefrom: true,
                                          store: check?.stores?[0],
                                          fromModule: true)
                                      : const HomeScreen(),
                                  isParcel
                                      ? const AddressScreen(fromDashboard: true)
                                      : const FavouriteScreen(),
                                  const CartScreen(
                                    fromNav: false,
                                  ),
                                  const OrderScreen(),
                                  const MenuScreen(),
                                ];
                                return _pageIndex == 2
                                    ? SizedBox()
                                    : Container(
                                        width: size.width,
                                        height: GetPlatform.isIOS ? 80 : 65,
                                        decoration: BoxDecoration(
                                          color: Theme.of(context).cardColor,
                                          borderRadius:
                                              const BorderRadius.vertical(
                                                  top: Radius.circular(
                                                      Dimensions.radiusLarge)),
                                          boxShadow: const [
                                            BoxShadow(
                                                color: Colors.black12,
                                                blurRadius: 5,
                                                spreadRadius: 1)
                                          ],
                                        ),
                                        child: Stack(
                                          children: [
                                            Center(
                                              heightFactor: 0.6,
                                              child: Container(
                                                width: 60,
                                                height: 60,
                                                decoration: BoxDecoration(
                                                  border: Border.all(
                                                      color: Theme.of(context)
                                                          .cardColor,
                                                      width: 5),
                                                  borderRadius:
                                                      BorderRadius.circular(30),
                                                  boxShadow: const [
                                                    BoxShadow(
                                                        color: Colors.black12,
                                                        blurRadius: 5,
                                                        spreadRadius: 1)
                                                  ],
                                                ),
                                                child: FloatingActionButton(
                                                  backgroundColor:
                                                      Theme.of(context)
                                                          .primaryColor,
                                                  onPressed: () {
                                                    if (isParcel) {
                                                      showModalBottomSheet(
                                                        context: context,
                                                        isScrollControlled:
                                                            true,
                                                        backgroundColor:
                                                            Colors.transparent,
                                                        builder: (con) =>
                                                            ParcelBottomSheetWidget(
                                                                parcelCategoryList:
                                                                    Get.find<
                                                                            ParcelController>()
                                                                        .parcelCategoryList),
                                                      );
                                                    } else {
                                                      Get.toNamed(RouteHelper
                                                          .getCartRoute());
                                                    }
                                                  },
                                                  elevation: 0,
                                                  child: isParcel
                                                      ? Icon(CupertinoIcons.add,
                                                          size: 34,
                                                          color:
                                                              Theme.of(context)
                                                                  .cardColor)
                                                      : CartWidget(
                                                          color:
                                                              Theme.of(context)
                                                                  .cardColor,
                                                          size: 22),
                                                ),
                                              ),
                                            ),
                                            Center(
                                              child: SizedBox(
                                                width: size.width,
                                                height: 80,
                                                child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceEvenly,
                                                    children: [
                                                      BottomNavItemWidget(
                                                        title: 'home'.tr,
                                                        selectedIcon:
                                                            Images.homeSelect,
                                                        unSelectedIcon:
                                                            Images.homeUnselect,
                                                        isSelected:
                                                            _pageIndex == 0,
                                                        onTap: () =>
                                                            _setPage(0),
                                                      ),
                                                      BottomNavItemWidget(
                                                        title: isParcel
                                                            ? 'address'.tr
                                                            : 'favourite'.tr,
                                                        selectedIcon: isParcel
                                                            ? Images
                                                                .addressSelect
                                                            : Images
                                                                .favouriteSelect,
                                                        unSelectedIcon: isParcel
                                                            ? Images
                                                                .addressUnselect
                                                            : Images
                                                                .favouriteUnselect,
                                                        isSelected:
                                                            _pageIndex == 1,
                                                        onTap: () =>
                                                            _setPage(1),
                                                      ),
                                                      Container(
                                                          width:
                                                              size.width * 0.2),
                                                      BottomNavItemWidget(
                                                        title: 'orders'.tr,
                                                        selectedIcon:
                                                            Images.orderSelect,
                                                        unSelectedIcon: Images
                                                            .orderUnselect,
                                                        isSelected:
                                                            _pageIndex == 3,
                                                        onTap: () =>
                                                            _setPage(3),
                                                      ),
                                                      BottomNavItemWidget(
                                                        title: 'menu'.tr,
                                                        selectedIcon:
                                                            Images.menu,
                                                        unSelectedIcon:
                                                            Images.menu,
                                                        isSelected:
                                                            _pageIndex == 4,
                                                        onTap: () =>
                                                            _setPage(4),
                                                      ),
                                                    ]),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                              },
                            ),
                          ),
                      ]),
                      persistentContentHeight: (widget.fromSplash &&
                              Get.find<LocationController>()
                                  .showLocationSuggestion &&
                              active)
                          ? 0
                          : GetPlatform.isIOS
                              ? 110
                              : 100,
                      onIsContractedCallback: () {
                        if (!orderController.showOneOrder) {
                          orderController.showOrders();
                        }
                      },
                      onIsExtendedCallback: () {
                        if (orderController.showOneOrder) {
                          orderController.showOrders();
                        }
                      },
                      enableToggle: true,
                      expandableContent: (widget.fromSplash &&
                              Get.find<LocationController>()
                                  .showLocationSuggestion &&
                              active &&
                              !ResponsiveHelper.isDesktop(context))
                          ? const SizedBox()
                          : (ResponsiveHelper.isDesktop(context) ||
                                  !_isLogin ||
                                  orderController.runningOrderModel == null ||
                                  orderController
                                      .runningOrderModel!.orders!.isEmpty ||
                                  !orderController.showBottomSheet)
                              ? const SizedBox()
                              : rao // Only show after 5 seconds when bottom nav is hidden
                                  ? Dismissible(
                                      key: UniqueKey(),
                                      onDismissed: (direction) {
                                        if (orderController.showBottomSheet) {
                                          orderController.showRunningOrders();
                                        }
                                      },
                                      child: Container(
                                        height: 500,
                                        child: RunningOrderViewWidget(
                                          reversOrder: reversOrder,
                                          onOrderTap: () {
                                            _setPage(3);
                                            if (orderController
                                                .showBottomSheet) {
                                              orderController
                                                  .showRunningOrders();
                                            }
                                          },
                                        ),
                                      ),
                                    )
                                  : datatype
                                      ? Container(
                                          height: 100,
                                          width: double.infinity,
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black
                                                    .withOpacity(0.2),
                                                blurRadius: 10,
                                                spreadRadius: 2,
                                                offset: const Offset(0,
                                                    -4), // Shadow above (top side)
                                              ),
                                            ],
                                            borderRadius:
                                                const BorderRadius.only(
                                              topLeft: Radius.circular(20),
                                              topRight: Radius.circular(20),
                                            ),
                                          ),
                                          child: const Center(
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              children: [
                                                SizedBox(height: 10),
                                                Text("Please Wait..."),
                                                SizedBox(height: 10),
                                                CircularProgressIndicator(),
                                              ],
                                            ),
                                          ),
                                        )
                                      : const SizedBox(),
                    ));
        }),
      );
    });
  }

  void _setPage(int pageIndex) {
    setState(() {
      _pageController!.jumpToPage(pageIndex);
      _pageIndex = pageIndex;
    });
  }

  Widget trackView(BuildContext context, {required bool status}) {
    return Container(
        height: 3,
        decoration: BoxDecoration(
            color: status
                ? Theme.of(context).primaryColor
                : Theme.of(context).disabledColor.withOpacity(0.5),
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault)));
  }
}
