import 'dart:developer';

import 'package:get/get.dart';
import 'package:zapitly_store_at_door/features/item/domain/models/item_model.dart';
import 'package:zapitly_store_at_door/common/models/module_model.dart';
import 'package:zapitly_store_at_door/features/cart/domain/models/cart_model.dart';
import 'package:zapitly_store_at_door/features/cart/domain/models/online_cart_model.dart';
import 'package:zapitly_store_at_door/features/cart/domain/services/cart_service_interface.dart';
import 'package:zapitly_store_at_door/features/checkout/domain/models/place_order_body_model.dart';
import 'package:zapitly_store_at_door/features/home/screens/home_screen.dart';
import 'package:zapitly_store_at_door/features/item/controllers/item_controller.dart';
import 'package:zapitly_store_at_door/features/splash/controllers/splash_controller.dart';
import 'package:zapitly_store_at_door/helper/auth_helper.dart';
import 'package:zapitly_store_at_door/helper/date_converter.dart';
import 'package:zapitly_store_at_door/helper/module_helper.dart';
import 'package:zapitly_store_at_door/helper/price_converter.dart';
import 'package:http/http.dart' as http;

class CartController extends GetxController implements GetxService {
  final CartServiceInterface cartServiceInterface;

  CartController({required this.cartServiceInterface});

  List<CartModel> _cartList = [];
  List<CartModel> get cartList => _cartList;

  double _subTotal = 0;
  double get subTotal => _subTotal;

  double _itemPrice = 0;
  double get itemPrice => _itemPrice;
  double _tax = 0;
  double get tax => _tax;

  double _itemDiscountPrice = 0;
  double get itemDiscountPrice => _itemDiscountPrice;

  double _addOns = 0;
  double get addOns => _addOns;

  double _variationPrice = 0;
  double get variationPrice => _variationPrice;

  List<List<AddOns>> _addOnsList = [];
  List<List<AddOns>> get addOnsList => _addOnsList;

  List<bool> _availableList = [];
  List<bool> get availableList => _availableList;

  List<String> notAvailableList = [
    'Remove it from my cart',
    'I’ll wait until it’s restocked',
    'Please cancel the order',
    'Call me ASAP',
    'Notify me when it’s back'
  ];
  bool _addCutlery = false;
  bool get addCutlery => _addCutlery;

  int _notAvailableIndex = -1;
  int get notAvailableIndex => _notAvailableIndex;

  int _currentIndex = 0;
  int get currentIndex => _currentIndex;

  bool _showisLoading = false;
  bool get showisLoading => _showisLoading;
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _needExtraPackage = true;
  bool get needExtraPackage => _needExtraPackage;

  bool _isExpanded = true;
  bool get isExpanded => _isExpanded;

  int? _directAddCartItemIndex = -1;
  int? get directAddCartItemIndex => _directAddCartItemIndex;

  void setDirectlyAddToCartIndex(int? index) {
    _directAddCartItemIndex = index;
  }

  void triggerShowLoading() async {
    _showisLoading = true;
    update(); // notify listeners/UI

    await Future.delayed(Duration(seconds: 2));

    _showisLoading = false;
    update(); // notify listeners/UI again
  }

  void toggleExtraPackage({bool willUpdate = true}) {
    _needExtraPackage = !_needExtraPackage;
    if (willUpdate) {
      update();
    }
  }

  void setAvailableIndex(int index, {bool willUpdate = true}) {
    _notAvailableIndex =
        cartServiceInterface.availableSelectedIndex(_notAvailableIndex, index);
    if (willUpdate) {
      update();
    }
  }

  void updateCutlery({bool willUpdate = true}) {
    _addCutlery = !_addCutlery;
    if (willUpdate) {
      update();
    }
  }

  Future<void> forcefullySetModule(int moduleId) async {
    _tax = taxCalc();

    ModuleModel? module = cartServiceInterface.forcefullySetModule(
        Get.find<SplashController>().module,
        Get.find<SplashController>().moduleList,
        moduleId);
    if (module != null) {
      await Get.find<SplashController>().setModule(module);
      HomeScreen.loadData(true);
    }
  }

