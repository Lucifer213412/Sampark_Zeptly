import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:zapitly_store_at_door/common/widgets/add_favourite_view.dart';
import 'package:zapitly_store_at_door/common/widgets/cart_count_view.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_asset_image_widget.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_image.dart';
import 'package:zapitly_store_at_door/common/widgets/discount_tag.dart';
import 'package:zapitly_store_at_door/common/widgets/hover/on_hover.dart';
import 'package:zapitly_store_at_door/common/widgets/hover/text_hover.dart';
import 'package:zapitly_store_at_door/common/widgets/not_available_widget.dart';
import 'package:zapitly_store_at_door/common/widgets/organic_tag.dart';
import 'package:zapitly_store_at_door/features/item/controllers/item_controller.dart';
import 'package:zapitly_store_at_door/features/item/domain/models/item_model.dart';
import 'package:zapitly_store_at_door/features/splash/controllers/splash_controller.dart';
import 'package:zapitly_store_at_door/features/store/screens/sco_helper_file.dart';
import 'package:zapitly_store_at_door/helper/price_converter.dart';
import 'package:zapitly_store_at_door/helper/route_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/common/widgets/title_widget.dart';
import 'package:zapitly_store_at_door/common/widgets/card_design/item_card.dart';
import 'package:zapitly_store_at_door/features/home/widgets/web/widgets/arrow_icon_button.dart';
import 'package:zapitly_store_at_door/util/styles.dart';

class WebSpecialOfferView extends StatefulWidget {
  final bool isFood;
  final bool isShop;
  const WebSpecialOfferView(
      {super.key, required this.isFood, required this.isShop});

  @override
  State<WebSpecialOfferView> createState() => _WebSpecialOfferViewState();
}

