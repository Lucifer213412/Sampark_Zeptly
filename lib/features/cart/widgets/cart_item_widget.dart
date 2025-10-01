import 'dart:developer';

import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_asset_image_widget.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_ink_well.dart';
import 'package:zapitly_store_at_door/features/cart/controllers/cart_controller.dart';
import 'package:zapitly_store_at_door/features/language/controllers/language_controller.dart';
import 'package:zapitly_store_at_door/features/splash/controllers/splash_controller.dart';
import 'package:zapitly_store_at_door/features/cart/domain/models/cart_model.dart';
import 'package:zapitly_store_at_door/features/item/domain/models/item_model.dart';
import 'package:zapitly_store_at_door/helper/price_converter.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/util/styles.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_image.dart';
import 'package:zapitly_store_at_door/common/widgets/item_bottom_sheet.dart';
import 'package:zapitly_store_at_door/common/widgets/quantity_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CartItemWidget extends StatelessWidget {
  final CartModel cart;
  final int cartIndex;
  final List<AddOns> addOns;
  final bool isAvailable;
  const CartItemWidget(
      {super.key,
      required this.cart,
      required this.cartIndex,
      required this.isAvailable,
      required this.addOns});

  @override
  Widget build(BuildContext context) {
    void showDeleteDialog(BuildContext context) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return Dialog(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)), // Rounded corners
            child: Container(
              width: ResponsiveHelper.isDesktop(context)
                  ? MediaQuery.of(context).size.width * 0.46
                  : 0,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.warning_amber_rounded,
                        color: Colors.red, size: 50), // Warning icon
                    SizedBox(height: 10),
                    Text(
                      "Delete Item?",
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "Are you sure you want to remove this item from your cart?",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                    ),
                    SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                Colors.grey[300], // Light color for cancel
                            foregroundColor: Colors.black, // Text color
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                          child: Text("Cancel"),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            Get.find<CartController>()
                                .removeFromCart(cartIndex, item: cart.item);
                            Navigator.of(context).pop();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red, // Red for delete
                            foregroundColor: Colors.white, // White text
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                          child: Text("Delete"),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    }

    double? startingPrice = _calculatePriceWithVariation(item: cart.item);
    double? endingPrice =
        _calculatePriceWithVariation(item: cart.item, isStartingPrice: false);
    String? variationText = _setupVariationText(cart: cart);
    String addOnText = _setupAddonsText(cart: cart) ?? '';
    double? discount = 0;
    if ((cart.item?.variations?.length ?? 0) > 0 &&
        cart.item!.variations!.isNotEmpty) {
      log("check kr variations ${cart.item?.variations}");
      discount = 0.0;
    } else {
      log("check kr variations ------------ ${cart.item?.variations}");

      discount = cart.item!.storeDiscount == 0
          ? cart.item!.discount
          : cart.item!.storeDiscount;
    }
    String? discountType =
        cart.item!.storeDiscount == 0 ? cart.item!.discountType : 'percent';
    String genericName = '';

    if (cart.item!.genericName != null && cart.item!.genericName!.isNotEmpty) {
      for (String name in cart.item!.genericName!) {
        genericName += name;
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeDefault),
      child: Slidable(
        enabled: false,
        key: UniqueKey(),
        endActionPane: ActionPane(
          motion: const ScrollMotion(),
          extentRatio: 0.2,
          children: [
            SlidableAction(
              onPressed: (context) {
                Get.find<CartController>()
                    .removeFromCart(cartIndex, item: cart.item);
              },
              backgroundColor: Theme.of(context).colorScheme.error,
              borderRadius: BorderRadius.horizontal(
                  right: Radius.circular(
                      Get.find<LocalizationController>().isLtr
                          ? Dimensions.radiusDefault
                          : 0),
                  left: Radius.circular(Get.find<LocalizationController>().isLtr
                      ? 0
                      : Dimensions.radiusDefault)),
              foregroundColor: Colors.white,
              icon: Icons.delete_outline,
            ),
          ],
        ),
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
            boxShadow: !ResponsiveHelper.isMobile(context)
                ? [const BoxShadow()]
                : [
                    const BoxShadow(
                      color: Colors.black12,
                      blurRadius: 5,
                      spreadRadius: 1,
                    )
                  ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius:
                          BorderRadius.circular(Dimensions.radiusDefault),
                      child: CustomImage(
                        image: '${cart.item!.imageFullUrl}',
                        height: ResponsiveHelper.isDesktop(context) ? 90 : 80,
                        width: ResponsiveHelper.isDesktop(context) ? 90 : 80,
                        fit: BoxFit.cover,
                      ),
                    ),
                    isAvailable
                        ? const SizedBox()
                        : Positioned(
                            top: 0,
                            left: 0,
                            bottom: 0,
                            right: 0,
                            child: Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(
                                      Dimensions.radiusSmall),
                                  color: Colors.black.withOpacity(0.6)),
                              child: Text('not_available_now_break'.tr,
                                  textAlign: TextAlign.center,
                                  style: robotoRegular.copyWith(
                                    color: Colors.white,
                                    fontSize: 8,
                                  )),
                            ),
                          ),
                  ],
                ),
                const SizedBox(width: Dimensions.paddingSizeSmall),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  cart.item!.name!,
                                  style: robotoMedium.copyWith(
                                      fontSize: Dimensions.fontSizeLarge),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(
                                  width: Dimensions.paddingSizeExtraSmall),
                              ((Get.find<SplashController>()
                                              .configModel!
                                              .moduleConfig!
                                              .module!
                                              .unit! &&
                                          cart.item!.unitType != null &&
                                          !Get.find<SplashController>()
                                              .getModuleConfig(
                                                  cart.item!.moduleType)
                                              .newVariation!) ||
                                      (Get.find<SplashController>()
                                              .configModel!
                                              .moduleConfig!
                                              .module!
                                              .vegNonVeg! &&
                                          Get.find<SplashController>()
                                              .configModel!
                                              .toggleVegNonVeg!))
                                  ? !Get.find<SplashController>()
                                          .configModel!
                                          .moduleConfig!
                                          .module!
                                          .unit!
                                      ? CustomAssetImageWidget(
                                          cart.item!.veg == 0
                                              ? Images.nonVegImage
                                              : Images.vegImage,
                                          height: 11,
                                          width: 11,
                                        )
                                      : SizedBox()
                                  : const SizedBox(),
                              SizedBox(
                                  width: cart.item!.isStoreHalalActive! &&
                                          cart.item!.isHalalItem!
                                      ? Dimensions.paddingSizeExtraSmall
                                      : 0),
                              cart.item!.isStoreHalalActive! &&
                                      cart.item!.isHalalItem!
                                  ? const CustomAssetImageWidget(
                                      Images.halalTag,
                                      height: 13,
                                      width: 13)
                                  : const SizedBox(),
                            ]),
                        (genericName.isNotEmpty)
                            ? Padding(
                                padding: const EdgeInsets.only(top: 2.0),
                                child: Row(children: [
                                  Flexible(
                                    child: Text(
                                      genericName,
                                      style: robotoMedium.copyWith(
                                        fontSize: Dimensions.fontSizeSmall,
                                        color: Theme.of(context).disabledColor,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ]),
                              )
                            : const SizedBox(),
                        const SizedBox(height: 2),
                        Wrap(children: [
                          Text(
                            '${PriceConverter.convertPrice(startingPrice, discount: discount, discountType: discountType)}'
                            '${endingPrice != null ? ' - ${PriceConverter.convertPrice(endingPrice, discount: discount, discountType: discountType)}' : ''}',
                            style: robotoBold.copyWith(
                                fontSize: Dimensions.fontSizeDefault),
                            textDirection: TextDirection.ltr,
                          ),
                          SizedBox(
                              width: discount! > 0
                                  ? Dimensions.paddingSizeExtraSmall
                                  : 0),
                          discount > 0
                              ? Text(
                                  '${PriceConverter.convertPrice(startingPrice)}'
                                  '${endingPrice != null ? ' - ${PriceConverter.convertPrice(endingPrice)}' : ''}',
                                  textDirection: TextDirection.ltr,
                                  style: robotoRegular.copyWith(
                                    color: Theme.of(context).disabledColor,
                                    decoration: TextDecoration.lineThrough,
                                    fontSize: Dimensions.fontSizeSmall,
                                  ),
                                )
                              : const SizedBox(),
                          cart.item?.weightz != null
                              ? Text(
                                  " (${cart.item?.weightz ?? ""} ${cart.item!.unitType ?? ''})",
                                  style: robotoMedium.copyWith(
                                      fontSize: 13,
                                      color: Theme.of(context).primaryColor),
                                )
                              : SizedBox()
                        ]),
                        cart.item!.isPrescriptionRequired!
                            ? Padding(
                                padding: EdgeInsets.symmetric(
                                    vertical:
                                        ResponsiveHelper.isDesktop(context)
                                            ? Dimensions.paddingSizeExtraSmall
                                            : 2),
                                child: Text(
                                  '* ${'prescription_required'.tr}',
                                  style: robotoRegular.copyWith(
                                      fontSize: Dimensions.fontSizeExtraSmall,
                                      color:
                                          Theme.of(context).colorScheme.error),
                                ),
                              )
                            : const SizedBox(),
                        addOnText.isNotEmpty
                            ? Padding(
                                padding: const EdgeInsets.only(
                                    top: Dimensions.paddingSizeExtraSmall),
                                child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('${'addons'.tr}: ',
                                          style: robotoMedium.copyWith(
                                              fontSize:
                                                  Dimensions.fontSizeSmall)),
                                      Flexible(
                                          child: Text(
                                        addOnText,
                                        style: robotoRegular.copyWith(
                                            fontSize: Dimensions.fontSizeSmall,
                                            color: Theme.of(context)
                                                .disabledColor),
                                      )),
                                    ]),
                              )
                            : const SizedBox(),
                        variationText!.isNotEmpty
                            ? Padding(
                                padding: const EdgeInsets.only(
                                    top: Dimensions.paddingSizeExtraSmall),
                                child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('${'variations'.tr}: ',
                                          style: robotoMedium.copyWith(
                                              fontSize:
                                                  Dimensions.fontSizeSmall)),
                                      Flexible(
                                          child: Text(
                                        variationText,
                                        style: robotoRegular.copyWith(
                                            fontSize: Dimensions.fontSizeSmall,
                                            color: Theme.of(context)
                                                .disabledColor),
                                      )),
                                    ]),
                              )
                            : const SizedBox(),
                      ]),
                ),
                Container(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child:
                        GetBuilder<CartController>(builder: (cartController) {
                      return Padding(
                        padding: const EdgeInsets.only(
                            top: Dimensions.paddingSizeExtraSmall),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              QuantityButton(
                                onTap: cartController.isLoading
                                    ? null
                                    : () {
                                        if (cart.quantity! > 1) {
                                          Get.find<CartController>()
                                              .setQuantity(
                                                  false,
                                                  cartIndex,
                                                  cart.stock,
                                                  cart.quantityLimit);
                                        } else {
                                          Get.find<CartController>()
                                              .removeFromCart(cartIndex,
                                                  item: cart.item);
                                        }
                                      },
                                isIncrement: false,
                                color: Colors.green,
                                showRemoveIcon: cart.quantity! == 1,
                              ),
                              Text(
                                cart.quantity.toString(),
                                style: robotoMedium.copyWith(
                                    fontSize: Dimensions.fontSizeExtraLarge),
                              ),
                              QuantityButton(
                                  onTap: cartController.isLoading
                                      ? null
                                      : () {
                                          Get.find<CartController>()
                                              .forcefullySetModule(
                                                  Get.find<CartController>()
                                                      .cartList[0]
                                                      .item!
                                                      .moduleId!);
                                          Get.find<CartController>()
                                              .setQuantity(
                                                  true,
                                                  cartIndex,
                                                  cart.stock,
                                                  cart.quantityLimit);
                                        },
                                  isIncrement: true,
                                  color: Colors.green
                                  //  cartController.isLoading
                                  //     ? Theme.of(context).disabledColor
                                  //     : null,
                                  )
                            ]),
                            cart.quantity! > 1
                                ? const SizedBox(
                                    height: 10,
                                  )
                                : const SizedBox(
                                    height: 0,
                                  ),
                            cart.quantity! > 1
                                ? QuantityButton(
                                    onTap: cartController.isLoading
                                        ? null
                                        : () {
                                            showDeleteDialog(context);
                                          },
                                    isIncrement: false,
                                    color: Colors.green,
                                    showRemoveIcon: true,
                                  )
                                : const SizedBox(),
                          ],
                        ),
                      );
                    }),
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  double? _calculatePriceWithVariation(
      {required Item? item, bool isStartingPrice = true}) {
    double? startingPrice;
    double? endingPrice;
    bool newVariation = Get.find<SplashController>()
            .getModuleConfig(item!.moduleType)
            .newVariation ??
        false;

    if (item.variations!.isNotEmpty && !newVariation) {
      List<double?> priceList = [];
      for (var variation in item.variations!) {
        priceList.add(variation.afterdiscountpackprize.toDouble()!);
      }
      priceList.sort((a, b) => a!.compareTo(b!));
      startingPrice = priceList[0];
      if (priceList[0]! < priceList[priceList.length - 1]!) {
        endingPrice = priceList[priceList.length - 1];
      }
    } else {
      startingPrice = item.price;
    }
    if (isStartingPrice) {
      return startingPrice;
    } else {
      return endingPrice;
    }
  }

  String? _setupVariationText({required CartModel cart}) {
    String? variationText = '';

    if (Get.find<SplashController>()
        .getModuleConfig(cart.item!.moduleType)
        .newVariation!) {
      if (cart.foodVariations!.isNotEmpty) {
        for (int index = 0; index < cart.foodVariations!.length; index++) {
          if (cart.foodVariations![index].contains(true)) {
            variationText =
                '${variationText!}${variationText.isNotEmpty ? ', ' : ''}${cart.item!.foodVariations![index].name} (';
            for (int i = 0; i < cart.foodVariations![index].length; i++) {
              if (cart.foodVariations![index][i]!) {
                variationText =
                    '${variationText!}${variationText.endsWith('(') ? '' : ', '}${cart.item!.foodVariations![index].variationValues![i].level}';
              }
            }
            variationText = '${variationText!})';
          }
        }
      }
    } else {
      if (cart.variation!.isNotEmpty) {
        List<String> variationTypes = cart.variation![0].type!.split('-');
        if (variationTypes.length == cart.item!.choiceOptions!.length) {
          int index0 = 0;
          for (var choice in cart.item!.choiceOptions!) {
            variationText =
                '${variationText!}${(index0 == 0) ? '' : ',  '}${choice.title} - ${variationTypes[index0]}';
            index0 = index0 + 1;
          }
        } else {
          variationText = cart.item!.variations![0].type;
        }
      }
    }
    return variationText;
  }

  String? _setupAddonsText({required CartModel cart}) {
    String addOnText = '';
    int index0 = 0;
    List<int?> ids = [];
    List<int?> qtys = [];
    for (var addOn in cart.addOnIds!) {
      ids.add(addOn.id);
      qtys.add(addOn.quantity);
    }
    for (var addOn in cart.item!.addOns!) {
      if (ids.contains(addOn.id)) {
        addOnText =
            '$addOnText${(index0 == 0) ? '' : ',  '}${addOn.name} (${qtys[index0]})';
        index0 = index0 + 1;
      }
    }
    return addOnText;
  }
}