  double taxCalc() {
    _tax = 0.0; // कुल टैक्स को रीसेट करें

    for (var cartModel in cartList) {
      if (cartModel.item != null && cartModel.item!.tax != null) {
        double itemPrice = 0.0;
        if (cartModel.item!.variations?.isNotEmpty ?? true) {
          itemPrice = cartModel.variation?[0].price ?? 0;
          log("the item price @@@@ $itemPrice ");
        } else {
          itemPrice = cartModel.item!.price ?? 0; // आइटम की बेस प्राइस
          log("the item price #### $itemPrice");
        }
        double itemTax = cartModel.item!.tax ?? 0; // टैक्स परसेंटेज
        int quantity = cartModel.quantity ?? 1; // क्वांटिटी

        double finalPrice = itemPrice; // Default price without discount

        if (cartModel.item!.discount != null && cartModel.item!.discount! > 0) {
          double discount = cartModel.item!.discount!;
          String? discountType =
              cartModel.item!.discountType; // "percent" या "amount"

          if (discountType == "percent") {
            finalPrice =
                itemPrice - ((itemPrice * discount) / 100); // % का हिसाब
          } else if (discountType == "amount") {
            finalPrice = itemPrice - discount; // Direct amount minus
          }
        }

        // टैक्स निकालना (क्वांटिटी के साथ)
        double taxAmount = ((finalPrice * itemTax) / 100) * quantity;
        _tax += taxAmount; // कुल टैक्स में जोड़ना
      }
    }

    return _tax;
  }

  // double taxCalc() {
  //   _tax = 0.0; // कुल टैक्स को रीसेट करें

  //   for (var cartModel in cartList) {
  //     if (cartModel.item != null && cartModel.item!.tax != null) {
  //       double itemdiscountpercent = cartModel.item?.discount ?? 0.0;

  //       double itemPrice = cartModel.item!.price ?? 0; // आइटम की बेस प्राइस
  //       double itemTax = cartModel.item!.tax ?? 0; // टैक्स परसेंटेज
  //       int quantity = cartModel.quantity ?? 1; // क्वांटिटी

  //       // टैक्स निकालना (क्वांटिटी के साथ)
  //       double taxAmount = ((itemPrice * itemTax) / 100) * quantity;
  //       _tax += taxAmount; // कुल टैक्स में जोड़ना
  //     }
  //   }

  //   return _tax; // कुल टैक्स रिटर्न करना
  // }

