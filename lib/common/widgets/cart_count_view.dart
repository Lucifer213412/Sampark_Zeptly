import 'dart:collection';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/features/cart/controllers/cart_controller.dart';
import 'package:zapitly_store_at_door/features/item/controllers/item_controller.dart';
import 'package:zapitly_store_at_door/features/item/domain/models/item_model.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/styles.dart';

class CartCountView extends StatefulWidget {
  final Item item;
  bool? checkloader;
  final Widget? child;
  final int? index;
  CartCountView(
      {super.key,
      required this.item,
      this.checkloader,
      this.child,
      this.index = -1});

  @override
  State<CartCountView> createState() => _CartCountViewState();
}

class _CartCountViewState extends State<CartCountView> {
  bool ahirss = false;
  bool raosabh = false;
  var lasttry;
  Future<void> getBoolValue(String key) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    lasttry = prefs.getBool(key);
    setState(() {});
  }

  bool? currentValue;
  var loadingtrue;
  var showloaderornot = false;

  var checkloaderthis;
  Future<void> getValue() async {
    final prefs = await SharedPreferences.getInstance();
    checkloaderthis = prefs.getBool('myKey') ?? false;
    log("sssssssssssssss ${checkloaderthis}");
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CartController>(builder: (cartController) {
      int cartQty = cartController.cartQuantity(widget.item.id!);
      int cartIndex = cartController.isExistInCart(widget.item.id,
          cartController.cartVariant(widget.item.id!), false, null);
      return cartQty != 0
          ? Center(
              child: Container(
                width: 100,
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  borderRadius:
                      BorderRadius.circular(Dimensions.radiusExtraLarge),
                ),
                child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: cartController.isLoading
                            ? null
                            : () async {
                                showloaderornot = true;
                                setState(() {});
                                if (cartController
                                        .cartList[cartIndex].quantity! >
                                    1) {
                                  cartController
                                      .setDirectlyAddToCartIndex(widget.index);
                                  cartController.setQuantity(
                                      false,
                                      cartIndex,
                                      cartController.cartList[cartIndex].stock,
                                      cartController.cartList[cartIndex].item!
                                          .quantityLimit);
                                } else {
                                  cartController.removeFromCart(cartIndex);
                                }
                                Future.delayed(
                                    const Duration(milliseconds: 1500), () {
                                  setState(() {
                                    showloaderornot = false;
                                  });
                                });
                              },
                        child: Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: Theme.of(context).primaryColor),
                          ),
                          padding: const EdgeInsets.all(
                              Dimensions.paddingSizeExtraSmall),
                          child: Icon(
                            Icons.remove,
                            size: 16,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: Dimensions.paddingSizeSmall),
                        child: showloaderornot
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                    color: Colors.white))
                            : Text(
                                cartQty.toString(),
                                style: robotoMedium.copyWith(
                                    fontSize: Dimensions.fontSizeSmall,
                                    color: Theme.of(context).cardColor),
                              ),
                      ),
                      GestureDetector(
                        onTap: cartController.isLoading
                            ? null
                            : () {
                                showloaderornot = true;
                                setState(() {});
                                cartController
                                    .setDirectlyAddToCartIndex(widget.index);
                                cartController.setQuantity(
                                    true,
                                    cartIndex,
                                    cartController.cartList[cartIndex].stock,
                                    cartController
                                        .cartList[cartIndex].quantityLimit);
                                Future.delayed(
                                    const Duration(milliseconds: 1500), () {
                                  setState(() {
                                    showloaderornot = false;
                                  });
                                });
                              },
                        child: Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: Theme.of(context).primaryColor),
                          ),
                          padding: const EdgeInsets.all(
                              Dimensions.paddingSizeExtraSmall),
                          child: Icon(
                            Icons.add,
                            size: 16,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                      ),
                    ]),
              ),
            )
          : GestureDetector(
              onTap: () async {
                if (Get.find<ItemController>().raosabh == false &&
                    Get.find<ItemController>().ahirss == false) {
                  ahirss = true;
                  raosabh = true;
                  Get.find<ItemController>()
                      .itemDirectlyAddToCart(widget.item, context);
                  Future.delayed(Duration(milliseconds: 1500), () {
                    log("the  dsdsdsdsd xxxxx ${Get.find<ItemController>().ahirss}");
                    ahirss = Get.find<ItemController>().ahirss;
                    raosabh = Get.find<ItemController>().raosabh;
                    setState(() {});
                  });
                }
                log("the  dsdsdsdsd 22 ${Get.find<ItemController>().ahirss} ${Get.find<ItemController>().raosabh}");

                setState(() {});
              },
              child: widget.child ??
                  Container(
                    height: 25,
                    width: 25,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Theme.of(context).cardColor,
                      boxShadow: const [
                        BoxShadow(
                            color: Colors.black12,
                            blurRadius: 5,
                            spreadRadius: 1)
                      ],
                    ),
                    child: checkloaderthis == true || ahirss
                        ? const CircularProgressIndicator(
                            color: Colors.green,
                            strokeWidth: 2,
                          )
                        : Icon(Icons.add,
                            size: 20, color: Theme.of(context).primaryColor),
                  ),
            );
    });
  }
}
