import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zapitly_store_at_door/common/widgets/add_favourite_view.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_image.dart';
import 'package:zapitly_store_at_door/common/widgets/discount_tag.dart';
import 'package:zapitly_store_at_door/common/widgets/hover/on_hover.dart';
import 'package:zapitly_store_at_door/common/widgets/hover/text_hover.dart';
import 'package:zapitly_store_at_door/features/item/controllers/item_controller.dart';
import 'package:zapitly_store_at_door/features/splash/controllers/splash_controller.dart';
import 'package:zapitly_store_at_door/features/item/domain/models/item_model.dart';
import 'package:zapitly_store_at_door/features/home/widgets/web/web_special_offer_view_widget.dart';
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

class WebMostPopularItemViewWidget extends StatefulWidget {
  final bool isFood;
  final bool isShop;
  const WebMostPopularItemViewWidget(
      {super.key, required this.isFood, required this.isShop});

  @override
  State<WebMostPopularItemViewWidget> createState() =>
      _WebMostPopularItemViewWidgetState();
}

class _WebMostPopularItemViewWidgetState
    extends State<WebMostPopularItemViewWidget> {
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
    bool isShop = Get.find<SplashController>().module != null &&
        Get.find<SplashController>().module!.moduleType.toString() ==
            AppConstants.ecommerce;

    return GetBuilder<ItemController>(builder: (itemController) {
      List<Item>? itemList = itemController.popularItemList;

      if (itemList != null && itemList.length > 5 && isFirstTime) {
        showForwardButton = true;
        isFirstTime = false;
      }

      return itemList != null
          ? itemList.isNotEmpty
              ? Stack(children: [
                  Container(
                    margin: const EdgeInsets.only(
                        top: Dimensions.paddingSizeLarge,
                        bottom: Dimensions.paddingSizeLarge),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withOpacity(0.1),
                      borderRadius:
                          BorderRadius.circular(Dimensions.radiusSmall),
                    ),
                    child: Column(children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: Dimensions.paddingSizeExtraLarge,
                            vertical: Dimensions.paddingSizeExtraSmall),
                        child: TitleWidget(
                          title: isShop
                              ? 'most_popular_products'.tr
                              : 'most_popular_items'.tr,
                          image: Images.mostPopularIcon,
                          onTap: () => Get.toNamed(
                              RouteHelper.getPopularItemRoute(true, false)),
                        ),
                      ),
                      SizedBox(
                        height: 300,
                        width: Get.width,
                        child: Builder(builder: (context) {
                          // injectProductsMetaTags(
                          //   itemList,
                          //   prefix: "Most popular",
                          // );
                          return ListView.builder(
                            controller: scrollController,
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.only(
                                left: Dimensions.paddingSizeExtraLarge),
                            itemCount: itemList.length,
                            itemBuilder: (context, index) {
                              return Padding(
                                  padding: const EdgeInsets.only(
                                      bottom: Dimensions.paddingSizeExtraLarge,
                                      right: Dimensions.paddingSizeDefault,
                                      top: Dimensions.paddingSizeExtraSmall),
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                        left: index == 0
                                            ? 0
                                            : Dimensions.paddingSizeDefault),
                                    child: OnHover(
                                      isItem: true,
                                      child: TextHover(builder: (hovered) {
                                        return InkWell(
                                          onTap: () =>
                                              Get.find<ItemController>()
                                                  .navigateToItemPage(
                                                      storename: itemList[index]
                                                          .storeName,
                                                      itemList[index],
                                                      context),
                                          child: Container(
                                            width: 210,
                                            height: 285,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      Dimensions.radiusSmall),
                                              color:
                                                  Theme.of(context).cardColor,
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
                                                                .paddingSizemeLarge,
                                                            Dimensions
                                                                .paddingSizemeLarge,
                                                            Dimensions
                                                                .paddingSizemeLarge,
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
                                                              isHovered:
                                                                  hovered,
                                                              image:
                                                                  '${itemList[index].imageFullUrl}',
                                                              fit: BoxFit.cover,
                                                              width: double
                                                                      .infinity -
                                                                  Dimensions
                                                                      .paddingSizeExtraLarge,
                                                              height: double
                                                                      .infinity -
                                                                  Dimensions
                                                                      .paddingSizeExtraLarge),
                                                        ),
                                                      ),
                                                      AddFavouriteView(
                                                        top: 10,
                                                        right: 10,
                                                        item: Item(
                                                            id: itemList[index]
                                                                .id),
                                                      ),
                                                      DiscountTag(
                                                        discount: Get.find<
                                                                ItemController>()
                                                            .getDiscount(
                                                                itemList[
                                                                    index]),
                                                        discountType: Get.find<
                                                                ItemController>()
                                                            .getDiscountType(
                                                                itemList[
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
                                                                  .paddingSizeExtraLarge),
                                                          child: Stack(
                                                            clipBehavior:
                                                                Clip.none,
                                                            children: [
                                                              Container(
                                                                padding: const EdgeInsets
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
                                                                      topRight:
                                                                          Radius.circular(
                                                                              Dimensions.radiusDefault)),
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
                                                                        offset: const Offset(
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
                                                                        itemList[index]
                                                                            .name!,
                                                                        style:
                                                                            robotoBold,
                                                                        maxLines:
                                                                            1,
                                                                        overflow:
                                                                            TextOverflow.ellipsis),
                                                                    Row(
                                                                        mainAxisAlignment:
                                                                            MainAxisAlignment.center,
                                                                        children: [
                                                                          Icon(
                                                                              Icons.star,
                                                                              size: 15,
                                                                              color: Theme.of(context).primaryColor),
                                                                          const SizedBox(
                                                                              width: Dimensions.paddingSizeExtraSmall),
                                                                          Text(
                                                                              itemList[index].avgRating!.toStringAsFixed(1),
                                                                              style: robotoRegular),
                                                                          const SizedBox(
                                                                              width: Dimensions.paddingSizeExtraSmall),
                                                                          Text(
                                                                              "(${itemList[index].ratingCount})",
                                                                              style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor)),
                                                                        ]),
                                                                    Row(
                                                                        mainAxisAlignment:
                                                                            MainAxisAlignment.center,
                                                                        children: [
                                                                          itemList[index].discount! > 0
                                                                              ? Flexible(
                                                                                  child: Text(
                                                                                      PriceConverter.convertPrice(
                                                                                        Get.find<ItemController>().getStartingPrice(itemList[index]),
                                                                                      ),
                                                                                      style: robotoRegular.copyWith(
                                                                                        fontSize: Dimensions.fontSizeExtraSmall,
                                                                                        color: Theme.of(context).disabledColor,
                                                                                        decoration: TextDecoration.lineThrough,
                                                                                      )))
                                                                              : const SizedBox(),
                                                                          SizedBox(
                                                                              width: itemList[index].discount! > 0 ? Dimensions.paddingSizeExtraSmall : 0),
                                                                          Text(
                                                                            PriceConverter.convertPrice(
                                                                              Get.find<ItemController>().getStartingPrice(itemList[index]),
                                                                              discount: itemList[index].discount,
                                                                              discountType: itemList[index].discountType,
                                                                            ),
                                                                            style:
                                                                                robotoMedium,
                                                                            textDirection:
                                                                                TextDirection.ltr,
                                                                          ),
                                                                          (Get.find<SplashController>().configModel!.moduleConfig!.module!.unit! && itemList[index].unitType != null)
                                                                              ? Text(
                                                                                  ' (${itemList[index].weightz ?? ""} ${itemList[index].unitType ?? ''})',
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
                                        );
                                      }),
                                    ),
                                  ));
                            },
                          );
                        }),
                      ),
                    ]),
                  ),
                  // if (showBackButton)
                  //   Positioned(
                  //     top: 200,
                  //     left: 0,
                  //     child: ArrowIconButton(
                  //       isRight: false,
                  //       onTap: () => scrollController.animateTo(
                  //           scrollController.offset - Dimensions.webMaxWidth,
                  //           duration: const Duration(milliseconds: 500),
                  //           curve: Curves.easeInOut),
                  //     ),
                  //   ),
                  // if (showForwardButton)
                  //   Positioned(
                  //     top: 200,
                  //     right: 0,
                  //     child: ArrowIconButton(
                  //       onTap: () => scrollController.animateTo(
                  //           scrollController.offset + Dimensions.webMaxWidth,
                  //           duration: const Duration(milliseconds: 500),
                  //           curve: Curves.easeInOut),
                  //     ),
                  //   ),
                ])
              : const SizedBox()
          : WebItemShimmerView(
              itemController: itemController, isPopularItem: true);
    });
  }
}