class _WebSpecialOfferViewState extends State<WebSpecialOfferView> {
  ScrollController scrollController = ScrollController();
  bool showBackButton = false;
  bool showForwardButton = false;
  bool isFirstTime = true;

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
  //           'Buy ${item.name ?? 'product'} online from ${items[i]?.storeName ?? 'store'}',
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
    scrollController.addListener(_checkScrollPosition);
    super.initState();
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  void _checkScrollPosition() {
    setState(() {
      if (scrollController.position.pixels <= 0) {
        showBackButton = false;
      } else {
        showBackButton = true;
      }

      if (scrollController.position.pixels >=
          scrollController.position.maxScrollExtent) {
        showForwardButton = false;
      } else {
        showForwardButton = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ItemController>(builder: (itemController) {
      List<Item>? discountedItemList = itemController.discountedItemList;

      log("the items ${discountedItemList}");
      if (discountedItemList != null &&
          discountedItemList.length > 5 &&
          isFirstTime) {
        showForwardButton = true;
        isFirstTime = false;
      }

      return discountedItemList != null
          ? discountedItemList.isNotEmpty
              ? Stack(children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: Dimensions.paddingSizeDefault),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).disabledColor.withOpacity(0.1),
                        borderRadius:
                            BorderRadius.circular(Dimensions.radiusSmall),
                      ),
                      child: Column(children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: Dimensions.paddingSizeExtremeLarge,
                              vertical: Dimensions.paddingSizeExtraSmall),
                          child: TitleWidget(
                            title: 'special_offer'.tr,
                            image: Images.discountOfferIcon,
                            onTap: () => Get.toNamed(
                                RouteHelper.getPopularItemRoute(false, true)),
                          ),
                        ),
                        SizedBox(
                          height: 285,
                          width: Get.width,
                          child: Builder(builder: (context) {
                            // injectProductsMetaTags(
                            //   discountedItemList,
                            //   prefix: "Special offer",
                            // );
                            return ListView.builder(
                              controller: scrollController,

                              // physics: NeverScrollableScrollPhysics(),
                              scrollDirection: Axis.horizontal,
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.only(
                                  left: Dimensions.paddingSizeExtraLarge),
                              itemCount: discountedItemList.length,
                              itemBuilder: (context, index) {
                                return OnHover(
                                  isItem: true,
                                  child: TextHover(builder: (hovered) {
                                    return InkWell(
                                      onTap: () => Get.find<ItemController>()
                                          .navigateToItemPage(
                                              storename:
                                                  discountedItemList[index]
                                                      .storeName,
                                              discountedItemList[index],
                                              context),
                                      child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Container(
                                          width: 210,
                                          height: 285,
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                                color: Colors.grey, width: 0.3),
                                            borderRadius: BorderRadius.circular(
                                                Dimensions.radiusSmall),
                                            color: Theme.of(context).cardColor,
                                          ),
                                          child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: Stack(children: [
                                                    Padding(
                                                      padding: const EdgeInsets
                                                          .fromLTRB(
                                                          Dimensions
                                                              .paddingSizeExtraLarge,
                                                          Dimensions
                                                              .paddingSizeExtraLarge,
                                                          Dimensions
                                                              .paddingSizeExtraLarge,
                                                          Dimensions
                                                              .paddingSizetooLarge),
                                                      child: ClipRRect(
                                                        borderRadius:
                                                            const BorderRadius
                                                                .all(
                                                                Radius.circular(
                                                                    Dimensions
                                                                        .radiusSmall)),
                                                        child: CustomImage(
                                                          isHovered: hovered,
                                                          image:
                                                              '${discountedItemList[index].imageFullUrl}',
                                                          fit: BoxFit.cover,
                                                          width:
                                                              double.infinity,
                                                          height:
                                                              double.infinity,
                                                        ),
                                                      ),
                                                    ),
                                                    AddFavouriteView(
                                                      top: 10,
                                                      right: 10,
                                                      item: Item(
                                                          id: discountedItemList[
                                                                  index]
                                                              .id),
                                                    ),
                                                    DiscountTag(
                                                      discount: Get.find<
                                                              ItemController>()
                                                          .getDiscount(
                                                              discountedItemList[
                                                                  index]),
                                                      discountType: Get.find<
                                                              ItemController>()
                                                          .getDiscountType(
                                                              discountedItemList[
                                                                  index]),
                                                    ),
                                                    Positioned(
                                                      bottom: 0,
                                                      left: 0,
                                                      right: 0,
                                                      child: Padding(
                                                        padding: const EdgeInsets
                                                            .symmetric(
                                                            horizontal: Dimensions
                                                                .paddingSizeDefault),
                                                        child: Stack(
                                                          clipBehavior:
                                                              Clip.none,
                                                          children: [
                                                            Container(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .all(
                                                                      Dimensions
                                                                          .paddingSizeSmall),
                                                              decoration:
                                                                  BoxDecoration(
                                                                borderRadius: const BorderRadius
                                                                    .only(
                                                                    topLeft: Radius.circular(
                                                                        Dimensions
                                                                            .radiusDefault),
                                                                    topRight: Radius.circular(
                                                                        Dimensions
                                                                            .radiusDefault)),
                                                                color: Theme.of(
                                                                        context)
                                                                    .cardColor,
                                                                boxShadow: [
                                                                  BoxShadow(
                                                                      color: Colors
                                                                          .grey
                                                                          .withOpacity(
                                                                              0.2),
                                                                      spreadRadius:
                                                                          1,
                                                                      blurRadius:
                                                                          5,
                                                                      offset:
                                                                          const Offset(
                                                                              0,
                                                                              1.2))
                                                                ],
                                                              ),
                                                              child: Column(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .center,
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .spaceBetween,
                                                                children: [
                                                                  Text(
                                                                      discountedItemList[
                                                                              index]
                                                                          .name!,
                                                                      style:
                                                                          robotoBold,
                                                                      maxLines:
                                                                          1,
                                                                      overflow:
                                                                          TextOverflow
                                                                              .ellipsis),
                                                                  Row(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .center,
                                                                      children: [
                                                                        Icon(
                                                                            Icons
                                                                                .star,
                                                                            size:
                                                                                15,
                                                                            color:
                                                                                Theme.of(context).primaryColor),
                                                                        const SizedBox(
                                                                            width:
                                                                                Dimensions.paddingSizeExtraSmall),
                                                                        Text(
                                                                            discountedItemList[index].avgRating!.toStringAsFixed(
                                                                                1),
                                                                            style:
                                                                                robotoRegular),
                                                                        const SizedBox(
                                                                            width:
                                                                                Dimensions.paddingSizeExtraSmall),
                                                                        Text(
                                                                            "(${discountedItemList[index].ratingCount})",
                                                                            style:
                                                                                robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor)),
                                                                      ]),
                                                                  Row(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .center,
                                                                      children: [
                                                                        discountedItemList[index].discount! >
                                                                                0
                                                                            ? Flexible(
                                                                                child: Text(
                                                                                    PriceConverter.convertPrice(
                                                                                      Get.find<ItemController>().getStartingPrice(discountedItemList[index]),
                                                                                    ),
                                                                                    style: robotoRegular.copyWith(
                                                                                      fontSize: Dimensions.fontSizeExtraSmall,
                                                                                      color: Theme.of(context).disabledColor,
                                                                                      decoration: TextDecoration.lineThrough,
                                                                                    )))
                                                                            : const SizedBox(),
                                                                        SizedBox(
                                                                            width: discountedItemList[index].discount! > 0
                                                                                ? Dimensions.paddingSizeExtraSmall
                                                                                : 0),
                                                                        Text(
                                                                          PriceConverter
                                                                              .convertPrice(
                                                                            Get.find<ItemController>().getStartingPrice(discountedItemList[index]),
                                                                            discount:
                                                                                discountedItemList[index].discount,
                                                                            discountType:
                                                                                discountedItemList[index].discountType,
                                                                          ),
                                                                          style:
                                                                              robotoMedium,
                                                                          textDirection:
                                                                              TextDirection.ltr,
                                                                        ),
                                                                        (Get.find<SplashController>().configModel!.moduleConfig!.module!.unit! &&
                                                                                discountedItemList[index].unitType != null)
                                                                            ? Text(
                                                                                ' (${discountedItemList[index].weightz ?? ""} ${discountedItemList[index].unitType ?? ''})',
                                                                                style: robotoRegular.copyWith(
                                                                                  fontSize: Dimensions.fontSizeExtraSmall,
                                                                                  fontWeight: FontWeight.bold,
                                                                                  color: Colors.green, // Set card color to green
                                                                                ),
                                                                              )
                                                                            : const SizedBox(),
                                                                      ]),
                                                                ],
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ]),
                                                ),
                                              ]),
                                        ),
                                      ),
                                    );
                                  }),
                                );
                              },
                            );
                          }),
                        ),
                      ]),
                    ),
                  ),
                ])
              : Container(
                  // height: 200,
                  // width: 200,
                  // color: Colors.amber,
                  )
          : WebItemShimmerView(itemController: itemController);
    });
  }
}

