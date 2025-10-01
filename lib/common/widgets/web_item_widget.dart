import 'dart:developer';

import 'package:zapitly_store_at_door/common/widgets/cart_count_view.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_favourite_widget.dart';
import 'package:zapitly_store_at_door/common/widgets/hover/on_hover.dart';
import 'package:zapitly_store_at_door/common/widgets/hover/text_hover.dart';
import 'package:zapitly_store_at_door/features/favourite/controllers/favourite_controller.dart';
import 'package:zapitly_store_at_door/features/item/controllers/item_controller.dart';
import 'package:zapitly_store_at_door/features/splash/controllers/splash_controller.dart';
import 'package:zapitly_store_at_door/features/item/domain/models/item_model.dart';
import 'package:zapitly_store_at_door/common/models/module_model.dart';
import 'package:zapitly_store_at_door/features/store/domain/models/store_model.dart';
import 'package:zapitly_store_at_door/features/store/screens/sco_helper_file.dart';
import 'package:zapitly_store_at_door/helper/date_converter.dart';
import 'package:zapitly_store_at_door/helper/price_converter.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/helper/route_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/util/styles.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_image.dart';
import 'package:zapitly_store_at_door/common/widgets/discount_tag.dart';
import 'package:zapitly_store_at_door/common/widgets/not_available_widget.dart';
import 'package:zapitly_store_at_door/common/widgets/organic_tag.dart';
import 'package:zapitly_store_at_door/common/widgets/rating_bar.dart';
import 'package:zapitly_store_at_door/features/store/screens/store_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class WebItemWidget extends StatelessWidget {
  final Item? item;
  final Store? store;
  final bool isStore;
  final int index;
  final String? storename;
  final int? length;
  final bool inStore;
  final bool isCampaign;
  final bool isFeatured;
  final bool fromCartSuggestion;
  const WebItemWidget(
      {super.key,
      required this.item,
      required this.isStore,
      required this.store,
      required this.index,
      required this.length,
      this.storename,
      this.inStore = false,
      this.isCampaign = false,
      this.isFeatured = false,
      this.fromCartSuggestion = false});

  @override
  Widget build(BuildContext context) {
    bool desktop = ResponsiveHelper.isDesktop(context);
    double? discount;
    String? discountType;
    bool isAvailable;
    String genericName = '';

    // Helper method to update SEO for store navigation
    void _updateStoreSEO(Store store) {
      String description =
          'Order from ${store.name ?? 'this store'} and get fast delivery to your door. ';

      if (store.address != null && store.address!.isNotEmpty) {
        description += 'Located at ${store.address}. ';
      }

      if (store.delivery == true) {
        description += 'Delivery available. ';
      }
      if (store.takeAway == true) {
        description += 'Takeaway available. ';
      }

      if (store.avgRating != null && store.avgRating! > 0) {
        description += 'Rated ${store.avgRating!.toStringAsFixed(1)} stars. ';
      }

      String storeUrl = '${AppConstants.webHostedUrl}/store/${store.id}';

      // SEOHelper.updateStorePageSEO(
      //   storeName: store.name ?? 'Store',
      //   storeDescription: description,
      //   storeImage: store.logoFullUrl,
      //   storeUrl: storeUrl,
      //   rating: store.avgRating?.toDouble(),
      //   address: store.address,
      // );

      log('SEO updated for store: ${store.name}');
    }

    // Helper method to update SEO for item navigation
    void _updateItemSEO(Item item) {
      String description =
          'Buy ${item.name ?? 'this product'} online and get it delivered fast. ';

      if (item.description != null && item.description!.isNotEmpty) {
        description += '${item.description} ';
      }

      if (item.storeName != null && item.storeName!.isNotEmpty) {
        description += 'Available at ${item.storeName}. ';
      }

      if (item.avgRating != null && item.avgRating! > 0) {
        description += 'Rated ${item.avgRating!.toStringAsFixed(1)} stars. ';
      }

      String itemUrl = '${AppConstants.webHostedUrl}/item/${item.id}';

      // SEOHelper.updateProductPageSEO(
      //   productName: item.name ?? 'Product',
      //   productDescription: description,
      //   productImage: item.imageFullUrl,
      //   productUrl: itemUrl,
      //   price: item.price?.toDouble(),
      //   currency: 'USD', // You can modify this based on your app's currency
      //   rating: item.avgRating?.toDouble(),
      // );

      log('SEO updated for item: ${item.name}');
    }

    if (!isStore &&
        item!.genericName != null &&
        item!.genericName!.isNotEmpty) {
      for (String name in item!.genericName!) {
        genericName += name;
      }
    }
    if (isStore) {
      if (item?.variations != null && item!.variations!.isNotEmpty) {
        discount = 0.0;
      } else {
        discount = store!.discount != null ? store!.discount!.discount : 0;
      }
      discountType =
          store!.discount != null ? store!.discount!.discountType : 'percent';
      isAvailable = store!.open == 1 && store!.active!;
    } else {
      if (item?.variations != null && item!.variations!.isNotEmpty) {
        discount = 0.0;
      } else {
        discount = (item!.storeDiscount == 0 || isCampaign)
            ? item!.discount
            : item!.storeDiscount;
      }
      discountType = (item!.storeDiscount == 0 || isCampaign)
          ? item!.discountType
          : 'percent';
      isAvailable = DateConverter.isAvailable(
          item!.availableTimeStarts, item!.availableTimeEnds);
    }

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextHover(builder: (hovered) {
        return InkWell(
          onTap: () {
            if (isStore) {
              if (store != null) {
                // Update SEO for store page
                _updateStoreSEO(store!);

                if (isFeatured &&
                    Get.find<SplashController>().moduleList != null) {
                  for (ModuleModel module
                      in Get.find<SplashController>().moduleList!) {
                    if (module.id == store!.moduleId) {
                      Get.find<SplashController>().setModule(module);
                      break;
                    }
                  }
                }
                Get.toNamed(
                  RouteHelper.getStoreRoute(
                      id: store!.id, page: isFeatured ? 'module' : 'item'),
                  arguments: StoreScreen(store: store, fromModule: isFeatured),
                );
              }
            } else {
              if (item != null) {
                // Update SEO for item page
                _updateItemSEO(item!);
              }

              if (isFeatured &&
                  Get.find<SplashController>().moduleList != null) {
                for (ModuleModel module
                    in Get.find<SplashController>().moduleList!) {
                  if (module.id == item!.moduleId) {
                    Get.find<SplashController>().setModule(module);
                    break;
                  }
                }
              }
              Get.find<ItemController>().navigateToItemPage(item, context,
                  storename: storename,
                  inStore: inStore,
                  isCampaign: isCampaign);
            }
          },
          borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
          child: OnHover(
            isItem: true,
            child: Stack(
              children: [
                Container(
                  margin: ResponsiveHelper.isDesktop(context)
                      ? null
                      : const EdgeInsets.only(
                          bottom: Dimensions.paddingSizeSmall),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                    color: Theme.of(context).cardColor,
                    border: Border.all(
                        color:
                            Theme.of(context).disabledColor.withOpacity(0.1)),
                  ),
                  padding: const EdgeInsets.all(1),
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                            child: Column(children: [
                          Stack(children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                  Dimensions.paddingSizeLarge,
                                  Dimensions.paddingSizeLarge,
                                  Dimensions.paddingSizeLarge,
                                  0),
                              child: ClipRRect(
                                borderRadius: const BorderRadius.only(
                                    topLeft:
                                        Radius.circular(Dimensions.radiusSmall),
                                    topRight: Radius.circular(
                                        Dimensions.radiusSmall)),
                                child: CustomImage(
                                  isHovered: hovered,
                                  image:
                                      '${isStore ? store != null ? store!.logoFullUrl : '' : item!.imageFullUrl}',
                                  height: desktop
                                      ? 120
                                      : length == null
                                          ? 100
                                          : 65,
                                  width: desktop
                                      ? isStore
                                          ? 275
                                          : 300
                                      : 80,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            DiscountTag(
                              discount: discount,
                              discountType: discountType,
                              freeDelivery:
                                  isStore ? store!.freeDelivery : false,
                            ),
                            !isStore
                                ? OrganicTag(
                                    item: item!,
                                    placeInImage: false,
                                    placeTop: false)
                                : const SizedBox(),
                            isAvailable
                                ? const SizedBox()
                                : NotAvailableWidget(isStore: isStore),
                          ]),
                          const SizedBox(width: Dimensions.paddingSizeSmall),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(
                                  Dimensions.paddingSizeExtraSmall),
                              child: SizedBox(
                                width: desktop
                                    ? isStore
                                        ? 275
                                        : 219
                                    : 80,
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.max,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Wrap(
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    isStore
                                                        ? store!.name!
                                                        : item!.name!,
                                                    style: robotoMedium.copyWith(
                                                        fontSize: Dimensions
                                                            .fontSizeExtraSmall),
                                                    maxLines: desktop ? 1 : 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                                // item!.stock == 0
                                                ((item!.stock ==
                                                            0) &&
                                                        (item!.variations ==
                                                                null ||
                                                            item!.variations!
                                                                .isEmpty ||
                                                            item!.variations!
                                                                .every((v) =>
                                                                    v.stock ==
                                                                    0)))
                                                    ? Container(
                                                        decoration: BoxDecoration(
                                                            color: const Color
                                                                .fromRGBO(229,
                                                                115, 115, 1),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        10)),
                                                        child: const Padding(
                                                          padding:
                                                              EdgeInsets.all(
                                                                  2.0),
                                                          child: Text(
                                                            "Out of Stock",
                                                            style: TextStyle(
                                                                color: Colors
                                                                    .white,
                                                                fontSize: 12),
                                                          ),
                                                        ))
                                                    : const SizedBox(),
                                              ],
                                            ),
                                            const SizedBox(
                                                width: Dimensions
                                                    .paddingSizeExtraSmall),
                                            (Get.find<SplashController>()
                                                        .configModel!
                                                        .moduleConfig!
                                                        .module!
                                                        .vegNonVeg! &&
                                                    Get.find<SplashController>()
                                                        .configModel!
                                                        .toggleVegNonVeg!)
                                                ? Image.asset(
                                                    item != null &&
                                                            item!.veg == 0
                                                        ? Images.nonVegImage
                                                        : Images.vegImage,
                                                    height: 10,
                                                    width: 10,
                                                    fit: BoxFit.contain)
                                                : const SizedBox(),
                                          ]),
                                      SizedBox(
                                          height: isStore
                                              ? Dimensions.paddingSizeExtraSmall
                                              : 0),
                                      (genericName.isNotEmpty)
                                          ? Padding(
                                              padding: const EdgeInsets.only(
                                                  bottom: 5.0),
                                              child: Text(
                                                genericName,
                                                style: robotoRegular.copyWith(
                                                  fontSize: Dimensions
                                                      .fontSizeOverSmall,
                                                  color: Theme.of(context)
                                                      .disabledColor,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            )
                                          : const SizedBox(),
                                      (isStore
                                              ? store!.address != null
                                              : item!.storeName != null)
                                          ? Text(
                                              isStore
                                                  ? store!.address ?? ''
                                                  : item!.storeName ?? '',
                                              style: robotoRegular.copyWith(
                                                fontWeight: FontWeight.w300,
                                                fontSize: Dimensions
                                                    .fontSizeOverSmall,
                                                color: isStore
                                                    ? Theme.of(context)
                                                        .disabledColor
                                                    : Theme.of(context)
                                                        .primaryColor,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            )
                                          : const SizedBox(),
                                      SizedBox(
                                          height: ((desktop || isStore) &&
                                                  (isStore
                                                      ? store!.address != null
                                                      : item!.storeName !=
                                                          null))
                                              ? 5
                                              : 0),
                                      isStore
                                          ? RatingBar(
                                              rating: isStore
                                                  ? store!.avgRating
                                                  : item!.avgRating,
                                              size: desktop ? 15 : 12,
                                              ratingCount: isStore
                                                  ? store!.ratingCount
                                                  : item!.ratingCount,
                                            )
                                          : Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                // Price and Discount Section
                                                Row(
                                                  children: [
                                                    Text(
                                                      PriceConverter
                                                          .convertPrice(
                                                        item!.price,
                                                        discount: discount,
                                                        discountType:
                                                            discountType,
                                                      ),
                                                      style:
                                                          robotoMedium.copyWith(
                                                        fontSize: Dimensions
                                                            .fontSizeExtraSmall,
                                                      ),
                                                      textDirection:
                                                          TextDirection.ltr,
                                                    ),
                                                    SizedBox(
                                                      width: discount! > 0
                                                          ? Dimensions
                                                              .paddingSizeExtraSmall
                                                          : 0,
                                                    ),
                                                    discount > 0
                                                        ? Text(
                                                            PriceConverter
                                                                .convertPrice(
                                                                    item!
                                                                        .price),
                                                            style: robotoMedium
                                                                .copyWith(
                                                              fontSize: Dimensions
                                                                  .fontSizeOverSmall,
                                                              color: Theme.of(
                                                                      context)
                                                                  .disabledColor,
                                                              decoration:
                                                                  TextDecoration
                                                                      .lineThrough,
                                                            ),
                                                            textDirection:
                                                                TextDirection
                                                                    .ltr,
                                                          )
                                                        : const SizedBox(),
                                                    (Get.find<SplashController>()
                                                                .configModel!
                                                                .moduleConfig!
                                                                .module!
                                                                .unit! &&
                                                            item != null &&
                                                            item!.unitType !=
                                                                null)
                                                        ? Text(
                                                            ' (${item?.weightz ?? ""} ${item!.unitType ?? ''})',
                                                            style: robotoRegular
                                                                .copyWith(
                                                              fontSize: Dimensions
                                                                  .fontSizeExtraSmall,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              color: Colors
                                                                  .green, // Set card color to green
                                                            ),
                                                          )
                                                        : const SizedBox(),
                                                  ],
                                                ),
                                                const SizedBox(
                                                    width:
                                                        10), // Spacer between sections

                                                // Rating Section
                                                Container(
                                                  width: 30,
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    vertical: 3,
                                                    horizontal: 3,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: Theme.of(context)
                                                        .primaryColor
                                                        .withOpacity(0.10),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            50),
                                                  ),
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Icon(
                                                        Icons.star,
                                                        color: Theme.of(context)
                                                            .primaryColor,
                                                        size: 12,
                                                      ),
                                                      // const SizedBox(
                                                      //     width: Dimensions
                                                      //         .paddingSizeExtraSmall),
                                                      Text(
                                                        item!.ratingCount
                                                            .toString(),
                                                        style: robotoRegular
                                                            .copyWith(
                                                          fontSize: Dimensions
                                                              .fontSizeOverSmall,
                                                          color:
                                                              Theme.of(context)
                                                                  .primaryColor,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Spacer(),
                                                // Cart View Section
                                                CartCountView(
                                                  item: item!,
                                                  index: index,
                                                ),
                                              ],
                                            )
                                    ]),
                              ),
                            ),
                          ),
                        ])),
                      ]),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: GetBuilder<FavouriteController>(
                      builder: (favouriteController) {
                    bool isWished = isStore
                        ? favouriteController.wishStoreIdList
                            .contains(store!.id)
                        : favouriteController.wishItemIdList.contains(item!.id);
                    return CustomFavouriteWidget(
                      isWished: isWished,
                      isStore: isStore,
                      store: store,
                      item: item,
                    );
                  }),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
