import 'dart:developer';

import 'package:expandable_bottom_sheet/expandable_bottom_sheet.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/common/widgets/cart_widget.dart';
import 'package:zapitly_store_at_door/features/cart/controllers/cart_controller.dart';
import 'package:zapitly_store_at_door/features/dashboard/screens/dashboard_screen.dart';
import 'package:zapitly_store_at_door/features/dashboard/widgets/bottom_nav_item_widget.dart';
import 'package:zapitly_store_at_door/features/dashboard/widgets/parcel_bottom_sheet_widget.dart';
import 'package:zapitly_store_at_door/features/home/screens/subscritpion_daily.dart';
import 'package:zapitly_store_at_door/features/item/controllers/item_controller.dart';
import 'package:zapitly_store_at_door/features/parcel/controllers/parcel_controller.dart';
import 'package:zapitly_store_at_door/features/splash/controllers/splash_controller.dart';
import 'package:zapitly_store_at_door/features/checkout/domain/models/place_order_body_model.dart';
import 'package:zapitly_store_at_door/features/cart/domain/models/cart_model.dart';
import 'package:zapitly_store_at_door/features/item/domain/models/item_model.dart';
import 'package:zapitly_store_at_door/helper/auth_helper.dart';
import 'package:zapitly_store_at_door/helper/price_converter.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/helper/route_helper.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/util/styles.dart';
import 'package:zapitly_store_at_door/common/widgets/cart_snackbar.dart';
import 'package:zapitly_store_at_door/common/widgets/confirmation_dialog.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_app_bar.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_button.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_snackbar.dart';
import 'package:zapitly_store_at_door/common/widgets/menu_drawer.dart';
import 'package:zapitly_store_at_door/features/checkout/screens/checkout_screen.dart';
import 'package:zapitly_store_at_door/features/item/widgets/details_app_bar_widget.dart';
import 'package:zapitly_store_at_door/features/item/widgets/details_web_view_widget.dart';
import 'package:zapitly_store_at_door/features/item/widgets/item_image_view_widget.dart';
import 'package:zapitly_store_at_door/features/item/widgets/item_title_view_widget.dart';

// cart controller check kr lena khi koi issue ho toh tumko 619 line mei
//  cartController
//         .isLoading
//     ? null
//
class ItemDetailsScreen extends StatefulWidget {
  final Item? item;
  final bool inStorePage;
  final bool? isCampaign;
  final String? name;
  const ItemDetailsScreen(
      {super.key,
      required this.item,
      this.name,
      required this.inStorePage,
      this.isCampaign});

  @override
  State<ItemDetailsScreen> createState() => _ItemDetailsScreenState();
}

class _ItemDetailsScreenState extends State<ItemDetailsScreen> {
  final Size size = Get.size;
  final GlobalKey<ScaffoldMessengerState> _globalKey = GlobalKey();
  final GlobalKey<DetailsAppBarWidgetState> _key = GlobalKey();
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

  bool? isParcel;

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

  void _setPage(int pageIndex) {
    setState(() {
      _pageController!.jumpToPage(pageIndex);
      _pageIndex = pageIndex;
    });
  }

  PageController? _pageController;
  int _pageIndex = 0;
  late List<Widget> _screens;
  final GlobalKey<ScaffoldMessengerState> _scaffoldKey = GlobalKey();
  final bool _canExit = GetPlatform.isWeb ? true : false;
  GlobalKey<ExpandableBottomSheetState> key = GlobalKey();
  String capitalize(String input) {
    if (input.isEmpty) return input;
    return input[0].toUpperCase() + input.substring(1);
  }

  bool ahirss = true;

  void ahirsvariable() {
    Future.delayed(const Duration(milliseconds: 1300), () {
      ahirss = false;
      setState(() {});
    });
  }

