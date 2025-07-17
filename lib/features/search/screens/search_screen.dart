import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/common/controllers/theme_controller.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_asset_image_widget.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_ink_well.dart';
import 'package:zapitly_store_at_door/features/cart/controllers/cart_controller.dart';
import 'package:zapitly_store_at_door/features/item/controllers/item_controller.dart';
import 'package:zapitly_store_at_door/features/search/controllers/search_controller.dart'
    as search;
import 'package:zapitly_store_at_door/features/splash/controllers/splash_controller.dart';
import 'package:zapitly_store_at_door/helper/auth_helper.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/util/styles.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_image.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_snackbar.dart';
import 'package:zapitly_store_at_door/common/widgets/footer_view.dart';
import 'package:zapitly_store_at_door/common/widgets/menu_drawer.dart';
import 'package:zapitly_store_at_door/common/widgets/web_menu_bar.dart';
import 'package:zapitly_store_at_door/features/search/widgets/filter_widget.dart';
import 'package:zapitly_store_at_door/features/search/widgets/search_field_widget.dart';
import 'package:zapitly_store_at_door/features/search/widgets/search_result_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zapitly_store_at_door/features/store/widgets/bottom_cart_widget.dart';

class SearchScreen extends StatefulWidget {
  final String? queryText;
  var storename;
  var usenewapi;
  var storeid;
  SearchScreen(
      {super.key,
      required this.queryText,
      this.storename,
      this.usenewapi,
      this.storeid});

  @override
  SearchScreenState createState() => SearchScreenState();
}

