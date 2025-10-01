import 'dart:convert';
import 'dart:developer';

import 'package:expandable_bottom_sheet/expandable_bottom_sheet.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:geolocator/geolocator.dart';
import 'package:lottie/lottie.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upgrader/upgrader.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zapitly_store_at_door/common/widgets/add_favourite_view.dart';
import 'package:zapitly_store_at_door/common/widgets/cart_count_view.dart';
import 'package:zapitly_store_at_door/common/widgets/cart_widget.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_dialog.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_favourite_widget.dart';
import 'package:zapitly_store_at_door/common/widgets/discount_tag.dart';
import 'package:zapitly_store_at_door/common/widgets/hover/on_hover.dart';
import 'package:zapitly_store_at_door/common/widgets/hover/text_hover.dart';
import 'package:zapitly_store_at_door/common/widgets/not_available_widget.dart';
import 'package:zapitly_store_at_door/common/widgets/organic_tag.dart';
import 'package:zapitly_store_at_door/common/widgets/rating_bar.dart';
import 'package:zapitly_store_at_door/features/address/domain/models/address_model.dart';
import 'package:zapitly_store_at_door/features/address/screens/address_screen.dart';
import 'package:zapitly_store_at_door/features/auth/controllers/auth_controller.dart';
import 'package:zapitly_store_at_door/features/auth/widgets/select_location_view_widget.dart';
import 'package:zapitly_store_at_door/features/cart/controllers/cart_controller.dart';
import 'package:zapitly_store_at_door/features/category/controllers/category_controller.dart';
import 'package:zapitly_store_at_door/features/checkout/widgets/congratulation_dialogue.dart';
import 'package:zapitly_store_at_door/features/dashboard/screens/dashboard_screen.dart';
import 'package:zapitly_store_at_door/features/dashboard/widgets/address_bottom_sheet_widget.dart';
import 'package:zapitly_store_at_door/features/dashboard/widgets/bottom_nav_item_widget.dart';
import 'package:zapitly_store_at_door/features/dashboard/widgets/parcel_bottom_sheet_widget.dart';
import 'package:zapitly_store_at_door/features/dashboard/widgets/store_registration_success_bottom_sheet.dart';
import 'package:zapitly_store_at_door/features/favourite/screens/favourite_screen.dart';
import 'package:zapitly_store_at_door/features/home/controllers/home_controller.dart';
import 'package:zapitly_store_at_door/features/home/screens/barcode_scanner.dart';
import 'package:zapitly_store_at_door/features/home/screens/home_screen.dart';
import 'package:zapitly_store_at_door/features/home/screens/home_society_markets.dart';
import 'package:zapitly_store_at_door/features/home/screens/list_of_scoiety_all.dart';
import 'package:zapitly_store_at_door/features/home/screens/location_model.dart';
import 'package:zapitly_store_at_door/features/home/screens/shared_pref_data_store.dart';
import 'package:zapitly_store_at_door/features/home/screens/user_subscription.dart';
import 'package:zapitly_store_at_door/features/item/controllers/item_controller.dart';
import 'package:zapitly_store_at_door/features/language/controllers/language_controller.dart';
import 'package:zapitly_store_at_door/features/location/controllers/location_controller.dart';
import 'package:zapitly_store_at_door/features/menu/screens/menu_screen.dart';
import 'package:zapitly_store_at_door/features/order/controllers/order_controller.dart';
import 'package:zapitly_store_at_door/features/order/screens/order_screen.dart';
import 'package:zapitly_store_at_door/features/parcel/controllers/parcel_controller.dart';
import 'package:zapitly_store_at_door/features/store/controllers/store_controller.dart';
import 'package:zapitly_store_at_door/features/splash/controllers/splash_controller.dart';
import 'package:zapitly_store_at_door/features/favourite/controllers/favourite_controller.dart';
import 'package:zapitly_store_at_door/features/category/domain/models/category_model.dart';
import 'package:zapitly_store_at_door/features/item/domain/models/item_model.dart';
import 'package:zapitly_store_at_door/features/store/domain/models/store_model.dart';
import 'package:zapitly_store_at_door/features/store/screens/sco_helper_file.dart';
import 'package:zapitly_store_at_door/features/store/screens/store_model.dart';
import 'package:zapitly_store_at_door/helper/auth_helper.dart';
import 'package:zapitly_store_at_door/helper/date_converter.dart';
import 'package:zapitly_store_at_door/helper/price_converter.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/helper/route_helper.dart';
import 'package:zapitly_store_at_door/main.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/util/styles.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_button.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_image.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_snackbar.dart';
import 'package:zapitly_store_at_door/common/widgets/footer_view.dart';
import 'package:zapitly_store_at_door/common/widgets/item_view.dart';
import 'package:zapitly_store_at_door/common/widgets/item_widget.dart';
import 'package:zapitly_store_at_door/common/widgets/menu_drawer.dart';
import 'package:zapitly_store_at_door/common/widgets/paginated_list_view.dart';
import 'package:zapitly_store_at_door/common/widgets/veg_filter_widget.dart';
import 'package:zapitly_store_at_door/common/widgets/web_item_view.dart';
import 'package:zapitly_store_at_door/common/widgets/web_item_widget.dart';
import 'package:zapitly_store_at_door/common/widgets/web_menu_bar.dart';
import 'package:zapitly_store_at_door/features/checkout/screens/checkout_screen.dart';
import 'package:zapitly_store_at_door/features/search/widgets/custom_check_box_widget.dart';
import 'package:zapitly_store_at_door/features/store/widgets/customizable_space_bar_widget.dart';
import 'package:zapitly_store_at_door/features/store/widgets/store_banner_widget.dart';
import 'package:zapitly_store_at_door/features/store/widgets/store_description_view_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zapitly_store_at_door/features/store/widgets/store_details_screen_shimmer_widget.dart';
import 'package:http/http.dart' as http;

import '../widgets/bottom_cart_widget.dart';

class StoreScreen extends StatefulWidget {
  var store;
  final bool fromModule;
  final bool? comefrom;
  final bool? comefromweb;

  final int? pageIndex;

  final String slug;
  final bool? fromSplash;

  final List<Items>? storedata;
  final String? storename;

  StoreScreen(
      {super.key,
      required this.store,
      this.pageIndex,
      this.comefromweb,
      this.storename,
      this.storedata,
      this.comefrom,
      this.fromSplash,
      required this.fromModule,
      this.slug = ''});

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  final ScrollController scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  int _currentIndex = 0;

  SharedPreferences? prefs;
  List<String> _suggestions = [];
  Searchingmodel? rr;
  void searchlist() async {
    try {
      // Initialize shared preferences
      SharedPreferences prefs = await SharedPreferences.getInstance();

      // Define headers
      var headers = {
        'Accept': 'application/json',
        'moduleId': "${widget.store.moduleId.toString()}",
        'zoneId':
            '[${widget.store.zoneId.toString()}]', // Note: zoneId should be a string since it is part of headers
      };
      log("Rao sabh Rao ${headers}");
      // Make the HTTP GET request
      var response = await http.get(
        Uri.parse(
            "${AppConstants.baseUrl}/api/v1/items/store-product?store_id=${widget.store.id.toString()}&category_id=0&offset=1&limit=10&type=all"),
        headers: headers,
      );

      // Check the response status
      if (response.statusCode == 200) {
        // Parse the JSON response
        var data = jsonDecode(response.body);
        log("Rao sabh Rao Response Data: $data");
        rr = searchingmodelFromJson(jsonDecode(jsonEncode(response.body)));
        for (int i = 0; i < (rr?.products?.length ?? 0); i++) {
          _suggestions.add(rr?.products?[i]?.name.toString() ?? "");
        }
        log("Rao sabh Rao ->>> ${_suggestions}");
        setState(() {
          // Update the state here
        });
      } else {
        log("Rao sabh Rao Error: ${response.statusCode}");
        setState(() {
          // Update the state here
        });
      }
    } catch (e) {
      log("Rao sabh Rao Exception: $e");
      setState(() {
        // Update the state here
      });
    }
  }

  var idz;
  var namez;
  var latitude;
  var longitude;
  var notres = false;
  var store;
  OverlayEntry? _overlayEntry;

  void _setPage(int pageIndex) {
    setState(() {
      _pageController!.jumpToPage(pageIndex);
      _pageIndex = pageIndex;
    });
  }

  final FocusNode _focusNode = FocusNode();

  void sys() {
    log("the rao ${widget.storedata}");
  }