  double calculationCart() {
    _addOnsList = [];
    _availableList = [];
    _itemPrice = 0;
    _itemDiscountPrice = 0;
    _addOns = 0;
    _variationPrice = 0;
    bool isFoodVariation = false;
    double variationWithoutDiscountPrice = 0;
    bool haveVariation = false;
    for (var cartModel in cartList) {
      isFoodVariation = ModuleHelper.getModuleConfig(cartModel.item!.moduleType)
          .newVariation!;
      double? discount = cartModel.item!.storeDiscount == 0
          ? cartModel.item!.discount
          : cartModel.item!.storeDiscount;
      String? discountType = cartModel.item!.storeDiscount == 0
          ? cartModel.item!.discountType
          : 'percent';

      List<AddOns> addOnList = cartServiceInterface.prepareAddonList(cartModel);

      _addOnsList.add(addOnList);
      _availableList.add(DateConverter.isAvailable(
          cartModel.item!.availableTimeStarts,
          cartModel.item!.availableTimeEnds));

      _addOns = cartServiceInterface.calculateAddonPrice(
          _addOns, addOnList, cartModel);

      _variationPrice = cartServiceInterface.calculateVariationPrice(
          isFoodVariation, cartModel, discount, discountType, _variationPrice);

      variationWithoutDiscountPrice =
          cartServiceInterface.calculateVariationWithoutDiscountPrice(
              isFoodVariation, cartModel, variationWithoutDiscountPrice);
      log("the item price vvvvvv $variationWithoutDiscountPrice");

      haveVariation =
          cartServiceInterface.checkVariation(isFoodVariation, cartModel);
      double price = haveVariation
          ? variationWithoutDiscountPrice
          : (cartModel.item!.price! * cartModel.quantity!);
      log("the item price %%%%%%% $variationWithoutDiscountPrice");

      double discountPrice = haveVariation
          ? (variationWithoutDiscountPrice - _variationPrice)
          : (price -
              (PriceConverter.convertWithDiscount(
                      cartModel.item!.price!, discount, discountType)! *
                  cartModel.quantity!));
      log("the item price lllllllll $_itemPrice   $discountPrice");

      _itemPrice = _itemPrice + price;
      log("the item price ---- $price");
      log("the item price !!!! $_itemPrice");

      _itemDiscountPrice = _itemDiscountPrice + discountPrice;
      if (haveVariation) {
        _itemDiscountPrice = 0.0;
      }
      // ignore: unnecessary_brace_in_string_interps
      log("the discounted item price ${_itemDiscountPrice}");

      haveVariation = false;
    }
    if (isFoodVariation) {
      _itemDiscountPrice = _itemDiscountPrice +
          (variationWithoutDiscountPrice - _variationPrice);
      log("the discounted item price  sssss ${_itemDiscountPrice}");

      _variationPrice = variationWithoutDiscountPrice;
      _subTotal = (_itemPrice - _itemDiscountPrice) + _addOns + _variationPrice;
    } else {
      _subTotal = (_itemPrice - _itemDiscountPrice);
    }

    return _subTotal;
  }

  Future<void> addToCart(CartModel cartModel, int? index) async {
    if (index != null && index != -1) {
      _cartList.replaceRange(index, index + 1, [cartModel]);
    } else {
      _cartList.add(cartModel);
    }
    Get.find<ItemController>()
        .setExistInCart(cartModel.item, null, notify: true);
    await cartServiceInterface.addSharedPrefCartList(_cartList);

    calculationCart();
    update();
  }

  int? getCartId(int cartIndex) {
    return cartServiceInterface.getCartId(cartIndex, _cartList);
  }

  Future<void> setQuantity(
      bool isIncrement, int cartIndex, int? stock, int? quantityLimit) async {
    _isLoading = true;
    update();

    _cartList[cartIndex].quantity =
        await cartServiceInterface.decideItemQuantity(
            isIncrement,
            _cartList,
            cartIndex,
            stock,
            quantityLimit,
            Get.find<SplashController>()
                .configModel!
                .moduleConfig!
                .module!
                .stock!);

    double discountedPrice =
        await cartServiceInterface.calculateDiscountedPrice(
            _cartList[cartIndex],
            _cartList[cartIndex].quantity!,
            ModuleHelper.getModuleConfig(_cartList[cartIndex].item!.moduleType)
                .newVariation!);
    if (ModuleHelper.getModuleConfig(_cartList[cartIndex].item!.moduleType)
        .newVariation!) {
      await Get.find<ItemController>()
          .setExistInCart(_cartList[cartIndex].item, null, notify: true);
    }

    await updateCartQuantityOnline(_cartList[cartIndex].id!, discountedPrice,
        _cartList[cartIndex].quantity!);
    _tax = taxCalc();
  }

  Future<void> removeFromCart(int index, {Item? item}) async {
    int cartId = _cartList[index].id!;
    _cartList.removeAt(index);
    update();
    Get.find<ItemController>().cartIndexSet();
    _tax = taxCalc();

    await removeCartItemOnline(cartId, item: item);
    if (Get.find<ItemController>().item != null) {
      Get.find<ItemController>().cartIndexSet();
    }
  }