class SearchScreenState extends State<SearchScreen>
    with TickerProviderStateMixin {
  TabController? _tabController;

  final TextEditingController _searchController = TextEditingController();
  late bool _isLoggedIn;

  List<String> _itemsAndStors = <String>[];
  bool _showSuggestion = false;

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
  var zoness;
  void fetchlatlong() async {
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
    zoness = prefs?.getString('zoneid');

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
    log("the store is the check kr store ka name ${widget.storename} ${widget.usenewapi} ${widget.storeid}");
    fetchLatLng();
    fetchlatlong();

    _tabController = TabController(length: 2, initialIndex: 0, vsync: this);
    _isLoggedIn = AuthHelper.isLoggedIn();
    Get.find<search.SearchController>().setSearchMode(true, canUpdate: false);
    Get.find<search.SearchController>().getPopularCategories();
    if (_isLoggedIn) {
      Get.find<search.SearchController>().getSuggestedItems();
    }
    Get.find<search.SearchController>().getHistoryList();
    if (widget.queryText!.isNotEmpty) {
      _actionSearch(true, widget.queryText, true);
    }
  }

  bool loader = false;
  Future<void> _searchSuggestions(String query,
      {String? usenew, storeid}) async {
    _itemsAndStors = [];
    if (query == '') {
      _showSuggestion = false;
      _itemsAndStors = [];
    } else {
      _showSuggestion = true;
      _itemsAndStors = await Get.find<search.SearchController>()
          .getSearchSuggestions(query,
              usenewapi: '${widget.usenewapi}', storeid: '${widget.storeid}');
      if (_itemsAndStors.isEmpty) {
        loader = true;
        setState(() {});
      } else {
        loader = false;
        setState(() {});
      }
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) async {
        if (Get.find<search.SearchController>().isSearchMode) {
          return;
        } else {
          Get.find<search.SearchController>().setSearchMode(true);
        }
      },
      child: Scaffold(
          // backgroundColor: Colors.red,
          appBar: ResponsiveHelper.isDesktop(context)
              ? WebMenuBar(
                  lang: longitude,
                  lat: latitude,
                  num: "1",
                  store: widget.storename,
                  token: '${prefs?.getString(AppConstants.token)}',
                  zones: zoness,
                  address: prefs?.getString('name') ?? '',
                )
              : null,
          endDrawer: const MenuDrawer(),
          endDrawerEnableOpenDragGesture: false,
          body: SafeArea(
              child: Padding(
            padding: ResponsiveHelper.isDesktop(context)
                ? EdgeInsets.zero
                : const EdgeInsets.symmetric(
                    vertical: Dimensions.paddingSizeSmall),
            child: GetBuilder<search.SearchController>(
                builder: (searchController) {
              if (!GetPlatform.isWeb) {
                _searchController.text = searchController.searchText!;
              }
              return Column(children: [
                ResponsiveHelper.isDesktop(context)
                    ? Container(
                        width: double.infinity,
                        color: Theme.of(context).primaryColor.withOpacity(0.10),
                        child: SizedBox(
                          width: Dimensions.webMaxWidth,
                          child: Column(
                            children: [
                              const SizedBox(
                                  height: Dimensions.paddingSizeDefault),
                              SizedBox(
                                width: Dimensions.webMaxWidth,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: IconButton(
                                        icon: const Icon(Icons.arrow_back),
                                        onPressed: () {
                                          Navigator.pop(context);
                                        },
                                      ),
                                    ),
                                    Center(
                                      child: Text(
                                        'search_items_and_stores'.tr,
                                        style: robotoMedium,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(
                                  height: Dimensions.paddingSizeDefault),
                              SizedBox(
                                  width: Dimensions.webMaxWidth,
                                  child: GetBuilder<search.SearchController>(
                                      builder: (searchController) {
                                    return SearchFieldWidget(
                                      controller: _searchController,
                                      radius: 10,
                                      hint: Get.find<SplashController>()
                                              .configModel!
                                              .moduleConfig!
                                              .module!
                                              .showRestaurantText!
                                          ? 'search_food_or_restaurant'.tr
                                          : 'search_item_or_store'.tr,
                                      suffixIcon: searchController
                                              .searchHomeText!.isNotEmpty
                                          ? Icons.cancel
                                          : CupertinoIcons.search,
                                      iconColor:
                                          Theme.of(context).disabledColor,
                                      filledColor: Colors.white,
                                      // Theme.of(context).colorScheme.surface,
                                      onChanged: (text) {
                                        _searchSuggestions(text);
                                        searchController.setSearchText(text);
                                      },
                                      iconPressed: () {
                                        if (searchController
                                            .searchHomeText!.isNotEmpty) {
                                          _searchController.text = '';
                                          _showSuggestion = false;
                                          searchController.setSearchMode(true);
                                          searchController
                                              .clearSearchHomeText();
                                        } else {
                                          log("ahirsss");
                                          searchData(
                                              storeid:
                                                  widget.storeid.toString());
                                        }
                                      },
                                      onSubmit: (text) {
                                        _showSuggestion = false;
                                        setState(() {});
                                        // return searchData();
                                        return _actionSearch(
                                            true,
                                            _searchController.text.trim(),
                                            false);
                                      },
                                      // onSubmit: (text) => searchData(),
                                    );
                                  })),
                              const SizedBox(
                                  height: Dimensions.paddingSizeDefault),
                              !searchController.isSearchMode
                                  ? Center(
                                      child: SizedBox(
                                          width: Dimensions.webMaxWidth,
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Container(
                                                width: 200,
                                                color: Colors.transparent,
                                                child: TabBar(
                                                  tabAlignment:
                                                      TabAlignment.start,
                                                  controller: _tabController,
                                                  indicatorColor:
                                                      Theme.of(context)
                                                          .primaryColor,
                                                  indicatorWeight: 3,
                                                  labelColor: Theme.of(context)
                                                      .primaryColor,
                                                  unselectedLabelColor:
                                                      Theme.of(context)
                                                          .disabledColor,
                                                  unselectedLabelStyle:
                                                      robotoRegular.copyWith(
                                                          color: Theme.of(
                                                                  context)
                                                              .disabledColor,
                                                          fontSize: Dimensions
                                                              .fontSizeSmall),
                                                  labelStyle:
                                                      robotoBold.copyWith(
                                                          fontSize: Dimensions
                                                              .fontSizeSmall,
                                                          color: Theme.of(
                                                                  context)
                                                              .primaryColor),
                                                  labelPadding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: Dimensions
                                                          .radiusDefault,
                                                      vertical: 0),
                                                  isScrollable: true,
                                                  indicatorSize:
                                                      TabBarIndicatorSize.tab,
                                                  tabs: [
                                                    Tab(text: 'item'.tr),
                                                    Tab(
                                                        text: Get.find<
                                                                    SplashController>()
                                                                .configModel!
                                                                .moduleConfig!
                                                                .module!
                                                                .showRestaurantText!
                                                            ? 'restaurants'.tr
                                                            : 'stores'.tr),
                                                  ],
                                                ),
                                              ),
                                              InkWell(
                                                  onTap: () {
                                                    _actionSearch(
                                                        false,
                                                        _searchController.text
                                                            .trim(),
                                                        false);
                                                  },
                                                  child: Image.asset(
                                                      Images.filter,
                                                      height: 28,
                                                      width: 28))
                                            ],
                                          )),
                                    )
                                  : const SizedBox(),
                            ],
                          ),
                        ),
                      )
                    : const SizedBox(),
                widget.queryText!.isNotEmpty
                    ? const SizedBox()
                    : Center(
                        child: ResponsiveHelper.isDesktop(context)
                            ? const SizedBox()
                            : Container(
                                width: Dimensions.webMaxWidth,
                                decoration: BoxDecoration(
                                    color: Get.find<ThemeController>().darkTheme
                                        ? Colors.black12
                                        : Theme.of(context).cardColor,
                                    boxShadow:
                                        Get.find<ThemeController>().darkTheme
                                            ? null
                                            : [
                                                BoxShadow(
                                                    color: Theme.of(context)
                                                        .disabledColor
                                                        .withOpacity(0.2),
                                                    blurRadius: 3,
                                                    offset: const Offset(0, 5))
                                              ]),
                                padding: const EdgeInsets.only(bottom: 5),
                                child: Row(children: [
                                  IconButton(
                                    onPressed: () {
                                      if (searchController.isSearchMode) {
                                        Get.back();
                                      } else {
                                        _showSuggestion = false;
                                        searchController.setSearchMode(true);
                                        searchController.setStore(false);
                                        setState(() {});
                                      }
                                    },
                                    icon: const Icon(Icons.arrow_back_ios_new),
                                  ),
                                  Expanded(
                                      child: Container(
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                          color:
                                              Theme.of(context).disabledColor),
                                      borderRadius: BorderRadius.circular(50),
                                    ),
                                    child: SearchFieldWidget(
                                      controller: _searchController,
                                      radius: 50,
                                      filledColor: Theme.of(context)
                                          .disabledColor
                                          .withOpacity(0.1),
                                      hint: Get.find<SplashController>()
                                              .configModel!
                                              .moduleConfig!
                                              .module!
                                              .showRestaurantText!
                                          ? 'search_food_or_restaurant'.tr
                                          : 'search_item_or_store'.tr,
                                      suffixIcon:
                                          _searchController.text.isNotEmpty
                                              ? Icons.clear
                                              : null,
                                      prefixIcon: CupertinoIcons.search,
                                      iconPressed: () {
                                        _showSuggestion = false;
                                        searchController.setSearchMode(true);
                                        searchController.setStore(false);
                                        if (GetPlatform.isWeb) {
                                          _searchController.text = '';
                                        }
                                        setState(() {});
                                      },
                                      onChanged: (text) {
                                        // if (text.toString().length > 3 &&
                                        //     text.toString().isNotEmpty) {
                                        //   log("the api funcation");
                                        // ✅ Har 3 words pe function call hoga
                                        searchController.setSearchText(text);
                                        _searchSuggestions(text);
                                        // }
                                      },
                                      onSubmit: (text) {
                                        _showSuggestion = false;
                                        setState(() {});
                                        // return searchData();
                                        return _actionSearch(
                                            true,
                                            _searchController.text.trim(),
                                            false);
                                      },
                                    ),
                                  )),
                                  const SizedBox(
                                      width: Dimensions.paddingSizeSmall),
                                ]))),
                Expanded(
                  child: searchController.isSearchMode
                      ? _showSuggestion
                          ? showSuggestions(
                              context,
                              searchController,
                              _itemsAndStors,
                            )
                          : SingleChildScrollView(
                              padding: ResponsiveHelper.isDesktop(context)
                                  ? EdgeInsets.zero
                                  : const EdgeInsets.symmetric(
                                      horizontal: Dimensions.paddingSizeSmall),
                              child: FooterView(
                                child: SizedBox(
                                    width: Dimensions.webMaxWidth,
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          searchController
                                                  .historyList.isNotEmpty
                                              ? Padding(
                                                  padding: const EdgeInsets
                                                      .only(
                                                      top: Dimensions
                                                          .paddingSizeSmall),
                                                  child: Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Text(
                                                            ResponsiveHelper
                                                                    .isDesktop(
                                                                        context)
                                                                ? 'recent_searches'
                                                                    .tr
                                                                : 'your_last_search'
                                                                    .tr,
                                                            style: robotoMedium
                                                                .copyWith(
                                                                    fontSize:
                                                                        Dimensions
                                                                            .fontSizeLarge)),
                                                        InkWell(
                                                          onTap: () =>
                                                              searchController
                                                                  .clearSearchHistory(),
                                                          child: Padding(
                                                            padding: const EdgeInsets
                                                                .symmetric(
                                                                vertical: Dimensions
                                                                    .paddingSizeSmall,
                                                                horizontal: 4),
                                                            child: Text(
                                                                'clear_all'.tr,
                                                                style:
                                                                    robotoRegular
                                                                        .copyWith(
                                                                  fontSize:
                                                                      Dimensions
                                                                          .fontSizeDefault,
                                                                  color: Colors
                                                                      .red,
                                                                )),
                                                          ),
                                                        ),
                                                      ]),
                                                )
                                              : const SizedBox(),
                                          SizedBox(
                                            height: ResponsiveHelper.isDesktop(
                                                    context)
                                                ? 36
                                                : null,
                                            child: ListView.builder(
                                              itemCount: searchController
                                                          .historyList.length >
                                                      10
                                                  ? 10
                                                  : searchController
                                                      .historyList.length,
                                              physics:
                                                  const NeverScrollableScrollPhysics(),
                                              scrollDirection:
                                                  ResponsiveHelper.isDesktop(
                                                          context)
                                                      ? Axis.horizontal
                                                      : Axis.vertical,
                                              shrinkWrap: true,
                                              itemBuilder: (context, index) {
                                                return ResponsiveHelper
                                                        .isDesktop(context)
                                                    ? Container(
                                                        margin: const EdgeInsets
                                                            .only(
                                                            right: Dimensions
                                                                .paddingSizeSmall),
                                                        padding: const EdgeInsets
                                                            .symmetric(
                                                            horizontal: Dimensions
                                                                .paddingSizeDefault),
                                                        decoration:
                                                            BoxDecoration(
                                                          color:
                                                              Theme.of(context)
                                                                  .primaryColor
                                                                  .withOpacity(
                                                                      0.10),
                                                          border: Border.all(
                                                              color: Theme.of(
                                                                      context)
                                                                  .primaryColor),
                                                          borderRadius: BorderRadius
                                                              .circular(Dimensions
                                                                  .radiusDefault),
                                                        ),
                                                        child: InkWell(
                                                          onTap: () {
                                                            _searchController
                                                                    .text =
                                                                searchController
                                                                        .historyList[
                                                                    index];
                                                            // searchController.setSearchText(searchController.historyList[index]);
                                                            searchController.searchData(
                                                                storeid: widget
                                                                    .storeid
                                                                    .toString(),
                                                                searchController
                                                                        .historyList[
                                                                    index],
                                                                false);
                                                          },
                                                          child: Row(
                                                            children: [
                                                              Text(
                                                                  searchController
                                                                          .historyList[
                                                                      index],
                                                                  style: robotoRegular.copyWith(
                                                                      fontSize:
                                                                          Dimensions
                                                                              .fontSizeExtraSmall,
                                                                      color: Theme.of(
                                                                              context)
                                                                          .primaryColor),
                                                                  maxLines: 1,
                                                                  overflow:
                                                                      TextOverflow
                                                                          .ellipsis),
                                                              const SizedBox(
                                                                  width: Dimensions
                                                                      .paddingSizeSmall),
                                                              InkWell(
                                                                onTap: () =>
                                                                    searchController
                                                                        .removeHistory(
                                                                            index),
                                                                child: Padding(
                                                                  padding: const EdgeInsets
                                                                      .symmetric(
                                                                      vertical:
                                                                          Dimensions
                                                                              .paddingSizeExtraSmall),
                                                                  child: Icon(
                                                                      Icons
                                                                          .close,
                                                                      color: Theme.of(
                                                                              context)
                                                                          .primaryColor,
                                                                      size: 16),
                                                                ),
                                                              )
                                                            ],
                                                          ),
                                                        ),
                                                      )
                                                    : InkWell(
                                                        onTap: () => searchController
                                                            .searchData(
                                                                storeid: widget
                                                                    .storeid
                                                                    .toString(),
                                                                searchController
                                                                        .historyList[
                                                                    index],
                                                                false),
                                                        child: Row(children: [
                                                          Icon(
                                                              CupertinoIcons
                                                                  .search,
                                                              size: 18,
                                                              color: Theme.of(
                                                                      context)
                                                                  .disabledColor),
                                                          const SizedBox(
                                                              width: Dimensions
                                                                  .paddingSizeSmall),
                                                          Expanded(
                                                            child: Padding(
                                                              padding: const EdgeInsets
                                                                  .symmetric(
                                                                  vertical:
                                                                      Dimensions
                                                                          .paddingSizeSmall),
                                                              child: Text(
                                                                searchController
                                                                        .historyList[
                                                                    index],
                                                                style:
                                                                    robotoRegular,
                                                                maxLines: 1,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                              ),
                                                            ),
                                                          ),
                                                          InkWell(
                                                            onTap: () =>
                                                                searchController
                                                                    .removeHistory(
                                                                        index),
                                                            child: Padding(
                                                              padding: const EdgeInsets
                                                                  .symmetric(
                                                                  vertical:
                                                                      Dimensions
                                                                          .paddingSizeExtraSmall),
                                                              child: Icon(
                                                                  Icons.close,
                                                                  color: Theme.of(
                                                                          context)
                                                                      .disabledColor,
                                                                  size: 20),
                                                            ),
                                                          )
                                                        ]),
                                                      );
                                              },
                                            ),
                                          ),
                                          const SizedBox(
                                              height:
                                                  Dimensions.paddingSizeLarge),
                                          (_isLoggedIn &&
                                                  searchController
                                                          .suggestedItemList !=
                                                      null)
                                              ? Text(
                                                  'suggestions'.tr,
                                                  style: robotoMedium.copyWith(
                                                      fontSize: Dimensions
                                                          .fontSizeLarge),
                                                )
                                              : const SizedBox(),
                                          const SizedBox(
                                              height:
                                                  Dimensions.paddingSizeSmall),
                                          (_isLoggedIn &&
                                                  searchController
                                                          .suggestedItemList !=
                                                      null)
                                              ? searchController
                                                      .suggestedItemList!
                                                      .isNotEmpty
                                                  ? GridView.builder(
                                                      gridDelegate:
                                                          SliverGridDelegateWithFixedCrossAxisCount(
                                                        crossAxisCount:
                                                            ResponsiveHelper
                                                                    .isMobile(
                                                                        context)
                                                                ? 2
                                                                : 3,
                                                        childAspectRatio:
                                                            ResponsiveHelper
                                                                    .isMobile(
                                                                        context)
                                                                ? (1 / 0.4)
                                                                : (1.8 / 0.3),
                                                        mainAxisSpacing:
                                                            Dimensions
                                                                .paddingSizeSmall,
                                                        crossAxisSpacing:
                                                            Dimensions
                                                                .paddingSizeSmall,
                                                      ),
                                                      physics:
                                                          const NeverScrollableScrollPhysics(),
                                                      shrinkWrap: true,
                                                      itemCount: searchController
                                                          .suggestedItemList!
                                                          .length,
                                                      itemBuilder:
                                                          (context, index) {
                                                        return Container(
                                                          decoration: BoxDecoration(
                                                              color: Theme.of(
                                                                      context)
                                                                  .cardColor,
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                      Dimensions
                                                                          .radiusSmall),
                                                              boxShadow: [
                                                                BoxShadow(
                                                                    color: Theme.of(
                                                                            context)
                                                                        .disabledColor
                                                                        .withOpacity(
                                                                            0.1),
                                                                    blurRadius:
                                                                        10)
                                                              ]),
                                                          child: CustomInkWell(
                                                            onTap: () {
                                                              Get.find<
                                                                      ItemController>()
                                                                  .navigateToItemPage(
                                                                      searchController
                                                                              .suggestedItemList![
                                                                          index],
                                                                      context);
                                                            },
                                                            radius: Dimensions
                                                                .radiusDefault,
                                                            child:
                                                                Row(children: [
                                                              const SizedBox(
                                                                  width: Dimensions
                                                                      .paddingSizeSmall),
                                                              ClipRRect(
                                                                borderRadius:
                                                                    BorderRadius.circular(
                                                                        Dimensions
                                                                            .radiusSmall),
                                                                child:
                                                                    CustomImage(
                                                                  image:
                                                                      '${searchController.suggestedItemList![index].imageFullUrl}',
                                                                  width: 45,
                                                                  height: 45,
                                                                  fit: BoxFit
                                                                      .cover,
                                                                ),
                                                              ),
                                                              const SizedBox(
                                                                  width: Dimensions
                                                                      .paddingSizeSmall),
                                                              Expanded(
                                                                  child: Text(
                                                                searchController
                                                                    .suggestedItemList![
                                                                        index]
                                                                    .name!,
                                                                style: robotoMedium
                                                                    .copyWith(
                                                                        fontSize:
                                                                            Dimensions.fontSizeSmall),
                                                                maxLines: 2,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                              )),
                                                            ]),
                                                          ),
                                                        );
                                                      },
                                                    )
                                                  : Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              top: 10),
                                                      child: Text(
                                                          'no_suggestions_available'
                                                              .tr))
                                              : const SizedBox(),
                                          SizedBox(
                                              height: (_isLoggedIn &&
                                                      searchController
                                                              .suggestedItemList !=
                                                          null)
                                                  ? Dimensions.paddingSizeLarge
                                                  : 0),
                                          (searchController
                                                          .popularCategoryList !=
                                                      null &&
                                                  searchController
                                                      .popularCategoryList!
                                                      .isNotEmpty)
                                              ? Text(
                                                  'popular_categories'.tr,
                                                  style: robotoMedium.copyWith(
                                                      fontSize: Dimensions
                                                          .fontSizeLarge),
                                                )
                                              : const SizedBox(),
                                          const SizedBox(
                                              height:
                                                  Dimensions.paddingSizeSmall),
                                          searchController
                                                      .popularCategoryList !=
                                                  null
                                              ? searchController
                                                      .popularCategoryList!
                                                      .isNotEmpty
                                                  ? Wrap(
                                                      children: searchController
                                                          .popularCategoryList!
                                                          .map((category) {
                                                        return Padding(
                                                          padding: const EdgeInsets
                                                              .only(
                                                              right: Dimensions
                                                                  .paddingSizeSmall,
                                                              bottom: Dimensions
                                                                  .paddingSizeSmall),
                                                          child: CustomInkWell(
                                                            onTap: () {
                                                              _searchController
                                                                      .text =
                                                                  category.name ??
                                                                      '';
                                                              searchController.searchData(
                                                                  storeid: widget
                                                                      .storeid
                                                                      .toString(),
                                                                  category.name ??
                                                                      '',
                                                                  false);
                                                            },
                                                            radius: 50,
                                                            child: Container(
                                                              padding: const EdgeInsets
                                                                  .symmetric(
                                                                  horizontal:
                                                                      Dimensions
                                                                          .paddingSizeDefault,
                                                                  vertical:
                                                                      Dimensions
                                                                          .paddingSizeSmall),
                                                              decoration:
                                                                  BoxDecoration(
                                                                color: Theme.of(
                                                                        context)
                                                                    .disabledColor
                                                                    .withOpacity(
                                                                        0.2),
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            50),
                                                                border: Border.all(
                                                                    color: Theme.of(
                                                                            context)
                                                                        .disabledColor,
                                                                    width: 0.1),
                                                              ),
                                                              child: Text(
                                                                category!
                                                                        .name ??
                                                                    '',
                                                                style: robotoRegular.copyWith(
                                                                    color: Theme.of(
                                                                            context)
                                                                        .textTheme
                                                                        .bodyMedium!
                                                                        .color!),
                                                                maxLines: 1,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                              ),
                                                            ),
                                                          ),
                                                        );
                                                      }).toList(),
                                                    )
                                                  : const SizedBox()
                                              // Padding(
                                              //     padding:
                                              //         const EdgeInsets
                                              //             .only(top: 10),
                                              //     child: Text(
                                              //         'no_category_available'
                                              //             .tr))
                                              : const SizedBox(),
                                        ])),
                              ),
                            )
                      : Stack(
                          children: [
                            Positioned.fill(
                              child: SearchResultWidget(
                                storeid: widget.storeid,
                                searchText: _searchController.text.trim(),
                                tabController:
                                    ResponsiveHelper.isDesktop(context)
                                        ? _tabController
                                        : null,
                              ),
                            ),
                            if (_showSuggestion)
                              showSuggestions(
                                context,
                                searchController,
                                _itemsAndStors,
                              ),
                          ],
                        ),
                ),
              ]);
            }),
          )),
          bottomNavigationBar:
              GetBuilder<CartController>(builder: (cartController) {
            return cartController.cartList.isNotEmpty &&
                    !ResponsiveHelper.isDesktop(context)
                ? const BottomCartWidget()
                : const SizedBox();
          })),
    );
  }

  void searchData({var storeid}) {
    if (_searchController.text.trim().isEmpty) {
      log("check kr isko yeh chla kiya");
      showCustomSnackBar(Get.find<SplashController>()
              .configModel!
              .moduleConfig!
              .module!
              .showRestaurantText!
          ? 'search_food_or_restaurant'.tr
          : 'search_item_or_store'.tr);
    } else {
      log("check kr isko yeh chla kiya nhi nhi");

      _actionSearch(true, _searchController.text, true);
    }
  }

  void _actionSearch(bool isSubmit, String? queryText, bool fromHome) {
    if (Get.find<search.SearchController>().isSearchMode || isSubmit) {
      if (queryText!.isNotEmpty) {
        Get.find<search.SearchController>().searchData(queryText, fromHome,
            storeid: widget.storeid.toString());
      } else {
        showCustomSnackBar(Get.find<SplashController>()
                .configModel!
                .moduleConfig!
                .module!
                .showRestaurantText!
            ? 'search_food_or_restaurant'.tr
            : 'search_item_or_store'.tr);
      }
    } else {
      List<double?> prices = [];
      if (!Get.find<search.SearchController>().isStore) {
        for (var product in Get.find<search.SearchController>().allItemList!) {
          prices.add(product.price);
        }
        prices.sort();
      }
      double? maxValue = prices.isNotEmpty ? prices[prices.length - 1] : 1000;
      Get.dialog(FilterWidget(
          maxValue: maxValue,
          isStore: Get.find<search.SearchController>().isStore));
    }
  }

  Widget showSuggestions(
      BuildContext context,
      search.SearchController searchController,
      List<String> foodsAndRestaurants) {
    return SingleChildScrollView(
      child: Container(
        // height: 200,
        child: FooterView(
          child: Container(
            color: Colors.white,
            width: Dimensions.webMaxWidth,
            child: foodsAndRestaurants.isNotEmpty
                ? ListView.builder(
                    itemCount: foodsAndRestaurants.length,
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemBuilder: (context, index) {
                      return ListTile(
                        title: Text(foodsAndRestaurants[index]),
                        leading: Icon(CupertinoIcons.search,
                            color: Theme.of(context).disabledColor),
                        trailing: Icon(Icons.north_west,
                            color: Theme.of(context).disabledColor),
                        onTap: () async {
                          FocusScope.of(context).unfocus();
                          _showSuggestion = false;
                          setState(() {});
                          _searchController.text = foodsAndRestaurants[index];
                          _actionSearch(
                              true, _searchController.text.trim(), false);
                        },
                      );
                    },
                  )
                : Padding(
                    padding: EdgeInsets.only(top: context.height * 0.2),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        !loader
                            ? CircularProgressIndicator() // ✅ Jab tak data load ho raha hai
                            : Padding(
                                padding:
                                    EdgeInsets.only(top: context.height * 0.2),
                                child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const CustomAssetImageWidget(
                                          Images.emptyBox,
                                          height: 100,
                                          width: 100),
                                      const SizedBox(
                                          height: Dimensions.paddingSizeLarge),
                                      Text('no_suggestions_found'.tr,
                                          style: robotoMedium.copyWith(
                                              color:
                                                  Theme.of(context).hintColor)),
                                    ]),
                              ), // ✅ Jab data empty ho
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