  @override
  void initState() {
    super.initState();

    isParcel = Get.find<SplashController>().module != null &&
        Get.find<SplashController>()
            .configModel!
            .moduleConfig!
            .module!
            .isParcel!;
    fetchLatLng();
    fetchLonglat();
    Get.find<ItemController>().getProductDetails(widget.item!);
    Get.find<ItemController>().setSelect(0, false);
    ahirsvariable();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.find<ItemController>().initializeInStockVariationIndex(widget.item!);
    });
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CartController>(builder: (cartController) {
      return GetBuilder<ItemController>(
        builder: (itemController) {
          int? stock = 0;
          CartModel? cartModel;
          OnlineCart? cart;
          double priceWithAddons = 0;
          int? cartId = cartController.getCartId(itemController.cartIndex);
          if (itemController.item != null &&
              itemController.variationIndex != null) {
            List<String> variationList = [];
            for (int index = 0;
                index < itemController.item!.choiceOptions!.length;
                index++) {
              variationList.add(itemController.item!.choiceOptions![index]
                  .options![itemController.variationIndex![index]]
                  .replaceAll(' ', ''));
            }
            String variationType = '';
            bool isFirst = true;
            for (var variation in variationList) {
              if (isFirst) {
                variationType = '$variationType$variation';
                isFirst = false;
              } else {
                variationType = '$variationType-$variation';
              }
            }

            double? price = itemController.item!.price;
            Variation? variation;
            stock = itemController.item!.stock ?? 0;
            for (Variation v in itemController.item!.variations!) {
              if (v.type == variationType) {
                price = v.price;
                variation = v;
                stock = v.stock;

                break;
              }
            }
            double? discount = 0.0;
            if (variation != null) {
              log("the discount isss $discount and the type is ");

              discount = 0.0;
            } else {
              discount = (itemController.item!.availableDateStarts != null ||
                      itemController.item!.storeDiscount == 0)
                  ? itemController.item!.discount
                  : itemController.item!.storeDiscount;
              log("the discount isss $discount and the type is");
            }

            String? discountType =
                (itemController.item!.availableDateStarts != null ||
                        itemController.item!.storeDiscount == 0)
                    ? itemController.item!.discountType
                    : 'percent';
            log("the discount isss $discount and the type is $discountType");
            double priceWithDiscount = PriceConverter.convertWithDiscount(
                price, discount, discountType)!;
            double priceWithQuantity = 0;
            List<Variation> variations = itemController.item?.variations ?? [];
            int qty = itemController.quantity ?? 0;
            if (variations.isEmpty) {
              // ✅ Jab variations nahi hain

              priceWithQuantity = priceWithDiscount * qty;
            } else {
              if (itemController.item!.unitType == 'kg' ||
                  itemController.item!.unitType == 'gm' ||
                  itemController.item!.unitType == 'ml' ||
                  itemController.item!.unitType == 'ltr') {
                List<Variation> variations =
                    itemController.item?.variations ?? [];
                int qty = itemController.quantity ?? 0;

                /// Convert all packs into grams (base unit)
                double getPackSizeInGram(String? type) {
                  if (type == null) return 0;
                  String cleaned = type.toLowerCase().trim();

                  if (cleaned.contains("kg")) {
                    return (double.tryParse(
                                cleaned.replaceAll("kg", "").trim()) ??
                            0) *
                        1000;
                  } else if (cleaned.contains("gm")) {
                    return double.tryParse(
                            cleaned.replaceAll("gm", "").trim()) ??
                        0;
                  } else if (cleaned.contains("ltr")) {
                    return (double.tryParse(
                                cleaned.replaceAll("ltr", "").trim()) ??
                            0) *
                        1000;
                  } else if (cleaned.contains("ml")) {
                    return double.tryParse(
                            cleaned.replaceAll("ml", "").trim()) ??
                        0;
                  }
                  return 0;
                }

                // Sort variations by grams (smallest → largest)
                variations.sort(
                  (a, b) => getPackSizeInGram(a.type)
                      .compareTo(getPackSizeInGram(b.type)),
                );

                // Selected pack size (in grams)
                double selectedPackSize = getPackSizeInGram(variationType);

                // Total ordered size in grams
                double totalSize = qty * selectedPackSize;

                priceWithQuantity = 0;

                if (totalSize == 0) {
                  priceWithQuantity = 0;
                } else {
                  // 1️⃣ Exact match check
                  Variation? exactMatch;
                  for (var pack in variations) {
                    double packSize = getPackSizeInGram(pack.type);
                    if ((packSize - totalSize).abs() < 0.001) {
                      exactMatch = pack;
                      break;
                    }
                  }

                  if (exactMatch != null) {
                    // Direct pack price
                    priceWithQuantity =
                        exactMatch.afterdiscountpackprize?.toDouble() ?? 0;
                  } else {
                    // 2️⃣ Best slab (largest pack <= totalSize)
                    Variation? bestSlab;
                    for (var pack in variations) {
                      double packSize = getPackSizeInGram(pack.type);
                      if (totalSize >= packSize) {
                        bestSlab = pack;
                      }
                    }

                    if (bestSlab != null) {
                      double packSize = getPackSizeInGram(bestSlab.type);
                      double packPrice =
                          bestSlab.afterdiscountpackprize?.toDouble() ?? 0;
                      double perGramRate = packPrice / packSize;

                      priceWithQuantity = totalSize * perGramRate;
                    } else {
                      // Agar smallest pack bhi bada hai → smallest pack rate se calc
                      var smallest = variations.first;
                      double packSize = getPackSizeInGram(smallest.type);
                      double packPrice =
                          smallest.afterdiscountpackprize?.toDouble() ?? 0;
                      double perGramRate = packPrice / packSize;

                      priceWithQuantity = totalSize * perGramRate;
                    }
                  }
                }

                log("✅ Final Price: ₹$priceWithQuantity");
              } else {
                log("the pack price is the $priceWithQuantity");

                priceWithQuantity = 0;
                int quantity = itemController.quantity ?? 0;
                List<Variation> variations =
                    itemController.item?.variations ?? [];

// Sort packs largest to smallest
                variations.sort((b, a) => (a.qty ?? 0).compareTo(b.qty ?? 0));

// Selected pack size from type
                int packSize = (variations
                        .firstWhere(
                          (v) => v.type == variationType,
                          orElse: () => Variation(),
                        )
                        .qty) ??
                    1;

// Total pieces to calculate price for
                int totalPieces = quantity * packSize;

// Check for exact match
                Variation? exactMatch = variations.firstWhere(
                  (v) => v.qty == totalPieces,
                  orElse: () => Variation(),
                );

                if (exactMatch.qty != null && exactMatch.qty != 0) {
                  priceWithQuantity =
                      exactMatch.afterdiscountpackprize?.toDouble() ?? 0;
                } else {
                  int remaining = totalPieces;

                  for (var pack in variations) {
                    int pQty = pack.qty ?? 0;
                    if (pQty <= 0) continue;

                    // Kitne full packs fit ho sakte hain
                    int packCount = remaining ~/ pQty;
                    if (packCount > 0) {
                      double packPrice =
                          pack.afterdiscountpackprize?.toDouble() ??
                              (pack.afterdiscountprice?.toDouble() ?? 0) * pQty;

                      priceWithQuantity += packCount * packPrice;
                      remaining -= packCount * pQty;

                      // Agar leftover bacha hai toh uska price isi pack ke per piece rate se
                      if (remaining > 0) {
                        double perPieceRate = packPrice / pQty;
                        priceWithQuantity += remaining * perPieceRate;
                        remaining = 0; // sab cover ho gaya
                      }
                    }

                    if (remaining == 0) break;
                  }
                }

                print("Total Price: ₹$priceWithQuantity");
              }
            }
            double addonsCost = 0;
            List<AddOn> addOnIdList = [];
            List<AddOns> addOnsList = [];
            for (int index = 0;
                index < itemController.item!.addOns!.length;
                index++) {
              if (itemController.addOnActiveList[index]) {
                addonsCost = addonsCost +
                    (itemController.item!.addOns![index].price! *
                        itemController.addOnQtyList[index]!);
                addOnIdList.add(AddOn(
                    id: itemController.item!.addOns![index].id,
                    quantity: itemController.addOnQtyList[index]));
                addOnsList.add(itemController.item!.addOns![index]);
              }
            }
            Variation manualVar = Variation(
              type: variationType,
              price: (priceWithQuantity / (itemController.quantity ?? 1)),
              stock: stock ?? 0,
              qty: itemController.quantity ?? 1,
              discount: 0,
              discountamount: 0,
              afterdiscountprice:
                  (priceWithQuantity / (itemController.quantity ?? 1)),
              packprice: (priceWithQuantity / (itemController.quantity ?? 1)),
              afterdiscountpackprize:
                  (priceWithQuantity / (itemController.quantity ?? 1)),
            );
            cartModel = CartModel(
                null,
                price,
                priceWithDiscount,
                variation != null ? [manualVar] : [],
                [],
                (price! -
                    PriceConverter.convertWithDiscount(
                        price, discount, discountType)!),
                itemController.quantity,
                addOnIdList,
                addOnsList,
                itemController.item!.availableDateStarts != null,
                stock,
                itemController.item,
                itemController.item?.quantityLimit);

            List<int?> listOfAddOnId =
                _getSelectedAddonIds(addOnIdList: addOnIdList);
            List<int?> listOfAddOnQty =
                _getSelectedAddonQtnList(addOnIdList: addOnIdList);
            // Variation manualVar = Variation(
            //   type: variationType,
            //   price: (priceWithQuantity / (itemController.quantity ?? 1)),
            //   stock: stock ?? 0,
            //   qty: itemController.quantity ?? 1,
            //   discount: 0,
            //   discountamount: 0,
            //   afterdiscountprice:
            //       (priceWithQuantity / (itemController.quantity ?? 1)),
            //   packprice: (priceWithQuantity / (itemController.quantity ?? 1)),
            //   afterdiscountpackprize:
            //       (priceWithQuantity / (itemController.quantity ?? 1)),
            // );
            cart = OnlineCart(
                cartId,
                widget.item!.id,
                null,
                (itemController.quantity ?? 0) > 0
                    ? (priceWithQuantity / (itemController.quantity ?? 1))
                        .toString()
                    : priceWithDiscount.toString(),
                '',
                // variation != null ? [variation] : [],
                variation != null ? [manualVar] : [],
                null,
                itemController.cartIndex != -1
                    ? cartController.cartList[itemController.cartIndex].quantity
                    : itemController.quantity,
                listOfAddOnId,
                addOnsList,
                listOfAddOnQty,
                'Item');
            priceWithAddons = priceWithQuantity +
                (Get.find<SplashController>()
                        .configModel!
                        .moduleConfig!
                        .module!
                        .addOn!
                    ? addonsCost
                    : 0);
          }

          return Scaffold(
              key: _globalKey,
              backgroundColor: Theme.of(context).cardColor,
              endDrawer: const MenuDrawer(),
              endDrawerEnableOpenDragGesture: false,
              appBar: ResponsiveHelper.isDesktop(context)
                  ? CustomAppBar(
                      lang: longitude,
                      lat: latitude,
                      num: "1",
                      store: widget.name,
                      address: prefs?.getString('name') ?? 'your_location',
                      title: '')
                  : DetailsAppBarWidget(key: _key),
              body: SafeArea(
                  child: (itemController.item != null)
                      ? ResponsiveHelper.isDesktop(context)
                          ? DetailsWebViewWidget(
                              cartModel: cartModel,
                              stock: stock,
                              priceWithAddOns: priceWithAddons,
                              cart: cart,
                            )
                          : Column(children: [
                              Expanded(
                                  child: SingleChildScrollView(
                                      padding: const EdgeInsets.all(
                                          Dimensions.paddingSizeSmall),
                                      physics: const BouncingScrollPhysics(),
                                      child: Center(
                                          child: SizedBox(
                                              width: Dimensions.webMaxWidth,
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  ItemImageViewWidget(
                                                      item: itemController.item,
                                                      isCampaign:
                                                          widget.isCampaign ??
                                                              false),
                                                  const SizedBox(height: 20),

                                                  Builder(builder: (context) {
                                                    return ItemTitleViewWidget(
                                                      item: itemController.item,
                                                      inStorePage:
                                                          widget.inStorePage,
                                                      isCampaign: itemController
                                                              .item!
                                                              .availableDateStarts !=
                                                          null,
                                                      inStock: (Get.find<
                                                                  SplashController>()
                                                              .configModel!
                                                              .moduleConfig!
                                                              .module!
                                                              .stock! &&
                                                          stock! <= 0),
                                                    );
                                                  }),
                                                  const Divider(
                                                      height: 20, thickness: 2),

                                                  // Variation
                                                  ListView.builder(
                                                    shrinkWrap: true,
                                                    itemCount: itemController
                                                        .item!
                                                        .choiceOptions!
                                                        .length,
                                                    physics:
                                                        const NeverScrollableScrollPhysics(),
                                                    itemBuilder:
                                                        (context, index) {
                                                      return Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Text(
                                                                itemController
                                                                    .item!
                                                                    .choiceOptions![
                                                                        index]
                                                                    .title!,
                                                                style: robotoMedium
                                                                    .copyWith(
                                                                        fontSize:
                                                                            Dimensions.fontSizeLarge)),
                                                            const SizedBox(
                                                                height: Dimensions
                                                                    .paddingSizeExtraSmall),
                                                            GridView.builder(
                                                              gridDelegate:
                                                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                                                crossAxisCount:
                                                                    3,
                                                                crossAxisSpacing:
                                                                    20,
                                                                mainAxisSpacing:
                                                                    10,
                                                                childAspectRatio:
                                                                    (1 / 0.25),
                                                              ),
                                                              shrinkWrap: true,
                                                              physics:
                                                                  const NeverScrollableScrollPhysics(),
                                                              itemCount:
                                                                  itemController
                                                                      .item!
                                                                      .choiceOptions![
                                                                          index]
                                                                      .options!
                                                                      .length,
                                                              itemBuilder:
                                                                  (context, i) {
                                                                return InkWell(
                                                                  onTap: () {
                                                                    itemController.setCartVariationIndex(
                                                                        index,
                                                                        i,
                                                                        itemController
                                                                            .item);
                                                                  },
                                                                  child:
                                                                      Container(
                                                                    alignment:
                                                                        Alignment
                                                                            .center,
                                                                    padding: const EdgeInsets
                                                                        .symmetric(
                                                                        horizontal:
                                                                            Dimensions.paddingSizeExtraSmall),
                                                                    decoration:
                                                                        BoxDecoration(
                                                                      color: itemController.variationIndex![index] != i
                                                                          ? Theme.of(context)
                                                                              .disabledColor
                                                                          : Theme.of(context)
                                                                              .primaryColor,
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              5),
                                                                      border: itemController.variationIndex![index] !=
                                                                              i
                                                                          ? Border.all(
                                                                              color: Theme.of(context).disabledColor,
                                                                              width: 2)
                                                                          : null,
                                                                    ),
                                                                    child: Text(
                                                                      itemController
                                                                          .item!
                                                                          .choiceOptions![
                                                                              index]
                                                                          .options![
                                                                              i]
                                                                          .trim(),
                                                                      maxLines:
                                                                          1,
                                                                      overflow:
                                                                          TextOverflow
                                                                              .ellipsis,
                                                                      style: robotoRegular
                                                                          .copyWith(
                                                                        color: itemController.variationIndex![index] !=
                                                                                i
                                                                            ? Colors.black
                                                                            : Colors.white,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                );
                                                              },
                                                            ),
                                                            SizedBox(
                                                                height: index !=
                                                                        itemController.item!.choiceOptions!.length -
                                                                            1
                                                                    ? Dimensions
                                                                        .paddingSizeLarge
                                                                    : 0),
                                                          ]);
                                                    },
                                                  ),
                                                  itemController
                                                          .item!
                                                          .choiceOptions!
                                                          .isNotEmpty
                                                      ? const SizedBox(
                                                          height: Dimensions
                                                              .paddingSizeLarge)
                                                      : const SizedBox(),

                                                  // Quantity
                                                  GetBuilder<CartController>(
                                                      builder:
                                                          (cartController) {
                                                    return Row(children: [
                                                      Text('quantity'.tr,
                                                          style: robotoMedium
                                                              .copyWith(
                                                                  fontSize:
                                                                      Dimensions
                                                                          .fontSizeLarge)),
                                                      const Expanded(
                                                          child: SizedBox()),
                                                      Container(
                                                        decoration: BoxDecoration(
                                                            color: Colors.green,
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        5)),
                                                        child: Row(children: [
                                                          InkWell(
                                                            onTap:
                                                                //  cartController
                                                                //         .isLoading
                                                                //     ? null
                                                                //     :
                                                                () {
                                                              if (itemController
                                                                      .cartIndex !=
                                                                  -1) {
                                                                if (cartController
                                                                        .cartList[
                                                                            itemController.cartIndex]
                                                                        .quantity! >
                                                                    1) {
                                                                  cartController.setQuantity(
                                                                      false,
                                                                      itemController
                                                                          .cartIndex,
                                                                      stock,
                                                                      cartController
                                                                          .cartList[
                                                                              itemController.cartIndex]
                                                                          .quantity);
                                                                }
                                                              } else {
                                                                if (itemController
                                                                        .quantity! >
                                                                    1) {
                                                                  itemController.setQuantity(
                                                                      false,
                                                                      stock,
                                                                      itemController
                                                                          .item!
                                                                          .quantityLimit);
                                                                }
                                                              }
                                                            },
                                                            child:
                                                                const Padding(
                                                              padding: EdgeInsets.symmetric(
                                                                  horizontal:
                                                                      Dimensions
                                                                          .paddingSizeSmall,
                                                                  vertical:
                                                                      Dimensions
                                                                          .paddingSizeExtraSmall),
                                                              child: Icon(
                                                                  Icons.remove,
                                                                  color: Colors
                                                                      .white,
                                                                  size: 20),
                                                            ),
                                                          ),
                                                          Text(
                                                            itemController
                                                                        .cartIndex !=
                                                                    -1
                                                                ? cartController
                                                                    .cartList[
                                                                        itemController
                                                                            .cartIndex]
                                                                    .quantity
                                                                    .toString()
                                                                : itemController
                                                                    .quantity
                                                                    .toString(),
                                                            style: robotoMedium
                                                                .copyWith(
                                                                    color: Colors
                                                                        .white,
                                                                    fontSize:
                                                                        Dimensions
                                                                            .fontSizeExtraLarge),
                                                          ),
                                                          InkWell(
                                                            onTap:
                                                                // cartController
                                                                //         .isLoading
                                                                //     ? null
                                                                //     :
                                                                () => itemController.cartIndex !=
                                                                        -1
                                                                    ? cartController.setQuantity(
                                                                        true,
                                                                        itemController
                                                                            .cartIndex,
                                                                        stock,
                                                                        cartController
                                                                            .cartList[itemController
                                                                                .cartIndex]
                                                                            .quantityLimit)
                                                                    : itemController.setQuantity(
                                                                        true,
                                                                        stock,
                                                                        itemController
                                                                            .item!
                                                                            .quantityLimit),
                                                            child:
                                                                const Padding(
                                                              padding: EdgeInsets.symmetric(
                                                                  horizontal:
                                                                      Dimensions
                                                                          .paddingSizeSmall,
                                                                  vertical:
                                                                      Dimensions
                                                                          .paddingSizeExtraSmall),
                                                              child: Icon(
                                                                  Icons.add,
                                                                  color: Colors
                                                                      .white,
                                                                  size: 20),
                                                            ),
                                                          ),
                                                        ]),
                                                      ),
                                                    ]);
                                                  }),

                                                  const SizedBox(
                                                      height: Dimensions
                                                          .paddingSizeSmall),

                                                  Row(children: [
                                                    Text(
                                                        '${'total_amount'.tr}:',
                                                        style: robotoMedium.copyWith(
                                                            fontSize: Dimensions
                                                                .fontSizeLarge)),
                                                    const SizedBox(
                                                        width: Dimensions
                                                            .paddingSizeExtraSmall),
                                                    Text(
                                                      PriceConverter.convertPrice(itemController
                                                                  .cartIndex !=
                                                              -1
                                                          ? _getItemDetailsDiscountPrice(
                                                              price:
                                                                  priceWithAddons,
                                                              cart: Get.find<
                                                                          CartController>()
                                                                      .cartList[
                                                                  itemController
                                                                      .cartIndex])
                                                          : priceWithAddons),
                                                      textDirection:
                                                          TextDirection.ltr,
                                                      style: robotoBold.copyWith(
                                                          color:
                                                              Theme.of(context)
                                                                  .primaryColor,
                                                          fontSize: Dimensions
                                                              .fontSizeLarge),
                                                    ),
                                                  ]),

                                                  const SizedBox(
                                                      height: Dimensions
                                                          .paddingSizeExtraLarge),

                                                  itemController.item!
                                                          .isPrescriptionRequired!
                                                      ? Container(
                                                          padding: const EdgeInsets
                                                              .symmetric(
                                                              horizontal: Dimensions
                                                                  .paddingSizeSmall,
                                                              vertical: Dimensions
                                                                  .paddingSizeExtraSmall),
                                                          margin: const EdgeInsets
                                                              .only(
                                                              bottom: Dimensions
                                                                  .paddingSizeSmall),
                                                          decoration:
                                                              BoxDecoration(
                                                            color: Theme.of(
                                                                    context)
                                                                .colorScheme
                                                                .error
                                                                .withOpacity(
                                                                    0.1),
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                    Dimensions
                                                                        .radiusSmall),
                                                          ),
                                                          child: Text(
                                                            '* ${'prescription_required'.tr}',
                                                            style: robotoRegular.copyWith(
                                                                fontSize: Dimensions
                                                                    .fontSizeSmall,
                                                                color: Theme.of(
                                                                        context)
                                                                    .colorScheme
                                                                    .error),
                                                          ),
                                                        )
                                                      : const SizedBox(),

                                                  (itemController.item!
                                                                  .description !=
                                                              null &&
                                                          itemController
                                                              .item!
                                                              .description!
                                                              .isNotEmpty)
                                                      ? Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Text(
                                                                'description'
                                                                    .tr,
                                                                style:
                                                                    robotoMedium),
                                                            const SizedBox(
                                                                height: Dimensions
                                                                    .paddingSizeExtraSmall),
                                                            Text(
                                                                itemController
                                                                    .item!
                                                                    .description!,
                                                                style:
                                                                    robotoRegular),
                                                            const SizedBox(
                                                                height: Dimensions
                                                                    .paddingSizeLarge),
                                                          ],
                                                        )
                                                      : const SizedBox(),

                                                  (widget.item!.nutritionsName !=
                                                              null &&
                                                          widget
                                                              .item!
                                                              .nutritionsName!
                                                              .isNotEmpty)
                                                      ? Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Text(
                                                                'nutrition_details'
                                                                    .tr,
                                                                style:
                                                                    robotoMedium),
                                                            const SizedBox(
                                                                height: Dimensions
                                                                    .paddingSizeExtraSmall),
                                                            Wrap(
                                                                children: List.generate(
                                                                    widget
                                                                        .item!
                                                                        .nutritionsName!
                                                                        .length,
                                                                    (index) {
                                                              return Text(
                                                                '${widget.item!.nutritionsName![index]}${widget.item!.nutritionsName!.length - 1 == index ? '.' : ', '}',
                                                                style: robotoRegular.copyWith(
                                                                    color: Theme.of(
                                                                            context)
                                                                        .textTheme
                                                                        .bodyLarge!
                                                                        .color
                                                                        ?.withOpacity(
                                                                            0.5)),
                                                              );
                                                            })),
                                                            const SizedBox(
                                                                height: Dimensions
                                                                    .paddingSizeLarge),
                                                          ],
                                                        )
                                                      : const SizedBox(),

                                                  (widget.item!.allergiesName !=
                                                              null &&
                                                          widget
                                                              .item!
                                                              .allergiesName!
                                                              .isNotEmpty)
                                                      ? Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Text(
                                                                'allergic_ingredients'
                                                                    .tr,
                                                                style:
                                                                    robotoMedium),
                                                            const SizedBox(
                                                                height: Dimensions
                                                                    .paddingSizeExtraSmall),
                                                            Wrap(
                                                                children: List.generate(
                                                                    widget
                                                                        .item!
                                                                        .allergiesName!
                                                                        .length,
                                                                    (index) {
                                                              return Text(
                                                                '${widget.item!.allergiesName![index]}${widget.item!.allergiesName!.length - 1 == index ? '.' : ', '}',
                                                                style: robotoRegular.copyWith(
                                                                    color: Theme.of(
                                                                            context)
                                                                        .textTheme
                                                                        .bodyLarge!
                                                                        .color
                                                                        ?.withOpacity(
                                                                            0.5)),
                                                              );
                                                            })),
                                                            const SizedBox(
                                                                height: Dimensions
                                                                    .paddingSizeLarge),
                                                          ],
                                                        )
                                                      : const SizedBox(),
                                                ],
                                              ))))),
                              GetBuilder<CartController>(
                                  builder: (cartController) {
                                return Column(
                                  children: [
                                    AuthHelper.isLoggedIn()
                                        ? (Get.find<SplashController>()
                                                    .configModel!
                                                    .moduleConfig!
                                                    .module!
                                                    .stock! &&
                                                stock! <= 0)
                                            ? const SizedBox()
                                            : Padding(
                                                padding:
                                                    const EdgeInsets.fromLTRB(
                                                        16, 0, 16, 0),
                                                child: SizedBox(
                                                  width: double.infinity,
                                                  child: CustomButton(
                                                    buttonText: "Subscription",
                                                    onPressed: () async {
                                                      double? startingPrice;
                                                      double? endingPrice;
                                                      if (itemController
                                                          .item!
                                                          .variations!
                                                          .isNotEmpty) {
                                                        List<double?>
                                                            priceList = [];
                                                        for (var variation
                                                            in itemController
                                                                .item!
                                                                .variations!) {
                                                          priceList.add(variation
                                                              .afterdiscountpackprize
                                                              .toDouble());
                                                        }
                                                        priceList.sort((a, b) =>
                                                            a!.compareTo(b!));
                                                        startingPrice =
                                                            priceList[0];
                                                        if (priceList[0]! <
                                                            priceList[priceList
                                                                    .length -
                                                                1]!) {
                                                          endingPrice =
                                                              priceList[priceList
                                                                      .length -
                                                                  1];
                                                        }
                                                      } else {
                                                        startingPrice =
                                                            itemController
                                                                .item!.price;
                                                      }

                                                      double? discount = (Get.find<
                                                                          ItemController>()
                                                                      .item!
                                                                      .availableDateStarts !=
                                                                  null ||
                                                              Get.find<ItemController>()
                                                                      .item!
                                                                      .storeDiscount ==
                                                                  0)
                                                          ? Get.find<
                                                                  ItemController>()
                                                              .item!
                                                              .discount
                                                          : Get.find<
                                                                  ItemController>()
                                                              .item!
                                                              .storeDiscount;
                                                      String? discountType = (Get
                                                                          .find<
                                                                              ItemController>()
                                                                      .item!
                                                                      .availableDateStarts !=
                                                                  null ||
                                                              Get.find<ItemController>()
                                                                      .item!
                                                                      .storeDiscount ==
                                                                  0)
                                                          ? Get.find<
                                                                  ItemController>()
                                                              .item!
                                                              .discountType
                                                          : 'percent';
                                                      log("item name 33 ${itemController.item?.name ?? ""}");
                                                      log("item name 33 mmm ${itemController.item?.moduleId ?? ""}");
                                                      log("item name 33 ccc ${itemController.item?.categoryId ?? ""}");
                                                      var amount = PriceConverter
                                                          .convertPrice(
                                                              startingPrice,
                                                              discount:
                                                                  discount,
                                                              discountType:
                                                                  discountType);
                                                      log("the amount of the product $amount");
                                                      Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                            builder: (context) =>
                                                                Subscriptiondailyui(
                                                                  //  onlyprice: itemController.item.,
                                                                  image: itemController
                                                                      .item
                                                                      ?.imageFullUrl,
                                                                  singleprice:
                                                                      amount,
                                                                  moduleid: itemController
                                                                      .item
                                                                      ?.moduleId
                                                                      .toString(),
                                                                  categoryid: itemController
                                                                      .item
                                                                      ?.categoryId
                                                                      .toString(),
                                                                  name:
                                                                      itemController
                                                                          .item
                                                                          ?.name,
                                                                  itemid: itemController
                                                                      .item?.id
                                                                      .toString(),
                                                                  quantity: cartModel
                                                                      ?.quantity
                                                                      .toString(),
                                                                  storeid: itemController
                                                                      .item
                                                                      ?.storeId
                                                                      .toString(),
                                                                  price: PriceConverter.convertPrice(itemController
                                                                              .cartIndex !=
                                                                          -1
                                                                      ? _getItemDetailsDiscountPrice(
                                                                          price:
                                                                              priceWithAddons,
                                                                          cart:
                                                                              Get.find<CartController>().cartList[itemController.cartIndex])
                                                                      : priceWithAddons),
                                                                )),
                                                      );
                                                    },
                                                  ),
                                                ),
                                              )
                                        : const SizedBox(),
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                          8.0, 0, 8, 0),
                                      child: Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(
                                            Dimensions.paddingSizeSmall),
                                        child: CustomButton(
                                          isLoading: ahirss,
                                          buttonText: (Get.find<
                                                          SplashController>()
                                                      .configModel!
                                                      .moduleConfig!
                                                      .module!
                                                      .stock! &&
                                                  stock! <= 0)
                                              ? 'out_of_stock'.tr
                                              : itemController.item!
                                                          .availableDateStarts !=
                                                      null
                                                  ? 'order_now'.tr
                                                  : itemController.cartIndex !=
                                                          -1
                                                      ? 'update_in_cart'.tr
                                                      : 'add_to_cart'.tr,
                                          onPressed: ahirss == true
                                              ? null
                                              : (!Get.find<SplashController>()
                                                          .configModel!
                                                          .moduleConfig!
                                                          .module!
                                                          .stock! ||
                                                      stock! > 0)
                                                  ? () async {
                                                      ahirss = true;
                                                      setState(() {});

                                                      Get.find<CartController>()
                                                          .triggerShowLoading();
                                                      log("the ahirs one one phla");

                                                      if (!Get.find<
                                                                  SplashController>()
                                                              .configModel!
                                                              .moduleConfig!
                                                              .module!
                                                              .stock! ||
                                                          stock! > 0) {
                                                        log("the ahirs one one dusra");

                                                        if (itemController.item!
                                                                .availableDateStarts !=
                                                            null) {
                                                          Get.toNamed(
                                                              RouteHelper
                                                                  .getCheckoutRoute(
                                                                      'campaign'),
                                                              arguments:
                                                                  CheckoutScreen(
                                                                storeId: null,
                                                                fromCart: false,
                                                                cartList: [
                                                                  cartModel
                                                                ],
                                                              ));
                                                        } else {
                                                          log("the ahirs one one teesra");

                                                          if (cartController.existAnotherStoreItem(
                                                              cartModel!.item!
                                                                  .storeId,
                                                              Get.find<SplashController>()
                                                                          .module ==
                                                                      null
                                                                  ? Get.find<
                                                                          SplashController>()
                                                                      .cacheModule!
                                                                      .id
                                                                  : Get.find<
                                                                          SplashController>()
                                                                      .module!
                                                                      .id)) {
                                                            Get.dialog(
                                                                ConfirmationDialog(
                                                                  icon: Images
                                                                      .warning,
                                                                  title:
                                                                      'are_you_sure_to_reset'
                                                                          .tr,
                                                                  description: Get.find<
                                                                              SplashController>()
                                                                          .configModel!
                                                                          .moduleConfig!
                                                                          .module!
                                                                          .showRestaurantText!
                                                                      ? 'if_you_continue'
                                                                          .tr
                                                                      : 'if_you_continue_without_another_store'
                                                                          .tr,
                                                                  onYesPressed:
                                                                      () {
                                                                    Get.back();
                                                                    cartController
                                                                        .clearCartOnline()
                                                                        .then(
                                                                            (success) async {
                                                                      if (success) {
                                                                        await cartController
                                                                            .addToCartOnline(cart!);
                                                                        itemController.setExistInCart(
                                                                            widget.item,
                                                                            null);
                                                                        showCartSnackBar();
                                                                      }
                                                                    });
                                                                  },
                                                                ),
                                                                barrierDismissible:
                                                                    false);
                                                          } else {
                                                            if (itemController
                                                                    .cartIndex ==
                                                                -1) {
                                                              log("the ahirs one one");
                                                              await cartController
                                                                  .addToCartOnline(
                                                                      cart!)
                                                                  .then(
                                                                      (success) {
                                                                if (success) {
                                                                  itemController
                                                                      .setExistInCart(
                                                                          widget
                                                                              .item,
                                                                          null);
                                                                  showCartSnackBar();
                                                                  Future.delayed(
                                                                      const Duration(
                                                                          seconds:
                                                                              2),
                                                                      () {
                                                                    ahirss =
                                                                        false;
                                                                    setState(
                                                                        () {});
                                                                  });
                                                                  _key.currentState!
                                                                      .shake();
                                                                }
                                                              });
                                                            } else {
                                                              log("the ahirs two two");

                                                              await cartController
                                                                  .updateCartOnline(
                                                                      cart!)
                                                                  .then(
                                                                      (success) {
                                                                if (success) {
                                                                  showCartSnackBar();
                                                                  _key.currentState!
                                                                      .shake();
                                                                }
                                                              });
                                                            }
                                                          }
                                                        }
                                                      }
                                                    }
                                                  : null,
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              }),
                            ])
                      : const Center(child: CircularProgressIndicator())),
              bottomNavigationBar: ResponsiveHelper.isDesktop(context)
                  ? const SizedBox()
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
                              log("the rahul rahul $_pageIndex");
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
                                      builder: (context) =>
                                          const DashboardScreen(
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
                                              backgroundColor:
                                                  Colors.transparent,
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
                                      builder: (context) =>
                                          const DashboardScreen(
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
                                      builder: (context) =>
                                          const DashboardScreen(
                                            pageIndex: 4,
                                          )));
                            },
                          ),
                        ],
                      ),
                    ));
        },
      );
    });
  }

  List<int?> _getSelectedAddonIds({required List<AddOn> addOnIdList}) {
    List<int?> listOfAddOnId = [];
    for (var addOn in addOnIdList) {
      listOfAddOnId.add(addOn.id);
    }
    return listOfAddOnId;
  }

  List<int?> _getSelectedAddonQtnList({required List<AddOn> addOnIdList}) {
    List<int?> listOfAddOnQty = [];
    for (var addOn in addOnIdList) {
      listOfAddOnQty.add(addOn.quantity);
    }
    return listOfAddOnQty;
  }

  double _getItemDetailsDiscountPrice({required CartModel cart, var price}) {
    double discountedPrice = 0;
    double? discount = 0.0;
    if ((cart.item?.variations?.length ?? 0) > 0 &&
        cart.item!.variations!.isNotEmpty) {
      discount = 0.0;
    } else {
      discount = cart.item!.storeDiscount == 0
          ? cart.item!.discount!
          : cart.item!.storeDiscount!;
    }
    String? discountType =
        (cart.item!.storeDiscount == 0) ? cart.item!.discountType : 'percent';
    String variationType = cart.variation != null && cart.variation!.isNotEmpty
        ? cart.variation![0].type!
        : '';

    if ((cart.item?.variations?.length ?? 0) > 0 &&
        cart.item!.variations!.isNotEmpty) {
      for (Variation variation in cart.item!.variations!) {
        if (variation.type == variationType) {
          discountedPrice = price;
          log("Discounted Price 222: $discountedPrice");

          break;
        }
      }
    } else {
      discountedPrice = (PriceConverter.convertWithDiscount(
              cart.item!.price!, discount, discountType)! *
          cart.quantity!);
      log("Discounted Price: $discountedPrice");
    }

    return discountedPrice;
  }
}

