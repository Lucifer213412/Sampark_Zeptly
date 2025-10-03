import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/common/widgets/cart_widget.dart';
import 'package:zapitly_store_at_door/common/widgets/web_page_title_widget.dart';
import 'package:zapitly_store_at_door/features/dashboard/screens/dashboard_screen.dart';
import 'package:zapitly_store_at_door/features/dashboard/widgets/bottom_nav_item_widget.dart';
import 'package:zapitly_store_at_door/features/dashboard/widgets/parcel_bottom_sheet_widget.dart';
import 'package:zapitly_store_at_door/features/parcel/controllers/parcel_controller.dart';
import 'package:zapitly_store_at_door/features/splash/controllers/splash_controller.dart';
import 'package:zapitly_store_at_door/features/favourite/controllers/favourite_controller.dart';
import 'package:zapitly_store_at_door/helper/auth_helper.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/helper/route_helper.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/util/styles.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_app_bar.dart';
import 'package:zapitly_store_at_door/common/widgets/menu_drawer.dart';
import 'package:zapitly_store_at_door/common/widgets/not_logged_in_screen.dart';
import 'package:zapitly_store_at_door/features/favourite/widgets/fav_item_view_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FavouriteScreen extends StatefulWidget {
  const FavouriteScreen({super.key});

  @override
  FavouriteScreenState createState() => FavouriteScreenState();
}

class FavouriteScreenState extends State<FavouriteScreen>
    with SingleTickerProviderStateMixin {
  TabController? _tabController;
  SharedPreferences? prefs;
  bool? isParcel;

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
    log(" %%%%% iddddddddddd $id $name $latitude");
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
    log("Namez: $namez ${locationData['name']}");

    log("Latitudez: ${locationData['latitude']}");
    log("Zone IDz: ${locationData['zoneid']}");
    log("Countryz: ${locationData['country']}");
    namez = locationData['name'];
    idz = locationData['id'];
    // Fetch the saved latitude and longitude
    latitude = prefs.getString('latitude');
    longitude = prefs.getString('longitude');
    log("tttttttttttttttttttttttttt $latitude");
    log("tttttttttttttttttttttttttt $longitude");

    if (latitude != null && longitude != null) {
      // locationchecksss(latitude, longitude);

      // await homelocationmarket(lat: latitude, long: longitude);
    }
    log("the lll $latitude $longitude");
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
    log("Namez: $namez ${locationData['name']}");

    log("Latitudez: ${locationData['latitude']}");
    log("Zone IDz: ${locationData['zoneid']}");
    log("Countryz: ${locationData['country']}");
    namez = locationData['name'];
    idz = locationData['id'];
    // Fetch the saved latitude and longitude
    latitude = prefs.getString('latitude');
    longitude = prefs.getString('longitude');
    log("tttttttttttttttttttttttttt $latitude");
    log("tttttttttttttttttttttttttt $longitude");

    if (latitude != null && longitude != null) {
      // locationchecksss(latitude, longitude);

      // await homelocationmarket(lat: latitude, long: longitude);
    }
    log("the lll $latitude $longitude");
    if (prefs.getString('latitude') == null ||
        prefs.getString('longitude') == null) {
      // getUserCurrentLocation();
    }
    setState(() {});
  }

  PageController? _pageController;
  int _pageIndex = 1;

  void _setPage(int pageIndex) {
    setState(() {
      _pageController!.jumpToPage(pageIndex);
      _pageIndex = pageIndex;
    });
  }

  @override
  void initState() {
    super.initState();
    fetchLatLng();
    fetchLonglat();
    _tabController = TabController(length: 2, initialIndex: 0, vsync: this);

    initCall();
  }

  void initCall() {
    if (AuthHelper.isLoggedIn()) {
      Get.find<FavouriteController>().getFavouriteList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final Size size = Get.size;

    return Scaffold(
        appBar: CustomAppBar(
            lang: longitude,
            lat: latitude,
            address: prefs?.getString('name') ?? 'your_location',
            title: 'favourite'.tr,
            backButton: false),
        endDrawer: const MenuDrawer(),
        endDrawerEnableOpenDragGesture: false,
        body: AuthHelper.isLoggedIn()
            ? SafeArea(
                child: Column(children: [
                WebScreenTitleWidget(title: 'favourite'.tr),
                SizedBox(
                  width: Dimensions.webMaxWidth,
                  child: Container(
                    width: Dimensions.webMaxWidth,
                    color: Theme.of(context).cardColor,
                    alignment: Alignment.bottomLeft,
                    child: TabBar(
                      tabAlignment: ResponsiveHelper.isDesktop(context)
                          ? TabAlignment.start
                          : null,
                      isScrollable:
                          ResponsiveHelper.isDesktop(context) ? true : false,
                      controller: _tabController,
                      indicatorColor: Theme.of(context).primaryColor,
                      indicatorWeight: 3,
                      labelColor: Theme.of(context).primaryColor,
                      unselectedLabelColor: Theme.of(context).disabledColor,
                      unselectedLabelStyle: robotoRegular.copyWith(
                          color: Theme.of(context).disabledColor,
                          fontSize: Dimensions.fontSizeSmall),
                      labelStyle: robotoBold.copyWith(
                          fontSize: Dimensions.fontSizeSmall,
                          color: Theme.of(context).primaryColor),
                      tabs: [
                        Tab(text: 'item'.tr),
                        Tab(
                            text: Get.find<SplashController>()
                                    .configModel!
                                    .moduleConfig!
                                    .module!
                                    .showRestaurantText!
                                ? 'restaurants'.tr
                                : 'stores'.tr),
                      ],
                    ),
                  ),
                ),
                Expanded(
                    child: TabBarView(
                  controller: _tabController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: const [
                    FavItemViewWidget(isStore: false),
                    FavItemViewWidget(isStore: true),
                  ],
                )),
              ]))
            : NotLoggedInScreen(
                routesall: "favouritescreen",
                callBack: (value) {
                  initCall();
                  setState(() {});
                }),
        bottomNavigationBar: ResponsiveHelper.isDesktop(context)
            ? const SizedBox()
            : 1 == 2
                ? SizedBox(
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
                            log("the rahul rahul $_pageIndex");
                            _setPage(0);
                          },
                        ),
                        BottomNavItemWidget(
                          title:
                              isParcel ?? false ? 'address'.tr : 'favourite'.tr,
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
                                    builder: (context) => const DashboardScreen(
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
                                          color: Theme.of(context).cardColor,
                                          width: 5),
                                      borderRadius: BorderRadius.circular(30),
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
                                            backgroundColor: Colors.transparent,
                                            builder: (con) =>
                                                ParcelBottomSheetWidget(
                                                    parcelCategoryList: Get.find<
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
                                              color:
                                                  Theme.of(context).cardColor)
                                          : CartWidget(
                                              color:
                                                  Theme.of(context).cardColor,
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
                                    builder: (context) => const DashboardScreen(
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
                                    builder: (context) => const DashboardScreen(
                                          pageIndex: 4,
                                        )));
                          },
                        ),
                      ],
                    ),
                  )
                : const SizedBox());
  }
}