  PageController? _pageController;
  int _pageIndex = 0;
  late List<Widget> _screens;
  final GlobalKey<ScaffoldMessengerState> _scaffoldKey = GlobalKey();
  bool _canExit = GetPlatform.isWeb ? true : false;

  GlobalKey<ExpandableBottomSheetState> key = GlobalKey();

  late bool _isLogin;
  bool active = false;
  List<String> _filteredSuggestions = [];
  void _showOverlay() {
    _overlayEntry = _createOverlayEntry();
    Overlay.of(context)?.insert(_overlayEntry!);
  }

  void _hideOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  OverlayEntry _createOverlayEntry() {
    RenderBox renderBox = context.findRenderObject() as RenderBox;
    var size = renderBox.size;
    var offset = renderBox.localToGlobal(Offset.zero);

    return OverlayEntry(
      builder: (context) => Positioned(
        left: offset.dx,
        top: offset.dy + size.height,
        width: size.width,
        child: Material(
          elevation: 4.0,
          child: ListView(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            children: _filteredSuggestions.map((suggestion) {
              return ListTile(
                title: Text(suggestion),
                onTap: () {
                  _searchController.text = suggestion;
                  _hideOverlay();
                },
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  void _filterSuggestions(String query) {
    if (query.isNotEmpty) {
      setState(() {
        _filteredSuggestions = _suggestions
            .where((suggestion) =>
                suggestion.toLowerCase().contains(query.toLowerCase()))
            .toList();
        _showOverlay();
      });
    } else {
      _hideOverlay();
      setState(() {
        _filteredSuggestions.clear();
      });
    }
  }

  /// Sets a boolean key to true, then after 2 seconds sets it to false
  Future<void> setBoolTrueThenFalse(String key) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    // Set to true
    await prefs.setBool(key, true);
    print('$key set to true');

    // Wait 2 seconds
    await Future.delayed(Duration(seconds: 2));

    // Set to false
    await prefs.setBool(key, false);
    print('$key set to false');
  }

  bool? isParcel;
  Future<void> storename(String locationName) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('location_name', locationName);
  }

  SharedPreferences? sharedPreferences;

  String? zoness;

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

  final GlobalKey globalkeyscroll = GlobalKey();
  final GlobalKey _key =
      GlobalKey(); // GlobalKey to track the height of the container

  Future<void> getUserCurrentLocation({var latitude, var longitude}) async {
    // showDialogBox(context, lats: latitude, los: longitude);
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

  Future<void> fetchAndStoreAPIData({var latitude, var longitude}) async {
    // if (check?.totalSize.toString() != '1') {
    log("kakak ${latitude}  ${longitude}");
    fetchLatLng(latitudesss: latitude, longitudesss: longitude);
    // }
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

  var origzones;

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

  void fetchLatLng({var latitudesss, var longitudesss}) async {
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
      getUserCurrentLocation(latitude: latitudesss, longitude: longitudesss);
    }
    setState(() {});
  }

  Future<void> checkForceUpdate(BuildContext context) async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    String currentVersion = packageInfo.version; // e.g. "1.0.0"
    String latestVersion = "2.0.0"; // Hardcoded latest version

    if (_isNewVersionAvailable(currentVersion, latestVersion)) {
      _showForceUpdateDialog(context);
    }
  }

  bool _isNewVersionAvailable(String current, String latest) {
    List<int> currentParts = current.split('.').map(int.parse).toList();
    List<int> latestParts = latest.split('.').map(int.parse).toList();

    for (int i = 0; i < latestParts.length; i++) {
      if (currentParts[i] < latestParts[i]) return true;
      if (currentParts[i] > latestParts[i]) return false;
    }
    return false;
  }

  void _showForceUpdateDialog(BuildContext context) {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (_) => WillPopScope(
        onWillPop: () async => false,
        child: AlertDialog(
          title: const Text('Update Required'),
          content: const Text(
              'A new version of the app is available. Please update to continue.'),
          actions: [
            TextButton(
              onPressed: () async {
                const url =
                    'https://play.google.com/store/apps/details?id=com.radieux.shigmo'; // 🔁 Replace with your app URL
                if (await canLaunchUrl(Uri.parse(url))) {
                  await launchUrl(Uri.parse(url),
                      mode: LaunchMode.externalApplication);
                }
              },
              child: const Text('Update Now'),
            ),
          ],
        ),
      ),
    );
  }

  // void injectProductsMetaTags(List<Item?> items,
  //     {required String prefix, String? storeName}) {
  //   for (var i = 0; i < items.length; i++) {
  //     final item = items[i];
  //     if (item == null) continue;

  //     final productUrl =
  //         '${AppConstants.webHostedUrl}/product/${item.id}-${(item.name ?? '').replaceAll(' ', '-')}';

  //     SEOHelper.addCustomMetaTag('title', item.name ?? 'Product');

  //     SEOHelper.addCustomMetaTag(
  //       'description',
  //       item.description ??
  //           'Buy ${item.name ?? 'product'} online from ${storeName ?? 'store'}',
  //     );

  //     SEOHelper.addCustomMetaTag(
  //       'keywords',
  //       '${item.name}, buy online, grocery, delivery',
  //     );

  //     SEOHelper.addCustomMetaTag('url', productUrl);

  //     if (item.imageFullUrl != null) {
  //       SEOHelper.addCustomMetaTag('image', item.imageFullUrl!);
  //     }
  //   }
  // }

  @override
  void initState() {
    log("rinnnnnnnnn");
    // log("the answers is the widget.comefrom ${widget.store.id}");
    super.initState();
    getUserAddressFromSharedPref();
    // checkForceUpdate(context);

    setBoolTrueThenFalse('checkkroloader');
    log("the store screen is the ${widget.storename}");
    storename(widget.storename ?? "");
    searchlist();
    sys();
    Get.find<SplashController>();
    isParcel = Get.find<SplashController>().module != null &&
        Get.find<SplashController>()
            .configModel!
            .moduleConfig!
            .module!
            .isParcel!;
    _searchController.addListener(() {
      _filterSuggestions(_searchController.text);
    });
    _focusNode.addListener(() {
      if (!_focusNode.hasFocus) {
        _hideOverlay();
      }
    });

    log("Store ${widget.store} module ${widget.fromModule} slugg ->>>>> ${widget.slug}");
    initDataCall();

    _isLogin = AuthHelper.isLoggedIn();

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
      // suggestAddressBottomSheet();
      Get.find<OrderController>().getRunningOrders(1, fromDashboard: true);
    }

    _pageIndex = widget.pageIndex ?? 0;

    _pageController = PageController();

    _screens = [
      const HomeScreen(),
      const FavouriteScreen(),
      const SizedBox(),
      const OrderScreen(),
      const MenuScreen()
    ];

    Future.delayed(const Duration(seconds: 1), () {
      setState(() {});
    });
  }

  Future<void> suggestAddressBottomSheet() async {
    active = await Get.find<LocationController>().checkLocationActive();
    if (widget.fromSplash ??
        true &&
            Get.find<LocationController>().showLocationSuggestion &&
            active) {
      // Future.delayed(const Duration(seconds: 1), () {
      //   showModalBottomSheet(
      //     context: Get.context!,
      //     isScrollControlled: true,
      //     backgroundColor: Colors.transparent,
      //     builder: (con) => const AddressBottomSheetWidget(),
      //   ).then((value) {
      //     Get.find<LocationController>().hideSuggestedLocation();
      //     setState(() {});
      //   });
      // });
    }
  }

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
  void dispose() {
    super.dispose();
    scrollController.dispose();
  }

  Future<void> initDataCall() async {
    // if (Get.find<StoreController>().isSearching) {
    //   Get.find<StoreController>().changeSearchStatus(isUpdate: false);
    // }
    // Get.find<StoreController>().hideAnimation();
    // log("rinnnnnnnss qq yyyyy ${widget.store!.id}");

    Get.find<StoreController>()
        .getStoreDetails(Store(id: widget.store!.id), widget.fromModule,
            slug: widget.slug)
        .then((value) {
      // log("rinnnnnnnss");
      Get.find<StoreController>().showButtonAnimation();
    });
    if (Get.find<CategoryController>().categoryList == null) {
      Get.find<StoreController>().setCategoryList();

      log("Sachin Sachin hhhhhhhh  ${Get.find<StoreController>().store?.name ?? ""}");
    }
    Get.find<StoreController>().getStoreBannerList(
        widget.store!.id ?? Get.find<StoreController>().store!.id);
    Get.find<StoreController>().getRestaurantRecommendedItemList(
        widget.store!.id ?? Get.find<StoreController>().store!.id, false);
    Get.find<StoreController>().getStoreItemList(
        widget.store!.id ?? Get.find<StoreController>().store!.id,
        1,
        'all',
        false);

    scrollController.addListener(() {
      if (scrollController.position.userScrollDirection ==
          ScrollDirection.reverse) {
        if (Get.find<StoreController>().showFavButton) {
          Get.find<StoreController>().changeFavVisibility();
          Get.find<StoreController>().hideAnimation();
        }
      } else {
        if (!Get.find<StoreController>().showFavButton) {
          Get.find<StoreController>().changeFavVisibility();
          Get.find<StoreController>().showButtonAnimation();
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;

    return WillPopScope(
      onWillPop: () async {
        if (ResponsiveHelper.isMobile(context) == true) {
          Get.find<SplashController>().removeModule();
        }
        return true; // true = allow back navigation
      },
      child: Scaffold(
          appBar: ResponsiveHelper.isDesktop(context)
              ? widget.comefromweb == true
                  ? null
                  : WebMenuBar(
                      lang: longitude,
                      num: "1",
                      store: widget.storename,
                      lat: latitude,
                      address: prefs?.getString('name') ?? ' ',
                    )
              : null,
          // endDrawer: const MenuDrawer(),
          endDrawerEnableOpenDragGesture: false,
          backgroundColor: Theme.of(context).colorScheme.surface,
          body: UpgradeAlert(
            showIgnore: false, // 🔒 no "Ignore" button
            showLater: false, // 🔒 no "Later" button
            shouldPopScope: () => false, // 🔒 disables back button
            barrierDismissible: false, // 🔒 cannot dismiss by tapping outside
            dialogStyle: UpgradeDialogStyle.material,
            child: SafeArea(
              child: Column(
                children: [
                  !ResponsiveHelper.isDesktop(context)
                      ? GetBuilder<LocationController>(
                          builder: (locationController) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              SizedBox(
                                height: 10,
                              ),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(4.0),
                                    child: Image.asset(
                                      'assets/image/store_location_icon.png',
                                      height: 29,
                                      width: 24,
                                    ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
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
                                            "  ${prefs?.getString('name') ?? 'Your Location'}",
                                            style: robotoMedium.copyWith(
                                              color: Theme.of(context)
                                                  .textTheme
                                                  .bodyLarge
                                                  ?.color,
                                              fontSize:
                                                  Dimensions.fontSizeDefault,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                "  ${prefs?.getString('name') ?? 'Your Location'}",
                                                style: robotoRegular.copyWith(
                                                  color: Theme.of(context)
                                                      .disabledColor,
                                                  fontSize:
                                                      Dimensions.fontSizeSmall,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            // Icon(
                                            //   Icons.expand_more,
                                            //   color:
                                            //       Theme.of(context).disabledColor,
                                            //   size: 18,
                                            // ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  AuthHelper.isLoggedIn()
                                      ? InkWell(
                                          onTap: () {
                                            // Ensure you have an instance of the AddressController

                                            Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                    builder: (context) =>
                                                        UserSubscriptions(
                                                          initialTabIndex: 0,
                                                          latitude: latitude,
                                                          longitude: longitude,
                                                          zoneid: '1',
                                                          token:
                                                              '${prefs?.getString(AppConstants.token)}',
                                                        )));
                                          },
                                          child: const Padding(
                                            padding: EdgeInsets.all(8.0),
                                            child: Icon(Icons.calendar_month),
                                          ))
                                      : const SizedBox(),
                                  const SizedBox(
                                    width: 5,
                                  ),
                                ],
                              ),
                            ],
                          );
                        })
                      : SizedBox(),
                  Expanded(
                    child: Stack(
                      children: [
                        GetBuilder<StoreController>(builder: (storeController) {
                          return GetBuilder<CategoryController>(
                              builder: (categoryController) {
                            Store? store;
                            log("the teams is the ${storeController.store}");

                            if (storeController.store != null &&
                                storeController.store!.name != null &&
                                categoryController.categoryList != null) {
                              store = storeController.store;
                              storeController.setCategoryList();
                            }

                            return (storeController.store != null &&
                                    storeController.store!.name != null &&
                                    categoryController.categoryList != null)
                                ? CustomScrollView(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    controller: scrollController,
                                    slivers: [
                                      ResponsiveHelper.isDesktop(context)
                                          ? SliverToBoxAdapter(
                                              child: Container(
                                                color: const Color(0xFF4EA24E),
                                                padding: const EdgeInsets.all(
                                                    Dimensions
                                                        .paddingSizeExtraSmall),
                                                alignment: Alignment.center,
                                                child: Center(
                                                    child: SizedBox(
                                                        width: Dimensions
                                                            .webMaxWidth,
                                                        child: Padding(
                                                          padding: const EdgeInsets
                                                              .symmetric(
                                                              horizontal: Dimensions
                                                                  .paddingSizeSmall),
                                                          child: Row(children: [
                                                            Expanded(
                                                              child: ClipRRect(
                                                                borderRadius:
                                                                    BorderRadius.circular(
                                                                        Dimensions
                                                                            .radiusDefault),
                                                                child: Stack(
                                                                  children: [
                                                                    CustomImage(
                                                                      fit: BoxFit
                                                                          .cover,
                                                                      height:
                                                                          240,
                                                                      width:
                                                                          590,
                                                                      image:
                                                                          store?.coverPhotoFullUrl ??
                                                                              '',
                                                                    ),
                                                                    store?.discount !=
                                                                            null
                                                                        ? Positioned(
                                                                            bottom:
                                                                                0,
                                                                            left:
                                                                                0,
                                                                            right:
                                                                                0,
                                                                            child:
                                                                                Container(
                                                                              width: double.infinity,
                                                                              decoration: BoxDecoration(
                                                                                color: Theme.of(context).primaryColor,
                                                                              ),
                                                                              padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                                                                              child: Text(
                                                                                '${store?.discount!.discountType == 'percent' ? '${store?.discount!.discount}% ${'off'.tr}' : '${PriceConverter.convertPrice(store?.discount!.discount)} ${'off'.tr}'} '
                                                                                '${'on_all_products'.tr}, ${'after_minimum_purchase'.tr} ${PriceConverter.convertPrice(store?.discount!.minPurchase)},'
                                                                                ' ${'daily_time'.tr}: ${DateConverter.convertTimeToTime(store!.discount!.startTime!)} '
                                                                                '- ${DateConverter.convertTimeToTime(store.discount!.endTime!)}',
                                                                                style: robotoMedium.copyWith(
                                                                                  fontSize: Dimensions.fontSizeSmall,
                                                                                  color: Colors.black,
                                                                                ),
                                                                                textAlign: TextAlign.center,
                                                                                maxLines: 2,
                                                                                overflow: TextOverflow.ellipsis,
                                                                              ),
                                                                            ),
                                                                          )
                                                                        : const SizedBox(),
                                                                  ],
                                                                ),
                                                              ),
                                                            ),
                                                            const SizedBox(
                                                                width: Dimensions
                                                                    .paddingSizeLarge),
                                                            Expanded(
                                                                child: StoreDescriptionViewWidget(
                                                                    store:
                                                                        store)),
                                                          ]),
                                                        ))),
                                              ),
                                            )
                                          : SliverAppBar(
                                              expandedHeight: 250,
                                              toolbarHeight: 100,
                                              pinned: true,
                                              floating: false,
                                              elevation: 1,
                                              backgroundColor:
                                                  Theme.of(context).cardColor,
                                              leading: widget.comefrom == true
                                                  ? const SizedBox()
                                                  : IconButton(
                                                      icon: Container(
                                                        height: 50,
                                                        width: 50,
                                                        decoration: BoxDecoration(
                                                            shape:
                                                                BoxShape.circle,
                                                            color: Theme.of(
                                                                    context)
                                                                .primaryColor),
                                                        alignment:
                                                            Alignment.center,
                                                        child: Icon(
                                                            Icons.chevron_left,
                                                            color: Theme.of(
                                                                    context)
                                                                .cardColor),
                                                      ),
                                                      onPressed: () {
                                                        Navigator.pop(context);
                                                        Get.find<
                                                                SplashController>()
                                                            .removeModule();
                                                      },
                                                    ),
                                              flexibleSpace: FlexibleSpaceBar(
                                                titlePadding:
                                                    EdgeInsets.only(top: 0),
                                                centerTitle: true,
                                                expandedTitleScale: 1,
                                                title:
                                                    CustomizableSpaceBarWidget(
                                                  builder:
                                                      (context, scrollingRate) {
                                                    return Container(
                                                      height: store!.discount !=
                                                              null
                                                          ? 145
                                                          : 80,
                                                      decoration: BoxDecoration(
                                                        color: Theme.of(context)
                                                            .cardColor,
                                                        borderRadius: const BorderRadius
                                                            .vertical(
                                                            top: Radius.circular(
                                                                Dimensions
                                                                    .radiusLarge)),
                                                      ),
                                                      child: Column(
                                                        children: [
                                                          store.discount != null
                                                              ? Flexible(
                                                                  child:
                                                                      Container(
                                                                    width: double
                                                                        .infinity,
                                                                    decoration:
                                                                        BoxDecoration(
                                                                      color: Theme.of(
                                                                              context)
                                                                          .primaryColor
                                                                          .withOpacity(1 -
                                                                              scrollingRate),
                                                                      borderRadius: const BorderRadius
                                                                          .vertical(
                                                                          top: Radius.circular(
                                                                              Dimensions.radiusLarge)),
                                                                    ),
                                                                    padding: EdgeInsets.all(Dimensions
                                                                            .paddingSizeExtraSmall -
                                                                        (GetPlatform.isAndroid
                                                                            ? (scrollingRate *
                                                                                Dimensions.paddingSizeExtraSmall)
                                                                            : 0)),
                                                                    child: Text(
                                                                      '${store.discount!.discountType == 'percent' ? '${store.discount!.discount}% ${'off'.tr}' : '${PriceConverter.convertPrice(store.discount!.discount)} ${'off'.tr}'} '
                                                                      '${'on_all_products'.tr}, ${'after_minimum_purchase'.tr} ${PriceConverter.convertPrice(store.discount!.minPurchase)},'
                                                                      ' ${'daily_time'.tr}: ${DateConverter.convertTimeToTime(store.discount!.startTime!)} '
                                                                      '- ${DateConverter.convertTimeToTime(store.discount!.endTime!)}',
                                                                      style: robotoMedium
                                                                          .copyWith(
                                                                        fontSize:
                                                                            Dimensions.fontSizeSmall,
                                                                        color: Colors
                                                                            .black
                                                                            .withOpacity(1 -
                                                                                scrollingRate),
                                                                      ),
                                                                      textAlign:
                                                                          TextAlign
                                                                              .center,
                                                                      maxLines:
                                                                          2,
                                                                      overflow:
                                                                          TextOverflow
                                                                              .ellipsis,
                                                                    ),
                                                                  ),
                                                                )
                                                              : const SizedBox(),
                                                          Flexible(
                                                            child: Container(
                                                              color: Theme.of(
                                                                      context)
                                                                  .cardColor
                                                                  .withOpacity(
                                                                      scrollingRate),
                                                              padding:
                                                                  EdgeInsets
                                                                      .only(
                                                                bottom: 0,
                                                                left: Get.find<
                                                                            LocalizationController>()
                                                                        .isLtr
                                                                    ? 40 *
                                                                        scrollingRate
                                                                    : 0,
                                                                right: Get.find<
                                                                            LocalizationController>()
                                                                        .isLtr
                                                                    ? 0
                                                                    : 40 *
                                                                        scrollingRate,
                                                              ),
                                                              child: Align(
                                                                alignment: Alignment
                                                                    .bottomLeft,
                                                                child:
                                                                    Container(
                                                                  height:
                                                                      110, // Adjusted height dynamically

                                                                  color: Theme.of(
                                                                          context)
                                                                      .cardColor
                                                                      .withOpacity(scrollingRate ==
                                                                              0.0
                                                                          ? 1
                                                                          : 0),
                                                                  padding:
                                                                      EdgeInsets
                                                                          .only(
                                                                    left: Get.find<LocalizationController>()
                                                                            .isLtr
                                                                        ? 20
                                                                        : 0,
                                                                    right: Get.find<LocalizationController>()
                                                                            .isLtr
                                                                        ? 0
                                                                        : 20,
                                                                  ),
                                                                  child: Row(
                                                                      children: [
                                                                        ClipRRect(
                                                                          borderRadius:
                                                                              BorderRadius.circular(Dimensions.radiusSmall),
                                                                          child:
                                                                              Stack(children: [
                                                                            CustomImage(
                                                                              image: '${store.logoFullUrl}',
                                                                              height: 60 - (scrollingRate * 15),
                                                                              width: 70 - (scrollingRate * 15),
                                                                              fit: BoxFit.cover,
                                                                            ),
                                                                            storeController.isStoreOpenNow(store.active!, store.schedules)
                                                                                ? const SizedBox()
                                                                                : Positioned(
                                                                                    bottom: 0,
                                                                                    left: 0,
                                                                                    right: 0,
                                                                                    child: Container(
                                                                                      height: 30,
                                                                                      alignment: Alignment.center,
                                                                                      decoration: BoxDecoration(
                                                                                        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(Dimensions.radiusSmall)),
                                                                                        color: Colors.black.withOpacity(0.6),
                                                                                      ),
                                                                                      child: Text(
                                                                                        'closed_now'.tr,
                                                                                        textAlign: TextAlign.center,
                                                                                        style: robotoRegular.copyWith(color: Colors.white, fontSize: Dimensions.fontSizeSmall),
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                          ]),
                                                                        ),
                                                                        const SizedBox(
                                                                            width:
                                                                                Dimensions.paddingSizeSmall),
                                                                        Expanded(
                                                                            child: Column(
                                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                                mainAxisAlignment: MainAxisAlignment.center,
                                                                                children: [
                                                                              Row(children: [
                                                                                Expanded(
                                                                                    child: Text(
                                                                                  store.name!,
                                                                                  style: robotoMedium.copyWith(fontSize: 13.5, color: Theme.of(context).textTheme.bodyMedium!.color),
                                                                                  maxLines: 2,
                                                                                  overflow: TextOverflow.ellipsis,
                                                                                )),
                                                                                const SizedBox(width: Dimensions.paddingSizeSmall),
                                                                              ]),
                                                                              const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                                                                              Text(
                                                                                store.address ?? '',
                                                                                maxLines: 1,
                                                                                overflow: TextOverflow.ellipsis,
                                                                                style: robotoRegular.copyWith(fontSize: 12, color: Theme.of(context).disabledColor),
                                                                              ),
                                                                              SizedBox(height: ResponsiveHelper.isDesktop(context) ? Dimensions.paddingSizeExtraSmall : 0),
                                                                              Row(children: [
                                                                                Flexible(
                                                                                  child: Text('minimum_order'.tr,
                                                                                      style: robotoRegular.copyWith(
                                                                                        fontSize: 11,
                                                                                        color: Theme.of(context).disabledColor,
                                                                                      ),
                                                                                      maxLines: 1,
                                                                                      overflow: TextOverflow.ellipsis),
                                                                                ),
                                                                                const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                                                                                Text(
                                                                                  PriceConverter.convertPrice(store.minimumOrder),
                                                                                  textDirection: TextDirection.ltr,
                                                                                  style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeExtraSmall - (scrollingRate * 2), color: Theme.of(context).primaryColor),
                                                                                ),
                                                                              ]),
                                                                            ])),
                                                                        GetBuilder<FavouriteController>(builder:
                                                                            (favouriteController) {
                                                                          bool
                                                                              isWished =
                                                                              favouriteController.wishStoreIdList.contains(store!.id);
                                                                          return InkWell(
                                                                            onTap:
                                                                                () {
                                                                              if (AuthHelper.isLoggedIn()) {
                                                                                isWished ? favouriteController.removeFromFavouriteList(store!.id, true) : favouriteController.addToFavouriteList(null, store?.id, true);
                                                                              } else {
                                                                                showCustomSnackBar('you_are_not_logged_in'.tr);
                                                                              }
                                                                            },
                                                                            child:
                                                                                Container(
                                                                              decoration: BoxDecoration(
                                                                                color: Theme.of(context).primaryColor.withOpacity(0.1),
                                                                                borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                                                                              ),
                                                                              padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                                                                              child: Icon(
                                                                                isWished ? Icons.favorite : Icons.favorite_border,
                                                                                color: isWished ? Theme.of(context).primaryColor : Theme.of(context).disabledColor,
                                                                                size: 24 - (scrollingRate * 4),
                                                                              ),
                                                                            ),
                                                                          );
                                                                        }),
                                                                        const SizedBox(
                                                                            width:
                                                                                Dimensions.paddingSizeSmall),
                                                                        AppConstants.webHostedUrl.isNotEmpty
                                                                            ? InkWell(
                                                                                onTap: () {
                                                                                  storeController.shareStore();
                                                                                },
                                                                                child: Container(
                                                                                  decoration: BoxDecoration(
                                                                                    color: Theme.of(context).primaryColor.withOpacity(0.1),
                                                                                    borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                                                                                  ),
                                                                                  padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                                                                                  child: Icon(
                                                                                    Icons.share,
                                                                                    size: 24 - (scrollingRate * 4),
                                                                                  ),
                                                                                ),
                                                                              )
                                                                            : const SizedBox(),
                                                                        const SizedBox(
                                                                            width:
                                                                                Dimensions.paddingSizeSmall),
                                                                      ]),
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    );
                                                  },
                                                ),
                                                background: Align(
                                                  alignment:
                                                      Alignment.topCenter,
                                                  child: SizedBox(
                                                    height: 170,
                                                    width: double.infinity,
                                                    child: CustomImage(
                                                      fit: BoxFit.fill,
                                                      image:
                                                          '${store!.coverPhotoFullUrl}',
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              // actions: const [
                                              //   SizedBox(),
                                              // ],
                                            ),

                                      (ResponsiveHelper.isDesktop(context) &&
                                              storeController
                                                      .recommendedItemModel !=
                                                  null &&
                                              storeController
                                                  .recommendedItemModel!
                                                  .items!
                                                  .isNotEmpty)
                                          ? SliverToBoxAdapter(
                                              child: Container(
                                                color: Theme.of(context)
                                                    .primaryColor
                                                    .withOpacity(0.10),
                                                child: Center(
                                                  child: SizedBox(
                                                    width:
                                                        Dimensions.webMaxWidth,
                                                    height: ResponsiveHelper
                                                            .isDesktop(context)
                                                        ? 325
                                                        : 125,
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        const SizedBox(
                                                            height: Dimensions
                                                                .paddingSizeSmall),
                                                        Text(
                                                            'recommended_for_you'
                                                                .tr,
                                                            style: robotoMedium
                                                                .copyWith(
                                                                    fontSize:
                                                                        Dimensions
                                                                            .fontSizeLarge,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w700)),
                                                        const SizedBox(
                                                            height: Dimensions
                                                                .paddingSizeExtraSmall),
                                                        Text('here_is_what_you_might_like'.tr,
                                                            style: robotoRegular.copyWith(
                                                                fontSize: Dimensions
                                                                    .fontSizeSmall,
                                                                color: Theme.of(
                                                                        context)
                                                                    .disabledColor)),
                                                        const SizedBox(
                                                            height: Dimensions
                                                                .paddingSizeExtraSmall),
                                                        SizedBox(
                                                          height: 250,
                                                          child: Builder(
                                                              builder:
                                                                  (context) {
                                                            final items =
                                                                storeController
                                                                        .recommendedItemModel
                                                                        ?.items ??
                                                                    [];
                                                            // injectProductsMetaTags(
                                                            //     items,
                                                            //     prefix:
                                                            //         "recommended",
                                                            //     storeName: store
                                                            //         ?.name);
                                                            return ListView
                                                                .builder(
                                                              shrinkWrap: true,
                                                              scrollDirection:
                                                                  Axis.horizontal,
                                                              itemCount:
                                                                  storeController
                                                                      .recommendedItemModel!
                                                                      .items!
                                                                      .length,
                                                              physics:
                                                                  const BouncingScrollPhysics(),
                                                              padding: const EdgeInsets
                                                                  .symmetric(
                                                                  vertical:
                                                                      Dimensions
                                                                          .paddingSizeExtraSmall),
                                                              itemBuilder:
                                                                  (context,
                                                                      index) {
                                                                return Container(
                                                                  width: 225,
                                                                  padding: const EdgeInsets
                                                                      .only(
                                                                      right: Dimensions
                                                                          .paddingSizeSmall,
                                                                      left: Dimensions
                                                                          .paddingSizeExtraSmall),
                                                                  margin: const EdgeInsets
                                                                      .only(
                                                                      right: Dimensions
                                                                          .paddingSizeSmall),
                                                                  child:
                                                                      WebItemWidget(
                                                                    isStore:
                                                                        false,
                                                                    item: storeController
                                                                        .recommendedItemModel!
                                                                        .items![index],
                                                                    store: null,
                                                                    storename:
                                                                        store?.name ??
                                                                            "",
                                                                    index:
                                                                        index,
                                                                    length:
                                                                        null,
                                                                    isCampaign:
                                                                        false,
                                                                    inStore:
                                                                        true,
                                                                  ),
                                                                );
                                                                // );
                                                              },
                                                            );
                                                          }),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            )
                                          : const SliverToBoxAdapter(
                                              child: SizedBox()),
                                      const SliverToBoxAdapter(
                                          child: SizedBox()),

                                      ///web view..
                                      ResponsiveHelper.isDesktop(context)
                                          ? SliverToBoxAdapter(
                                              child: FooterView(
                                                child: SizedBox(
                                                  width: Dimensions.webMaxWidth,
                                                  child: Padding(
                                                    padding: const EdgeInsets
                                                        .only(
                                                        top: Dimensions
                                                            .paddingSizeSmall),
                                                    child: Row(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                      children: [
                                                        // InkWell(
                                                        //   onTap: () {
                                                        //     Navigator.push(
                                                        //         context,
                                                        //         MaterialPageRoute(
                                                        //             builder: (context) =>
                                                        //                 TypeAheadExample()));
                                                        //   },
                                                        //   child: Container(
                                                        //     height: 100,
                                                        //     width: 100,
                                                        //     color: Colors.red,
                                                        //   ),
                                                        // ),
                                                        Container(
                                                          // color: Colors.red,
                                                          width: 200,
                                                          decoration: BoxDecoration(
                                                              border:
                                                                  Border.all(
                                                                      width:
                                                                          0.5)),
                                                          child: Row(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              Expanded(
                                                                child: ListView
                                                                    .builder(
                                                                  shrinkWrap:
                                                                      true,
                                                                  scrollDirection:
                                                                      Axis.vertical,
                                                                  itemCount:
                                                                      storeController
                                                                          .categoryList!
                                                                          .length,
                                                                  padding: const EdgeInsets
                                                                      .only(
                                                                      left: Dimensions
                                                                          .paddingSizeSmall),
                                                                  physics:
                                                                      const NeverScrollableScrollPhysics(),
                                                                  itemBuilder:
                                                                      (context,
                                                                          index) {
                                                                    return InkWell(
                                                                      onTap:
                                                                          () {
                                                                        storeController.setCategoryIndex(
                                                                            index,
                                                                            itemSearching:
                                                                                storeController.isSearching);
                                                                      },
                                                                      child:
                                                                          Padding(
                                                                        padding: const EdgeInsets
                                                                            .only(
                                                                            bottom:
                                                                                Dimensions.paddingSizeSmall),
                                                                        child:
                                                                            Container(
                                                                          padding: const EdgeInsets
                                                                              .symmetric(
                                                                              horizontal: Dimensions.paddingSizeSmall,
                                                                              vertical: Dimensions.paddingSizeExtraSmall),
                                                                          decoration: BoxDecoration(
                                                                              gradient: LinearGradient(begin: Alignment.bottomRight, end: Alignment.topLeft, colors: <Color>[
                                                                            index == storeController.categoryIndex
                                                                                ? Theme.of(context).primaryColor.withOpacity(0.50)
                                                                                : Colors.transparent,
                                                                            index == storeController.categoryIndex
                                                                                ? Theme.of(context).cardColor
                                                                                : Colors.transparent,
                                                                          ])),
                                                                          child: Column(
                                                                              mainAxisAlignment: MainAxisAlignment.center,
                                                                              crossAxisAlignment: CrossAxisAlignment.start,
                                                                              children: [
                                                                                Text(
                                                                                  storeController.categoryList![index].name!,
                                                                                  maxLines: 1,
                                                                                  overflow: TextOverflow.ellipsis,
                                                                                  style: index == storeController.categoryIndex ? robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).primaryColor) : robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall),
                                                                                ),
                                                                              ]),
                                                                        ),
                                                                      ),
                                                                    );
                                                                  },
                                                                ),
                                                              ),
                                                              Container(
                                                                height: storeController
                                                                        .categoryList!
                                                                        .length *
                                                                    50,
                                                                width: 1,
                                                                color: Theme.of(
                                                                        context)
                                                                    .disabledColor
                                                                    .withOpacity(
                                                                        0.5),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            width: Dimensions
                                                                .paddingSizeLarge),
                                                        // _suggestions.isEmpty
                                                        //     ? SizedBox()
                                                        //     :
                                                        Expanded(
                                                            child: InkWell(
                                                          onTap: () {},
                                                          child: Column(
                                                            children: [
                                                              const SizedBox(
                                                                height: 10,
                                                              ),
                                                              Row(
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .end,
                                                                children: [
                                                                  InkWell(
                                                                    onTap: () {
                                                                      Get.toNamed(RouteHelper.getSearchRoute(
                                                                          storename:
                                                                              '${widget.storename}',
                                                                          usenewapi:
                                                                              "newapi",
                                                                          storeid: storeController
                                                                              .store!
                                                                              .id
                                                                              .toString()));
                                                                    },
                                                                    child:
                                                                        Container(
                                                                      padding: const EdgeInsets
                                                                          .all(
                                                                          Dimensions
                                                                              .paddingSizeExtraSmall),
                                                                      height:
                                                                          45,
                                                                      width:
                                                                          430,
                                                                      decoration:
                                                                          BoxDecoration(
                                                                        borderRadius:
                                                                            BorderRadius.circular(Dimensions.radiusDefault),
                                                                        color: Theme.of(context)
                                                                            .cardColor,
                                                                        border: Border.all(
                                                                            color:
                                                                                Theme.of(context).primaryColor.withOpacity(0.40)),
                                                                      ),
                                                                      child:
                                                                          const Row(
                                                                        children: [
                                                                          Text(
                                                                              "Search Your Item"),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  const SizedBox(
                                                                      width: Dimensions
                                                                          .paddingSizeSmall),
                                                                  (Get.find<SplashController>()
                                                                              .configModel!
                                                                              .moduleConfig!
                                                                              .module!
                                                                              .vegNonVeg! &&
                                                                          Get.find<SplashController>()
                                                                              .configModel!
                                                                              .toggleVegNonVeg!)
                                                                      ? SizedBox(
                                                                          width:
                                                                              300,
                                                                          height:
                                                                              30,
                                                                          child:
                                                                              ListView.builder(
                                                                            shrinkWrap:
                                                                                true,
                                                                            scrollDirection:
                                                                                Axis.horizontal,
                                                                            itemCount:
                                                                                Get.find<ItemController>().itemTypeList.length,
                                                                            padding:
                                                                                const EdgeInsets.only(left: Dimensions.paddingSizeSmall),
                                                                            physics:
                                                                                const NeverScrollableScrollPhysics(),
                                                                            itemBuilder:
                                                                                (context, index) {
                                                                              return Padding(
                                                                                padding: const EdgeInsets.only(right: Dimensions.paddingSizeSmall),
                                                                                child: CustomCheckBoxWidget(
                                                                                  title: Get.find<ItemController>().itemTypeList[index].tr,
                                                                                  value: storeController.type == Get.find<ItemController>().itemTypeList[index],
                                                                                  onClick: () {
                                                                                    if (storeController.isSearching) {
                                                                                      storeController.getStoreSearchItemList(
                                                                                        storeController.searchText,
                                                                                        widget.store!.id.toString(),
                                                                                        1,
                                                                                        Get.find<ItemController>().itemTypeList[index],
                                                                                      );
                                                                                    } else {
                                                                                      storeController.getStoreItemList(storeController.store!.id, 1, Get.find<ItemController>().itemTypeList[index], true);
                                                                                    }
                                                                                  },
                                                                                ),
                                                                              );
                                                                            },
                                                                          ),
                                                                        )
                                                                      : const SizedBox(),
                                                                ],
                                                              ),
                                                              const SizedBox(
                                                                  height: Dimensions
                                                                      .paddingSizeSmall),
                                                              PaginatedListView(
                                                                scrollController:
                                                                    scrollController,
                                                                onPaginate: (int?
                                                                    offset) {
                                                                  if (storeController
                                                                      .isSearching) {
                                                                    storeController
                                                                        .getStoreSearchItemList(
                                                                      storeController
                                                                          .searchText,
                                                                      widget
                                                                          .store!
                                                                          .id
                                                                          .toString(),
                                                                      offset!,
                                                                      storeController
                                                                          .type,
                                                                    );
                                                                  } else {
                                                                    storeController.getStoreItemList(
                                                                        widget.store!.id ??
                                                                            storeController
                                                                                .store!.id,
                                                                        offset!,
                                                                        storeController
                                                                            .type,
                                                                        false);
                                                                  }
                                                                },
                                                                totalSize: storeController.isSearching
                                                                    ? storeController
                                                                        .storeSearchItemModel
                                                                        ?.totalSize
                                                                    : storeController
                                                                        .storeItemModel
                                                                        ?.totalSize,
                                                                offset: storeController.isSearching
                                                                    ? storeController
                                                                        .storeSearchItemModel
                                                                        ?.offset
                                                                    : storeController
                                                                        .storeItemModel
                                                                        ?.offset,
                                                                itemView: Builder(
                                                                    builder:
                                                                        (context) {
                                                                  final List<
                                                                      Item?> items = storeController
                                                                          .isSearching
                                                                      ? (storeController.storeSearchItemModel?.items ??
                                                                              [])
                                                                          .cast<
                                                                              Item?>()
                                                                      : (storeController.categoryList!.isNotEmpty &&
                                                                              storeController.storeItemModel !=
                                                                                  null)
                                                                          ? (storeController.storeItemModel!.items ?? [])
                                                                              .cast<Item?>()
                                                                          : <Item?>[];

                                                                  // ✅ Inject JSON-LD instead of multiple meta tags

                                                                  // injectProductsMetaTags(
                                                                  //     items,
                                                                  //     prefix:
                                                                  //         "store",
                                                                  //     storeName:
                                                                  //         widget
                                                                  //             .storename);
                                                                  return Padding(
                                                                    padding:
                                                                        const EdgeInsets
                                                                            .all(
                                                                            2.0),
                                                                    child:
                                                                        WebItemsView(
                                                                      storenameweb:
                                                                          widget
                                                                              .storename,
                                                                      isStore:
                                                                          false,
                                                                      stores:
                                                                          null,
                                                                      fromStore:
                                                                          true,
                                                                      items: storeController
                                                                              .isSearching
                                                                          ? storeController
                                                                              .storeSearchItemModel
                                                                              ?.items
                                                                          : (storeController.categoryList!.isNotEmpty && storeController.storeItemModel != null)
                                                                              ? storeController.storeItemModel!.items
                                                                              : null,
                                                                      inStorePage:
                                                                          true,
                                                                      padding:
                                                                          const EdgeInsets
                                                                              .symmetric(
                                                                        horizontal:
                                                                            Dimensions.paddingSizeSmall,
                                                                        vertical:
                                                                            Dimensions.paddingSizeSmall,
                                                                      ),
                                                                    ),
                                                                  );
                                                                }),
                                                              ),
                                                            ],
                                                          ),
                                                        ))
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            )
                                          : const SliverToBoxAdapter(
                                              child: SizedBox()),

                                      ///mobile view..
                                      ResponsiveHelper.isDesktop(context)
                                          ? const SliverToBoxAdapter(
                                              child: SizedBox())
                                          : SliverToBoxAdapter(
                                              child: Center(
                                                  child: Container(
                                              width: Dimensions.webMaxWidth,
                                              padding:
                                                  const EdgeInsets.fromLTRB(
                                                      Dimensions
                                                          .paddingSizeSmall,
                                                      0,
                                                      Dimensions
                                                          .paddingSizeSmall,
                                                      0),
                                              color:
                                                  Theme.of(context).cardColor,
                                              child: Column(children: [
                                                ResponsiveHelper.isDesktop(
                                                        context)
                                                    ? const SizedBox()
                                                    : StoreDescriptionViewWidget(
                                                        store: store),
                                                const SizedBox(),

                                                store?.announcementActive ??
                                                        false
                                                    ? Container(
                                                        decoration:
                                                            BoxDecoration(
                                                          color:
                                                              Theme.of(context)
                                                                  .primaryColor
                                                                  .withOpacity(
                                                                      0.05),
                                                          borderRadius: BorderRadius
                                                              .circular(Dimensions
                                                                  .radiusDefault),
                                                          border: Border.all(
                                                              color: Theme.of(
                                                                      context)
                                                                  .primaryColor
                                                                  .withOpacity(
                                                                      0.2)),
                                                        ),
                                                        padding: const EdgeInsets
                                                            .all(Dimensions
                                                                .paddingSizeSmall),
                                                        margin: const EdgeInsets
                                                            .only(
                                                            top: Dimensions
                                                                .paddingSizeSmall),
                                                        child: Row(children: [
                                                          Image.asset(
                                                              Images
                                                                  .announcement,
                                                              height: 20,
                                                              width: 20),
                                                          const SizedBox(
                                                              width: Dimensions
                                                                  .paddingSizeSmall),
                                                          Flexible(
                                                              child: Text(
                                                                  store?.announcementMessage ??
                                                                      '',
                                                                  style: robotoRegular
                                                                      .copyWith(
                                                                          fontSize:
                                                                              Dimensions.fontSizeSmall))),
                                                        ]),
                                                      )
                                                    : const SizedBox(),
                                                // Store banner comment hua
                                                StoreBannerWidget(
                                                    storeController:
                                                        storeController),
                                                const SizedBox(height: 10),
                                                (!ResponsiveHelper.isDesktop(
                                                            context) &&
                                                        storeController
                                                                .recommendedItemModel !=
                                                            null &&
                                                        storeController
                                                            .recommendedItemModel!
                                                            .items!
                                                            .isNotEmpty)
                                                    ? Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                              'recommended_for_you'
                                                                  .tr,
                                                              style:
                                                                  robotoMedium),
                                                          const SizedBox(
                                                              height: Dimensions
                                                                  .paddingSizeExtraSmall),
                                                          SizedBox(
                                                            height: ResponsiveHelper
                                                                    .isDesktop(
                                                                        context)
                                                                ? 150
                                                                : 145,
                                                            child: ListView
                                                                .builder(
                                                              scrollDirection:
                                                                  Axis.horizontal,
                                                              itemCount:
                                                                  storeController
                                                                      .recommendedItemModel!
                                                                      .items!
                                                                      .length,
                                                              physics:
                                                                  const BouncingScrollPhysics(),
                                                              itemBuilder:
                                                                  (context,
                                                                      index) {
                                                                return Padding(
                                                                  padding: ResponsiveHelper
                                                                          .isDesktop(
                                                                              context)
                                                                      ? const EdgeInsets
                                                                          .symmetric(
                                                                          vertical:
                                                                              20)
                                                                      : const EdgeInsets
                                                                          .symmetric(
                                                                          vertical:
                                                                              10),
                                                                  child:
                                                                      Container(
                                                                    width: ResponsiveHelper.isDesktop(
                                                                            context)
                                                                        ? 500
                                                                        : 335,
                                                                    padding: const EdgeInsets
                                                                        .only(
                                                                        right: Dimensions
                                                                            .paddingSizeSmall,
                                                                        left: Dimensions
                                                                            .paddingSizeExtraSmall),
                                                                    margin: const EdgeInsets
                                                                        .only(
                                                                        right: Dimensions
                                                                            .paddingSizeSmall),
                                                                    child:
                                                                        ItemWidget(
                                                                      isStore:
                                                                          false,
                                                                      item: storeController
                                                                          .recommendedItemModel!
                                                                          .items![index],
                                                                      store:
                                                                          null,
                                                                      index:
                                                                          index,
                                                                      length:
                                                                          null,
                                                                      isCampaign:
                                                                          false,
                                                                      inStore:
                                                                          true,
                                                                    ),
                                                                  ),
                                                                );
                                                              },
                                                            ),
                                                          ),
                                                        ],
                                                      )
                                                    : const SizedBox(),
                                              ]),
                                            ))),

                                      ResponsiveHelper.isDesktop(context)
                                          ? const SliverToBoxAdapter(
                                              child: SizedBox())
                                          : (storeController
                                                  .categoryList!.isNotEmpty)
                                              ? SliverPersistentHeader(
                                                  pinned: true,
                                                  delegate: SliverDelegate(
                                                      height: 90,
                                                      child: Center(
                                                          child: Container(
                                                        width: Dimensions
                                                            .webMaxWidth,
                                                        decoration:
                                                            BoxDecoration(
                                                          color:
                                                              Theme.of(context)
                                                                  .cardColor,
                                                          boxShadow: const [
                                                            BoxShadow(
                                                                color: Colors
                                                                    .black12,
                                                                blurRadius: 5,
                                                                spreadRadius: 1)
                                                          ],
                                                        ),
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                vertical: 0),
                                                        child: Column(
                                                          children: [
                                                            Padding(
                                                              padding: const EdgeInsets
                                                                  .symmetric(
                                                                  horizontal:
                                                                      Dimensions
                                                                          .paddingSizeSmall),
                                                              child: Row(
                                                                  children: [
                                                                    Text(
                                                                        'all_products'
                                                                            .tr,
                                                                        style: robotoBold.copyWith(
                                                                            fontSize:
                                                                                Dimensions.fontSizeDefault)),
                                                                    const Expanded(
                                                                        child:
                                                                            SizedBox()),
                                                                    !ResponsiveHelper.isDesktop(
                                                                            context)
                                                                        ? InkWell(
                                                                            onTap: () => Get.toNamed(RouteHelper.getSearchRoute(
                                                                                storename: '${widget.storename}',
                                                                                usenewapi: "newapi",
                                                                                storeid: storeController.store?.id.toString())),
                                                                            child:
                                                                                Container(
                                                                              decoration: BoxDecoration(
                                                                                borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                                                                                color: Theme.of(context).primaryColor.withOpacity(0.1),
                                                                              ),
                                                                              padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                                                                              child: Icon(Icons.search, size: 28, color: Theme.of(context).primaryColor),
                                                                            ),
                                                                          )
                                                                        : const SizedBox(),
                                                                    storeController
                                                                            .type
                                                                            .isNotEmpty
                                                                        ? VegFilterWidget(
                                                                            type:
                                                                                storeController.type,
                                                                            onSelected:
                                                                                (String type) {
                                                                              storeController.getStoreItemList(storeController.store!.id, 1, type, true);
                                                                            },
                                                                          )
                                                                        : const SizedBox(),
                                                                  ]),
                                                            ),
                                                            const SizedBox(
                                                                height: Dimensions
                                                                    .paddingSizeSmall),
                                                            SizedBox(
                                                              height: 30,
                                                              child: ListView
                                                                  .builder(
                                                                scrollDirection:
                                                                    Axis.horizontal,
                                                                itemCount:
                                                                    storeController
                                                                        .categoryList!
                                                                        .length,
                                                                padding: const EdgeInsets
                                                                    .only(
                                                                    left: Dimensions
                                                                        .paddingSizeSmall),
                                                                physics:
                                                                    const BouncingScrollPhysics(),
                                                                itemBuilder:
                                                                    (context,
                                                                        index) {
                                                                  return InkWell(
                                                                    onTap: () =>
                                                                        storeController
                                                                            .setCategoryIndex(index),
                                                                    child:
                                                                        Container(
                                                                      padding: const EdgeInsets
                                                                          .symmetric(
                                                                          horizontal: Dimensions
                                                                              .paddingSizeSmall,
                                                                          vertical:
                                                                              Dimensions.paddingSizeExtraSmall),
                                                                      margin: const EdgeInsets
                                                                          .only(
                                                                          right:
                                                                              Dimensions.paddingSizeSmall),
                                                                      decoration:
                                                                          BoxDecoration(
                                                                        borderRadius:
                                                                            BorderRadius.circular(Dimensions.radiusDefault),
                                                                        color: index ==
                                                                                storeController.categoryIndex
                                                                            ? Theme.of(context).primaryColor.withOpacity(0.1)
                                                                            : Colors.transparent,
                                                                      ),
                                                                      child: Column(
                                                                          mainAxisAlignment:
                                                                              MainAxisAlignment.center,
                                                                          children: [
                                                                            Text(
                                                                              storeController.categoryList![index].name!,
                                                                              style: index == storeController.categoryIndex ? robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).primaryColor) : robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall),
                                                                            ),
                                                                          ]),
                                                                    ),
                                                                  );
                                                                },
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ))),
                                                )
                                              : const SliverToBoxAdapter(
                                                  child: SizedBox()),

                                      ResponsiveHelper.isDesktop(context)
                                          ? const SliverToBoxAdapter(
                                              child: SizedBox())
                                          : SliverToBoxAdapter(
                                              child: Container(
                                              width: Dimensions.webMaxWidth,
                                              decoration: BoxDecoration(
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .surface,
                                              ),
                                              child: PaginatedListView(
                                                comefrom: 'showover',
                                                scrollController:
                                                    scrollController,
                                                onPaginate: (int? offset) =>
                                                    storeController
                                                        .getStoreItemList(
                                                            widget.store!
                                                                    .id ??
                                                                storeController
                                                                    .store!.id,
                                                            offset!,
                                                            storeController
                                                                .type,
                                                            false),
                                                totalSize: storeController
                                                    .storeItemModel?.totalSize,
                                                offset: storeController
                                                    .storeItemModel?.offset,
                                                itemView: ItemsView(
                                                  isStore: false,
                                                  stores: null,
                                                  items: (storeController
                                                              .categoryList!
                                                              .isNotEmpty &&
                                                          storeController
                                                                  .storeItemModel !=
                                                              null)
                                                      ? storeController
                                                          .storeItemModel!.items
                                                      : null,
                                                  inStorePage: true,
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: Dimensions
                                                        .paddingSizeSmall,
                                                    vertical: Dimensions
                                                        .paddingSizeSmall,
                                                  ),
                                                ),
                                              ),
                                            )),
                                    ],
                                  )
                                : widget.comefrom == true
                                    ? storeController.categoryList == null
                                        ? Center(
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                Lottie.asset(
                                                    'assets/map/Animation - 1743660057833.json',
                                                    width: 190,
                                                    height: 190,
                                                    fit: BoxFit.fill),
                                                const Text(
                                                  "Everything you need delivered in minutes",
                                                  style: TextStyle(
                                                      color: Colors.grey,
                                                      fontSize: 15,
                                                      fontWeight:
                                                          FontWeight.w500),
                                                ),
                                              ],
                                            ),
                                          )
                                        : StoreDetailsScreenShimmerWidget()
                                    : StoreDetailsScreenShimmerWidget();
                          });
                        }),
                        ResponsiveHelper.isDesktop(context)
                            ? SizedBox()
                            : Positioned(
                                left: 0,
                                right: 0,
                                bottom: 0,
                                child: GetBuilder<CartController>(
                                    builder: (cartController) {
                                  bool isParcel =
                                      Get.find<SplashController>().module !=
                                              null &&
                                          Get.find<SplashController>()
                                              .configModel!
                                              .moduleConfig!
                                              .module!
                                              .isParcel!;

                                  return cartController.cartList.isNotEmpty &&
                                          !ResponsiveHelper.isDesktop(context)
                                      ? BottomCartWidget()
                                      : SizedBox();
                                }),
                              )
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          floatingActionButton:
              GetBuilder<StoreController>(builder: (storeController) {
            return Visibility(
              visible: storeController.showFavButton &&
                  Get.find<SplashController>()
                      .configModel!
                      .moduleConfig!
                      .module!
                      .orderAttachment! &&
                  (storeController.store != null &&
                      storeController.store!.prescriptionOrder!) &&
                  Get.find<SplashController>()
                      .configModel!
                      .prescriptionStatus! &&
                  AuthHelper.isLoggedIn(),
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                  boxShadow: [
                    BoxShadow(
                        color: Theme.of(context).primaryColor.withOpacity(0.5),
                        blurRadius: 10,
                        offset: const Offset(2, 2))
                  ],
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 800),
                    width: storeController.currentState == true
                        ? 0
                        : ResponsiveHelper.isDesktop(context)
                            ? 180
                            : 150,
                    height: 30,
                    curve: Curves.linear,
                    child: Center(
                      child: Text(
                        'prescription_order'.tr,
                        textAlign: TextAlign.center,
                        style: robotoMedium.copyWith(
                            color: Theme.of(context).primaryColor),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () => Get.toNamed(
                      RouteHelper.getCheckoutRoute('prescription',
                          storeId: storeController.store!.id),
                      arguments: CheckoutScreen(
                          fromCart: false,
                          cartList: null,
                          storeId: storeController.store!.id),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor,
                        borderRadius:
                            BorderRadius.circular(Dimensions.radiusSmall),
                      ),
                      padding:
                          const EdgeInsets.all(Dimensions.paddingSizeSmall),
                      child: Image.asset(Images.prescriptionIcon,
                          height: 25, width: 25),
                    ),
                  ),
                ]),
              ),
            );
          }),
          bottomNavigationBar:
              //   GetBuilder<CartController>(builder: (cartController) {
              // bool isParcel = Get.find<SplashController>().module != null &&
              //     Get.find<SplashController>()
              //         .configModel!
              //         .moduleConfig!
              //         .module!
              //         .isParcel!;

              // return
              // cartController.cartList.isNotEmpty &&
              //         !ResponsiveHelper.isDesktop(context)
              //     ? BottomCartWidget() // Show BottomCartWidget if cart is not empty and not desktop
              //     :
              ResponsiveHelper.isDesktop(context)
                  ? SizedBox()
                  : widget.comefrom == true
                      ? SizedBox()
                      : SizedBox(
                          width: size.width,
                          height: 80,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              BottomNavItemWidget(
                                title: 'home'.tr,
                                selectedIcon: Images.homeSelect,
                                unSelectedIcon: Images.homeUnselect,
                                isSelected: _pageIndex == 0,
                                onTap: () {
                                  log("the rahul rahul ${_pageIndex}");
                                  _setPage(0);
                                },
                              ),
                              BottomNavItemWidget(
                                title: isParcel ?? false
                                    ? 'address'.tr
                                    : 'favourite'.tr,
                                selectedIcon: isParcel ?? false
                                    ? Images.addressSelect
                                    : Images.favouriteSelect,
                                unSelectedIcon: isParcel ?? false
                                    ? Images.addressUnselect
                                    : Images.favouriteUnselect,
                                isSelected: _pageIndex == 1,
                                onTap: () {
                                  Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) => DashboardScreen(
                                                pageIndex: 1,
                                              )));
                                },
                              ),
                              Stack(
                                children: [
                                  Positioned(
                                    child: Align(
                                      alignment: Alignment.topCenter,
                                      child: Center(
                                        heightFactor: 0.6,
                                        child: Container(
                                          width: 60,
                                          height: 60,
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                                color:
                                                    Theme.of(context).cardColor,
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
                                                Theme.of(context).primaryColor,
                                            onPressed: () {
                                              if (isParcel ?? false) {
                                                showModalBottomSheet(
                                                  context: context,
                                                  isScrollControlled: true,
                                                  backgroundColor:
                                                      Colors.transparent,
                                                  builder: (con) =>
                                                      ParcelBottomSheetWidget(
                                                          parcelCategoryList: Get
                                                                  .find<
                                                                      ParcelController>()
                                                              .parcelCategoryList),
                                                );
                                              } else {
                                                Get.toNamed(
                                                    RouteHelper.getCartRoute());
                                              }
                                            },
                                            elevation: 0,
                                            child: isParcel ?? false
                                                ? Icon(CupertinoIcons.add,
                                                    size: 34,
                                                    color: Theme.of(context)
                                                        .cardColor)
                                                : CartWidget(
                                                    color: Theme.of(context)
                                                        .cardColor,
                                                    size: 22),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              BottomNavItemWidget(
                                title: 'orders'.tr,
                                selectedIcon: Images.orderSelect,
                                unSelectedIcon: Images.orderUnselect,
                                isSelected: _pageIndex == 3,
                                onTap: () {
                                  Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) => DashboardScreen(
                                                pageIndex: 3,
                                              )));
                                },
                              ),
                              BottomNavItemWidget(
                                title: 'menu'.tr,
                                selectedIcon: Images.menu,
                                unSelectedIcon: Images.menu,
                                isSelected: _pageIndex == 4,
                                onTap: () {
                                  Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) => DashboardScreen(
                                                pageIndex: 4,
                                              )));
                                },
                              ),
                            ],
                          ),
                        )
          // })
          ),
    );
  }
}

class SliverDelegate extends SliverPersistentHeaderDelegate {
  Widget child;
  double height;

  SliverDelegate({required this.child, this.height = 100});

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

class CategoryProduct {
  CategoryModel category;
  List<Item> products;
  CategoryProduct(this.category, this.products);
}
