import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:zapitly_store_at_door/common/widgets/add_favourite_view.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_image.dart';
import 'package:zapitly_store_at_door/common/widgets/discount_tag.dart';
import 'package:zapitly_store_at_door/common/widgets/hover/on_hover.dart';
import 'package:zapitly_store_at_door/common/widgets/hover/text_hover.dart';
import 'package:zapitly_store_at_door/features/item/controllers/item_controller.dart';
import 'package:zapitly_store_at_door/features/item/domain/models/item_model.dart';
import 'package:zapitly_store_at_door/helper/price_converter.dart';
import 'package:zapitly_store_at_door/helper/route_helper.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/common/widgets/title_widget.dart';
import 'package:zapitly_store_at_door/common/widgets/card_design/item_card.dart';
import 'package:zapitly_store_at_door/util/styles.dart';

class SpecialOfferView extends StatelessWidget {
  final bool isFood;
  final bool isShop;
  const SpecialOfferView(
      {super.key, required this.isFood, required this.isShop});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ItemController>(builder: (itemController) {
      List<Item>? discountedItemList = itemController.discountedItemList;

      // print()

      return discountedItemList != null
          ? discountedItemList.isNotEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(
                      vertical: Dimensions.paddingSizeDefault),
                  child: Container(
                    color: Theme.of(context).disabledColor.withOpacity(0.1),
                    child: Column(children: [
                      Padding(
                        padding: const EdgeInsets.only(
                            top: Dimensions.paddingSizeDefault,
                            left: Dimensions.paddingSizeDefault,
                            right: Dimensions.paddingSizeDefault),
                        child: TitleWidget(
                          title: 'special_offer'.tr,
                          image: Images.discountOfferIcon,
                          onTap: () => Get.toNamed(
                              RouteHelper.getPopularItemRoute(false, true)),
                        ),
                      ),
                      Container(
                        height: 276,
                        width: Get.width,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.only(
                              left: Dimensions.paddingSizeDefault),
                          itemCount: discountedItemList.length,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.only(
                                  bottom: Dimensions.paddingSizeDefault,
                                  right: Dimensions.paddingSizeDefault,
                                  top: Dimensions.paddingSizeDefault),
                              child: Container(
                                  child: Padding(
                                padding: EdgeInsets.only(
                                    left: index == 0
                                        ? 0
                                        : Dimensions.paddingSizeDefault),
                                child: OnHover(
                                  isItem: true,
                                  child: TextHover(builder: (hovered) {
                                    return InkWell(
                                      onTap: () => Get.find<ItemController>()
                                          .navigateToItemPage(
                                              discountedItemList[index],
                                              context),
                                      child: Container(
                                        width: 200,
                                        height: 285,
                                        decoration: BoxDecoration(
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
                                                        .all(Dimensions
                                                            .paddingSizeExtraSmall),
                                                    child: ClipRRect(
                                                      borderRadius:
                                                          const BorderRadius
                                                              .all(
                                                              Radius.circular(
                                                                  Dimensions
                                                                      .radiusSmall)),
                                                      child: Padding(
                                                        padding: const EdgeInsets
                                                            .fromLTRB(
                                                            Dimensions
                                                                .paddingSizeExtraOverLarge,
                                                            20,
                                                            Dimensions
                                                                .paddingSizeExtraOverLarge,
                                                            80),
                                                        child: Column(
                                                          children: [
                                                            CustomImage(
                                                              isHovered:
                                                                  hovered,
                                                              image:
                                                                  '${discountedItemList[index].imageFullUrl}',
                                                              fit: BoxFit
                                                                  .contain,
                                                              width: 110,
                                                              height: 110,
                                                            ),
                                                            discountedItemList[
                                                                            index]
                                                                        .stock ==
                                                                    0
                                                                ? Column(
                                                                    children: [
                                                                      SizedBox(
                                                                        height:
                                                                            5,
                                                                      ),
                                                                      Container(
                                                                          decoration: BoxDecoration(
                                                                              color: Colors.red.shade300,
                                                                              borderRadius: BorderRadius.circular(10)),
                                                                          child: const Padding(
                                                                            padding:
                                                                                EdgeInsets.all(2.0),
                                                                            child:
                                                                                Text(
                                                                              " Out of Stock ",
                                                                              style: TextStyle(color: Colors.white, fontSize: 12),
                                                                            ),
                                                                          )),
                                                                    ],
                                                                  )
                                                                : SizedBox(),
                                                          ],
                                                        ),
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
                                                    left: 15,
                                                    right: 0,
                                                    child: Padding(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          horizontal: Dimensions
                                                              .paddingSizeDefault),
                                                      child: Stack(
                                                        clipBehavior: Clip.none,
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
                                                                  topLeft: Radius
                                                                      .circular(
                                                                          Dimensions
                                                                              .radiusDefault),
                                                                  topRight: Radius
                                                                      .circular(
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
                                                                    maxLines: 1,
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
                                                                          style: robotoRegular.copyWith(
                                                                              fontSize: Dimensions.fontSizeSmall,
                                                                              color: Theme.of(context).disabledColor)),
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
                                                                          Get.find<ItemController>()
                                                                              .getStartingPrice(discountedItemList[index]),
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
                              )

                                  // ItemCard(
                                  //     item: discountedItemList[index],
                                  //     isPopularItem: false,
                                  //     isFood: isFood,
                                  //     isShop: isShop,
                                  //     index: index),
                                  ),
                            );
                          },
                        ),
                      ),
                    ]),
                  ),
                )
              : const SizedBox()
          : const ItemShimmerView(isPopularItem: false);
    });
  }
}

class ItemShimmerView extends StatelessWidget {
  final bool isPopularItem;
  const ItemShimmerView({super.key, required this.isPopularItem});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeDefault),
      child: Container(
        color: Theme.of(context).disabledColor.withOpacity(0.1),
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.only(
                top: Dimensions.paddingSizeDefault,
                left: Dimensions.paddingSizeDefault,
                right: Dimensions.paddingSizeDefault),
            child: TitleWidget(
              title:
                  isPopularItem ? 'most_popular_items'.tr : 'special_offer'.tr,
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
              padding:
                  const EdgeInsets.only(left: Dimensions.paddingSizeDefault),
              itemCount: 6,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(
                      bottom: Dimensions.paddingSizeDefault,
                      right: Dimensions.paddingSizeDefault,
                      top: Dimensions.paddingSizeDefault),
                  child: Shimmer(
                    duration: const Duration(seconds: 2),
                    enabled: true,
                    child: Container(
                      padding: const EdgeInsets.all(
                          Dimensions.paddingSizeExtraSmall),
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
                            color: Theme.of(context).shadowColor,
                            borderRadius:
                                BorderRadius.circular(Dimensions.radiusLarge),
                          ),
                        ),
                        Padding(
                          padding:
                              const EdgeInsets.all(Dimensions.paddingSizeSmall),
                          child: Column(children: [
                            Container(
                              decoration: BoxDecoration(
                                color: Theme.of(context).shadowColor,
                                borderRadius: BorderRadius.circular(
                                    Dimensions.radiusSmall),
                              ),
                              height: 15,
                              width: 100,
                            ),
                            const SizedBox(height: Dimensions.paddingSizeSmall),
                            Container(
                              decoration: BoxDecoration(
                                color: Theme.of(context).shadowColor,
                                borderRadius: BorderRadius.circular(
                                    Dimensions.radiusSmall),
                              ),
                              height: 20,
                              width: 200,
                            ),
                            const SizedBox(height: Dimensions.paddingSizeSmall),
                            Container(
                              height: 15,
                              width: 100,
                              decoration: BoxDecoration(
                                color: Theme.of(context).shadowColor,
                                borderRadius: BorderRadius.circular(
                                    Dimensions.radiusSmall),
                              ),
                            ),
                          ]),
                        ),
                      ]),
                    ),
                  ),
                );
              },
            ),
          ),
        ]),
      ),
    );
  }
}
