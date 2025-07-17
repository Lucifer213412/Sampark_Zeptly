import 'dart:async';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/common/widgets/footer_view.dart';
import 'package:zapitly_store_at_door/features/category/controllers/category_controller.dart';
import 'package:zapitly_store_at_door/features/splash/controllers/splash_controller.dart';
import 'package:zapitly_store_at_door/features/item/domain/models/item_model.dart';
import 'package:zapitly_store_at_door/features/store/domain/models/store_model.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/helper/route_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/styles.dart';
import 'package:zapitly_store_at_door/common/widgets/cart_widget.dart';
import 'package:zapitly_store_at_door/common/widgets/item_view.dart';
import 'package:zapitly_store_at_door/common/widgets/menu_drawer.dart';
import 'package:zapitly_store_at_door/common/widgets/veg_filter_widget.dart';
import 'package:zapitly_store_at_door/common/widgets/web_menu_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CategoryItemScreen extends StatefulWidget {
  final String? categoryID;
  final String categoryName;
  const CategoryItemScreen(
      {super.key, required this.categoryID, required this.categoryName});

  @override
  CategoryItemScreenState createState() => CategoryItemScreenState();
}

class CategoryItemScreenState extends State<CategoryItemScreen>
    with
        TickerProviderStateMixin,
        AutomaticKeepAliveClientMixin<CategoryItemScreen> {
  final ScrollController scrollController = ScrollController();

  @override
  bool get wantKeepAlive => false;
  final ScrollController storeScrollController = ScrollController();
  TabController? _tabController;

  final scaffoldKey = GlobalKey<ScaffoldState>();
  SharedPreferences? prefs;
  var zoness;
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
    zoness = prefs?.getString('zoneid');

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

  bool _tabChangedRecently = false;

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

  bool _isLoading = true;

  bool _blockApiAfterTabSwitch = false;

  @override
  void initState() {
    super.initState();
    fetchLatLng();
    fetchLonglat();

    _tabController = TabController(length: 2, initialIndex: 0, vsync: this);
    _tabController!.addListener(() {
      if (_tabController!.indexIsChanging) {
        _blockApiAfterTabSwitch = true;
        Future.delayed(const Duration(seconds: 1), () {
          _blockApiAfterTabSwitch = false;
        });
      }
    });

    final catController = Get.find<CategoryController>();
    catController.getSubCategoryList(widget.categoryID);
    catController.getCategoryStoreList(
      widget.categoryID,
      1,
      catController.type,
      false,
    );

    const double triggerOffset = 100.0; // Trigger API when 100px left to scroll

    scrollController.addListener(() {
      if (_blockApiAfterTabSwitch) return;

      final position = scrollController.position;
      if ((position.maxScrollExtent - position.pixels) <= triggerOffset &&
          catController.categoryItemList != null &&
          !catController.isLoading) {
        int pageSize = (catController.pageSize! / 10).ceil();
        if (catController.offset < pageSize) {
          if (kDebugMode) print('triggering item list API');
          catController.showBottomLoader();
          catController.getCategoryItemList(
            catController.subCategoryIndex == 0
                ? widget.categoryID
                : catController
                    .subCategoryList![catController.subCategoryIndex].id
                    .toString(),
            catController.offset + 1,
            catController.type,
            false,
          );
        }
      }
    });

    storeScrollController.addListener(() {
      if (_blockApiAfterTabSwitch) return;

      final position = storeScrollController.position;
      if ((position.maxScrollExtent - position.pixels) <= triggerOffset &&
          catController.categoryStoreList != null &&
          !catController.isLoading) {
        int pageSize = (catController.restPageSize! / 10).ceil();
        if (catController.offset < pageSize) {
          if (kDebugMode) print('triggering store list API');
          catController.showBottomLoader();
          catController.getCategoryStoreList(
            catController.subCategoryIndex == 0
                ? widget.categoryID
                : catController
                    .subCategoryList![catController.subCategoryIndex].id
                    .toString(),
            catController.offset + 1,
            catController.type,
            false,
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // zaruri hai jab mixin use karte ho

    return GetBuilder<CategoryController>(builder: (catController) {
      List<Item>? item;
      List<Store>? stores;
      if (catController.isSearching
          ? catController.searchItemList != null
          : catController.categoryItemList != null) {
        item = [];
        if (catController.isSearching) {
          item.addAll(catController.searchItemList!);
        } else {
          item.addAll(catController.categoryItemList!);
        }
      }
      if (catController.isSearching
          ? catController.searchStoreList != null
          : catController.categoryStoreList != null) {
        stores = [];
        if (catController.isSearching) {
          stores.addAll(catController.searchStoreList!);
        } else {
          stores.addAll(catController.categoryStoreList!);
        }
      }

      return PopScope(
        canPop: true,
        onPopInvokedWithResult: (didPop, result) async {
          if (catController.isSearching) {
            catController.toggleSearch();
          } else {
            return;
          }
        },
        child: Scaffold(
          appBar: (ResponsiveHelper.isDesktop(context)
              ? WebMenuBar(
                  lang: longitude,
                  num: "1",
                  token: '${prefs?.getString(AppConstants.token)}',
                  zones: zoness,
                  lat: latitude,
                  address: prefs?.getString('name') ?? '',
                )
              : AppBar(
                  backgroundColor: Theme.of(context).cardColor,
                  surfaceTintColor: Theme.of(context).cardColor,
                  shadowColor: Theme.of(context).disabledColor.withOpacity(0.5),
                  elevation: 2,
                  title: catController.isSearching
                      ? SizedBox(
                          height: 45,
                          child: TextField(
                              autofocus: true,
                              textInputAction: TextInputAction.search,
                              decoration: InputDecoration(
                                hintText: 'Search...',
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(
                                      Dimensions.radiusDefault),
                                  borderSide: BorderSide(
                                      color: Theme.of(context).disabledColor),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(
                                      Dimensions.radiusDefault),
                                  borderSide: BorderSide(
                                      color: Theme.of(context).disabledColor),
                                ),
                                suffixIcon: IconButton(
                                  onPressed: () => catController.toggleSearch(),
                                  icon: Icon(
                                    catController.isSearching
                                        ? Icons.close_sharp
                                        : Icons.search,
                                    color: Theme.of(context).disabledColor,
                                  ),
                                ),
                              ),
                              style: robotoRegular.copyWith(
                                  fontSize: Dimensions.fontSizeLarge),
                              onSubmitted: (String query) {
                                catController.searchData(
                                  query,
                                  catController.subCategoryIndex == 0
                                      ? widget.categoryID
                                      : catController
                                          .subCategoryList![
                                              catController.subCategoryIndex]
                                          .id
                                          .toString(),
                                  catController.type,
                                );
                              }),
                        )
                      : Text(widget.categoryName,
                          style: robotoRegular.copyWith(
                            fontSize: Dimensions.fontSizeLarge,
                            color: Theme.of(context).textTheme.bodyLarge!.color,
                          )),
                  centerTitle: false,
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back_ios),
                    color: Theme.of(context).textTheme.bodyLarge!.color,
                    onPressed: () {
                      if (catController.isSearching) {
                        catController.toggleSearch();
                      } else {
                        Get.back();
                      }
                    },
                  ),
                  actions: [
                    !catController.isSearching
                        ? IconButton(
                            onPressed: () => catController.toggleSearch(),
                            icon: Icon(
                              catController.isSearching
                                  ? Icons.close_sharp
                                  : Icons.search,
                              color:
                                  Theme.of(context).textTheme.bodyLarge!.color,
                            ),
                          )
                        : const SizedBox(),
                    IconButton(
                      onPressed: () => Get.toNamed(RouteHelper.getCartRoute()),
                      icon: CartWidget(
                          color: Theme.of(context).textTheme.bodyLarge!.color,
                          size: 25),
                    ),
                    VegFilterWidget(
                        type: catController.type,
                        fromAppBar: true,
                        onSelected: (String type) {
                          if (catController.isSearching) {
                            catController.searchData(
                              catController.subCategoryIndex == 0
                                  ? widget.categoryID
                                  : catController
                                      .subCategoryList![
                                          catController.subCategoryIndex]
                                      .id
                                      .toString(),
                              '1',
                              type,
                            );
                          } else {
                            if (catController.isStore) {
                              catController.getCategoryStoreList(
                                catController.subCategoryIndex == 0
                                    ? widget.categoryID
                                    : catController
                                        .subCategoryList![
                                            catController.subCategoryIndex]
                                        .id
                                        .toString(),
                                1,
                                type,
                                true,
                              );
                            } else {
                              catController.getCategoryItemList(
                                catController.subCategoryIndex == 0
                                    ? widget.categoryID
                                    : catController
                                        .subCategoryList![
                                            catController.subCategoryIndex]
                                        .id
                                        .toString(),
                                1,
                                type,
                                true,
                              );
                            }
                          }
                        }),
                    const SizedBox(width: Dimensions.paddingSizeSmall),
                  ],
                )),
          endDrawer: const MenuDrawer(),
          endDrawerEnableOpenDragGesture: false,
          body: ResponsiveHelper.isDesktop(context)
              ? SingleChildScrollView(
                  child: FooterView(
                    child: Center(
                        child: SizedBox(
                      width: Dimensions.webMaxWidth,
                      child: Column(children: [
                        (catController.subCategoryList != null &&
                                !catController.isSearching)
                            ? Center(
                                child: Container(
                                height: 40,
                                width: Dimensions.webMaxWidth,
                                color: Theme.of(context).cardColor,
                                padding: const EdgeInsets.symmetric(
                                    vertical: Dimensions.paddingSizeExtraSmall),
                                child: ListView.builder(
                                  key: scaffoldKey,
                                  scrollDirection: Axis.horizontal,
                                  itemCount:
                                      catController.subCategoryList!.length,
                                  padding: const EdgeInsets.only(
                                      left: Dimensions.paddingSizeSmall),
                                  physics: const BouncingScrollPhysics(),
                                  itemBuilder: (context, index) {
                                    return InkWell(
                                      onTap: () =>
                                          catController.setSubCategoryIndex(
                                              index, widget.categoryID),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal:
                                                Dimensions.paddingSizeSmall,
                                            vertical: Dimensions
                                                .paddingSizeExtraSmall),
                                        margin: const EdgeInsets.only(
                                            right: Dimensions.paddingSizeSmall),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                              Dimensions.radiusSmall),
                                          color: index ==
                                                  catController.subCategoryIndex
                                              ? Theme.of(context)
                                                  .primaryColor
                                                  .withOpacity(0.1)
                                              : Colors.transparent,
                                        ),
                                        child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                catController
                                                    .subCategoryList![index]
                                                    .name!,
                                                style: index ==
                                                        catController
                                                            .subCategoryIndex
                                                    ? robotoMedium.copyWith(
                                                        fontSize: Dimensions
                                                            .fontSizeSmall,
                                                        color: Theme.of(context)
                                                            .primaryColor)
                                                    : robotoRegular.copyWith(
                                                        fontSize: Dimensions
                                                            .fontSizeSmall),
                                              ),
                                            ]),
                                      ),
                                    );
                                  },
                                ),
                              ))
                            : const SizedBox(),
                        Center(
                            child: Container(
                          width: Dimensions.webMaxWidth,
                          color: Theme.of(context).cardColor,
                          child: TabBar(
                            controller: _tabController,
                            indicatorColor: Theme.of(context).primaryColor,
                            indicatorWeight: 3,
                            labelColor: Theme.of(context).primaryColor,
                            unselectedLabelColor:
                                Theme.of(context).disabledColor,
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
                        )),
                        SizedBox(
                          height: 600,
                          child: NotificationListener(
                            onNotification: (dynamic scrollNotification) {
                              if (scrollNotification is ScrollEndNotification) {
                                if ((_tabController!.index == 1 &&
                                        !catController.isStore) ||
                                    _tabController!.index == 0 &&
                                        catController.isStore) {
                                  catController.setRestaurant(
                                      _tabController!.index == 1);
                                  if (catController.isSearching) {
                                    catController.searchData(
                                      catController.searchText,
                                      catController.subCategoryIndex == 0
                                          ? widget.categoryID
                                          : catController
                                              .subCategoryList![catController
                                                  .subCategoryIndex]
                                              .id
                                              .toString(),
                                      catController.type,
                                    );
                                  } else {
                                    if (_tabController!.index == 1) {
                                      catController.getCategoryStoreList(
                                        catController.subCategoryIndex == 0
                                            ? widget.categoryID
                                            : catController
                                                .subCategoryList![catController
                                                    .subCategoryIndex]
                                                .id
                                                .toString(),
                                        1,
                                        catController.type,
                                        false,
                                      );
                                    } else {
                                      catController.getCategoryItemList(
                                        catController.subCategoryIndex == 0
                                            ? widget.categoryID
                                            : catController
                                                .subCategoryList![catController
                                                    .subCategoryIndex]
                                                .id
                                                .toString(),
                                        1,
                                        catController.type,
                                        false,
                                      );
                                    }
                                  }
                                }
                              }
                              return false;
                            },
                            child: TabBarView(
                              controller: _tabController,
                              children: [
                                SingleChildScrollView(
                                  controller: scrollController,
                                  child: ItemsView(
                                    isStore: false,
                                    items: item,
                                    stores: null,
                                    noDataText: 'no_category_item_found'.tr,
                                  ),
                                ),
                                SingleChildScrollView(
                                  controller: storeScrollController,
                                  child: ItemsView(
                                    isStore: true,
                                    items: null,
                                    stores: stores,
                                    noDataText: Get.find<SplashController>()
                                            .configModel!
                                            .moduleConfig!
                                            .module!
                                            .showRestaurantText!
                                        ? 'no_category_restaurant_found'.tr
                                        : 'no_category_store_found'.tr,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        catController.isLoading
                            ? Center(
                                child: Padding(
                                padding: const EdgeInsets.all(
                                    Dimensions.paddingSizeSmall),
                                child: CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        Theme.of(context).primaryColor)),
                              ))
                            : const SizedBox(),
                      ]),
                    )),
                  ),
                )
              : SizedBox(
                  width: Dimensions.webMaxWidth,
                  child: Column(children: [
                    const SizedBox(height: 10),
                    (catController.subCategoryList != null &&
                            !catController.isSearching)
                        ? Center(
                            child: Container(
                            height: 40,
                            width: Dimensions.webMaxWidth,
                            color: Theme.of(context).cardColor,
                            padding: const EdgeInsets.symmetric(
                                vertical: Dimensions.paddingSizeExtraSmall),
                            child: ListView.builder(
                              key: scaffoldKey,
                              scrollDirection: Axis.horizontal,
                              itemCount: catController.subCategoryList!.length,
                              padding: const EdgeInsets.only(
                                  left: Dimensions.paddingSizeSmall),
                              physics: const BouncingScrollPhysics(),
                              itemBuilder: (context, index) {
                                return InkWell(
                                  onTap: () =>
                                      catController.setSubCategoryIndex(
                                          index, widget.categoryID),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: Dimensions.paddingSizeSmall,
                                        vertical:
                                            Dimensions.paddingSizeExtraSmall),
                                    margin: const EdgeInsets.only(
                                        right: Dimensions.paddingSizeSmall),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(
                                          Dimensions.radiusSmall),
                                      color: index ==
                                              catController.subCategoryIndex
                                          ? Theme.of(context)
                                              .primaryColor
                                              .withOpacity(0.1)
                                          : Colors.transparent,
                                    ),
                                    child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            catController
                                                .subCategoryList![index].name!,
                                            style: index ==
                                                    catController
                                                        .subCategoryIndex
                                                ? robotoMedium.copyWith(
                                                    fontSize: Dimensions
                                                        .fontSizeSmall,
                                                    color: Theme.of(context)
                                                        .primaryColor)
                                                : robotoRegular.copyWith(
                                                    fontSize: Dimensions
                                                        .fontSizeSmall),
                                          ),
                                        ]),
                                  ),
                                );
                              },
                            ),
                          ))
                        : const SizedBox(),
                    Center(
                        child: Container(
                      width: Dimensions.webMaxWidth,
                      color: Theme.of(context).cardColor,
                      child: TabBar(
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
                    )),
                    Expanded(
                        child: NotificationListener(
                      onNotification: (dynamic scrollNotification) {
                        if (scrollNotification is ScrollEndNotification) {
                          if (_blockApiAfterTabSwitch) return false;

                          if ((_tabController!.index == 1 &&
                                  !catController.isStore) ||
                              _tabController!.index == 0 &&
                                  catController.isStore) {
                            catController
                                .setRestaurant(_tabController!.index == 1);
                            if (catController.isSearching) {
                              catController.searchData(
                                catController.searchText,
                                catController.subCategoryIndex == 0
                                    ? widget.categoryID
                                    : catController
                                        .subCategoryList![
                                            catController.subCategoryIndex]
                                        .id
                                        .toString(),
                                catController.type,
                              );
                            } else {
                              if (_tabController!.index == 1) {
                                catController.getCategoryStoreList(
                                  catController.subCategoryIndex == 0
                                      ? widget.categoryID
                                      : catController
                                          .subCategoryList![
                                              catController.subCategoryIndex]
                                          .id
                                          .toString(),
                                  1,
                                  catController.type,
                                  false,
                                );
                              } else {
                                catController.getCategoryItemList(
                                  catController.subCategoryIndex == 0
                                      ? widget.categoryID
                                      : catController
                                          .subCategoryList![
                                              catController.subCategoryIndex]
                                          .id
                                          .toString(),
                                  1,
                                  catController.type,
                                  false,
                                );
                              }
                            }
                          }
                        }
                        return false;
                      },
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          SingleChildScrollView(
                            controller: scrollController,
                            child: ItemsView(
                              isStore: false,
                              items: item,
                              stores: null,
                              noDataText: 'no_category_item_found'.tr,
                            ),
                          ),
                          SingleChildScrollView(
                            controller: storeScrollController,
                            child: ItemsView(
                              isStore: true,
                              items: null,
                              stores: stores,
                              noDataText: Get.find<SplashController>()
                                      .configModel!
                                      .moduleConfig!
                                      .module!
                                      .showRestaurantText!
                                  ? 'no_category_restaurant_found'.tr
                                  : 'no_category_store_found'.tr,
                            ),
                          ),
                        ],
                      ),
                    )),
                    catController.isLoading
                        ? Center(
                            child: Padding(
                            padding: const EdgeInsets.all(30),
                            child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                    Theme.of(context).primaryColor)),
                          ))
                        : const SizedBox(),
                  ]),
                ),
        ),
      );
    });
  }
}