class WebItemShimmerView extends StatelessWidget {
  final ItemController itemController;
  final bool isPopularItem;
  const WebItemShimmerView(
      {super.key, required this.itemController, this.isPopularItem = false});

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      duration: const Duration(seconds: 2),
      enabled: true,
      child: Stack(children: [
        Padding(
          padding: const EdgeInsets.symmetric(
              vertical: Dimensions.paddingSizeDefault),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).disabledColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
            ),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: Dimensions.paddingSizeExtraLarge,
                    vertical: Dimensions.paddingSizeExtremeLarge),
                child: TitleWidget(
                  title: isPopularItem
                      ? 'most_popular_items'.tr
                      : 'special_offer'.tr,
                  image: isPopularItem
                      ? Images.mostPopularIcon
                      : Images.discountOfferIcon,
                ),
              ),
              SizedBox(
                height: 285,
                width: Get.width,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(
                      left: Dimensions.paddingSizeExtraLarge),
                  itemCount: 6,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(
                          bottom: Dimensions.paddingSizeExtraLarge,
                          right: Dimensions.paddingSizeDefault,
                          top: Dimensions.paddingSizeExtraSmall),
                      child: Container(
                        height: 285,
                        width: 200,
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius:
                              BorderRadius.circular(Dimensions.radiusLarge),
                        ),
                        child: Column(children: [
                          Container(
                            height: 150,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius:
                                  BorderRadius.circular(Dimensions.radiusLarge),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(
                                Dimensions.paddingSizeSmall),
                            child: Column(children: [
                              Container(
                                height: 20,
                                width: 100,
                                color: Colors.grey[300],
                              ),
                              const SizedBox(
                                  height: Dimensions.paddingSizeSmall),
                              Container(
                                height: 20,
                                width: 200,
                                color: Colors.grey[300],
                              ),
                              const SizedBox(
                                  height: Dimensions.paddingSizeSmall),
                              Container(
                                height: 20,
                                width: 100,
                                color: Colors.grey[300],
                              ),
                            ]),
                          ),
                        ]),
                      ),
                    );
                  },
                ),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}