class QuantityButton extends StatelessWidget {
  final bool isIncrement;
  final int? quantity;
  final bool isCartWidget;
  final int? stock;
  final bool isExistInCart;
  final int cartIndex;
  final int? quantityLimit;
  final CartController cartController;
  const QuantityButton({
    super.key,
    required this.isIncrement,
    required this.quantity,
    required this.stock,
    required this.isExistInCart,
    required this.cartIndex,
    this.isCartWidget = false,
    this.quantityLimit,
    required this.cartController,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap:
          // //     :
          () {
        if (isExistInCart) {
          if (!isIncrement && quantity! > 1) {
            Get.find<CartController>()
                .setQuantity(false, cartIndex, stock, quantityLimit);
          } else if (isIncrement && quantity! > 0) {
            if (quantity! < stock! ||
                !Get.find<SplashController>()
                    .configModel!
                    .moduleConfig!
                    .module!
                    .stock!) {
              Get.find<CartController>()
                  .setQuantity(true, cartIndex, stock, quantityLimit);
            } else {
              showCustomSnackBar('out_of_stock'.tr);
            }
          }
        } else {
          if (!isIncrement && quantity! > 1) {
            Get.find<ItemController>().setQuantity(false, stock, quantityLimit);
          } else if (isIncrement && quantity! > 0) {
            if (quantity! < stock! ||
                !Get.find<SplashController>()
                    .configModel!
                    .moduleConfig!
                    .module!
                    .stock!) {
              Get.find<ItemController>()
                  .setQuantity(true, stock, quantityLimit);
            } else {
              showCustomSnackBar('out_of_stock'.tr);
            }
          }
        }
      },
      child: Container(
        height: 30,
        width: 30,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: (quantity! == 1 && !isIncrement) || cartController.isLoading
              ? Colors.green
              : Colors.green,
        ),
        child: Center(
          child: Icon(
            isIncrement ? Icons.add : Icons.remove,
            color: isIncrement
                ? Colors.white
                : quantity! == 1
                    ? Colors.white
                    : Colors.white,
            size: isCartWidget ? 26 : 20,
          ),
        ),
      ),
    );
  }
}