  Future<void> clearCartList({bool canRemoveOnline = true}) async {
    _cartList = [];
    if ((AuthHelper.isLoggedIn() || AuthHelper.isGuestLoggedIn()) &&
        (ModuleHelper.getModule() != null ||
            ModuleHelper.getCacheModule() != null) &&
        canRemoveOnline) {
      clearCartOnline();
    }
  }

  int isExistInCart(
      int? itemID, String variationType, bool isUpdate, int? cartIndex) {
    return cartServiceInterface.isExistInCart(
        _cartList, itemID, variationType, isUpdate, cartIndex);
  }

  bool existAnotherStoreItem(int? storeID, int? moduleId) {
    return cartServiceInterface.existAnotherStoreItem(
        storeID, moduleId, _cartList);
  }

  void setCurrentIndex(int index, bool notify) {
    _currentIndex = index;
    if (notify) {
      update();
    }
  }

  Future<bool> addToCartOnline(OnlineCart cart) async {
    log("chora ahir ka chora aahire ka xxxxxxxx");
    _isLoading = true;
    bool success = false;
    update();
    List<OnlineCartModel>? onlineCartList =
        await cartServiceInterface.addToCartOnline(cart);
    if (onlineCartList != null) {
      _cartList = [];
      _cartList.addAll(cartServiceInterface.formatOnlineCartToLocalCart(
          onlineCartModel: onlineCartList));
      calculationCart();
      success = true;
    }
    _isLoading = false;
    update();

    return success;
  }

  Future<bool> updateCartOnline(OnlineCart cart) async {
    _isLoading = true;
    bool success = false;
    update();
    List<OnlineCartModel>? onlineCartList =
        await cartServiceInterface.updateCartOnline(cart);
    if (onlineCartList != null) {
      _cartList = [];
      _cartList.addAll(cartServiceInterface.formatOnlineCartToLocalCart(
          onlineCartModel: onlineCartList));
      calculationCart();
      success = true;
    }
    _isLoading = false;
    update();

    return success;
  }

  Future<void> updateCartQuantityOnline(
      int cartId, double price, int quantity) async {
    _isLoading = true;
    update();
    bool success = await cartServiceInterface.updateCartQuantityOnline(
        cartId, price, quantity);
    if (success) {
      await getCartDataOnline();
      calculationCart();
      await Future.delayed(const Duration(milliseconds: 200));
    }
    _isLoading = false;
    update();
  }

  Future<void> getCartDataOnline() async {
    log("Ahirs one is the top 1111");
    if (ModuleHelper.getModule() != null ||
        ModuleHelper.getCacheModule() != null) {
      log("Ahirs one is the top 2222");

      _isLoading = true;
      List<OnlineCartModel>? onlineCartList =
          await cartServiceInterface.getCartDataOnline();
      if (onlineCartList != null) {
        log("Ahirs one is the top 3333");

        _cartList = [];
        _cartList.addAll(cartServiceInterface.formatOnlineCartToLocalCart(
            onlineCartModel: onlineCartList));
        log("Ahirs one is the top 4444");

        calculationCart();
      }
      _isLoading = false;
      update();
    }
  }

  Future<bool> removeCartItemOnline(int cartId, {Item? item}) async {
    _isLoading = true;
    update();
    bool success = await cartServiceInterface.removeCartItemOnline(cartId);
    if (success) {
      await getCartDataOnline();
      if (item != null) {
        Get.find<ItemController>().setExistInCart(item, null, notify: true);
      }
    }
    _isLoading = false;
    update();
    return success;
  }

  Future<bool> clearCartOnline() async {
    _isLoading = true;
    update();
    bool success = await cartServiceInterface.clearCartOnline();
    if (success) {
      getCartDataOnline();
    }
    _isLoading = false;
    update();
    return success;
  }

  int cartQuantity(int itemId) {
    return cartServiceInterface.cartQuantity(itemId, _cartList);
  }

  String cartVariant(int itemId) {
    return cartServiceInterface.cartVariant(itemId, _cartList);
  }

  void setExpanded(bool setExpand) {
    _isExpanded = setExpand;
    update();
  }
}
