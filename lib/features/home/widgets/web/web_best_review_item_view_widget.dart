import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:zapitly_store_at_door/features/item/controllers/item_controller.dart';
import 'package:zapitly_store_at_door/features/language/controllers/language_controller.dart';
import 'package:zapitly_store_at_door/features/splash/controllers/splash_controller.dart';
import 'package:zapitly_store_at_door/features/item/domain/models/item_model.dart';
import 'package:zapitly_store_at_door/features/home/widgets/components/review_item_card_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/web/widgets/arrow_icon_button.dart';
import 'package:zapitly_store_at_door/features/store/screens/sco_helper_file.dart';
import 'package:zapitly_store_at_door/helper/route_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/common/widgets/title_widget.dart';

class WebBestReviewItemViewWidget extends StatefulWidget {
  const WebBestReviewItemViewWidget({super.key});

  @override
  State<WebBestReviewItemViewWidget> createState() =>
      _WebBestReviewItemViewWidgetState();
}

class _WebBestReviewItemViewWidgetState
    extends State<WebBestReviewItemViewWidget> {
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

  //     SEOHelper.addCustomMetaTag('$prefix-$i-title', item.name ?? 'Product');

  //     SEOHelper.addCustomMetaTag(
  //       '$prefix-$i-description',
  //       item.description ??
  //           'Buy ${item.name ?? 'product'} online from ${items[i]?.storeName ?? 'store'}',
  //     );

  //     SEOHelper.addCustomMetaTag(
  //       '$prefix-$i-keywords',
  //       '${item.name}, buy online, grocery, delivery',
  //     );

  //     SEOHelper.addCustomMetaTag('$prefix-$i-url', productUrl);

  //     if (item.imageFullUrl != null) {
  //       SEOHelper.addCustomMetaTag('$prefix-$i-image', item.imageFullUrl!);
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
      List<Item>? reviewItemList = itemController.reviewedItemList;

      if (itemController.reviewedItemList != null &&
          itemController.reviewedItemList!.isEmpty) {
        reviewItemList = null;
      }
      if (reviewItemList != null && reviewItemList.length > 5 && isFirstTime) {
        showForwardButton = true;
        isFirstTime = false;
      }

      return reviewItemList != null
          ? reviewItemList.isNotEmpty
              ? Stack(children: [
                  Container(
                    color: Colors.grey.shade200,
                    margin:
                        const EdgeInsets.only(top: Dimensions.paddingSizeLarge),
                    child: Column(children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: Dimensions.paddingSizeExtraLarge,
                            vertical: Dimensions.paddingSizeExtraSmall),
                        child: TitleWidget(
                          title: isShop
                              ? 'best_reviewed_products'.tr
                              : 'best_reviewed_item'.tr,
                          onTap: () => Get.toNamed(
                              RouteHelper.getPopularItemRoute(false, false)),
                        ),
                      ),
                      SizedBox(
                        height: 285,
                        width: Get.width,
                        child: Builder(builder: (context) {
                          // injectProductsMetaTags(
                          //   reviewItemList ?? [],
                          //   prefix: "best reviewed",
                          // );
                          return ListView.builder(
                            controller: scrollController,
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            itemCount: reviewItemList?.length,
                            itemBuilder: (context, index) {
                              return Padding(
                                padding: const EdgeInsets.only(
                                  // horizontal: Dimensions.paddingSizeExtraLarge,
                                  // vertical: Dimensions.paddingSizeExtraSmall,
                                  bottom: Dimensions.paddingSizeDefault,
                                  top: Dimensions.paddingSizeDefault,
                                  left: Dimensions.paddingSizeExtraLarge,
                                  // right: Get.find<LocalizationController>().isLtr
                                  //     ? Dimensions.paddingSizeDefault
                                  //     : 0,
                                ),
                                child: InkWell(
                                  hoverColor: Colors.transparent,
                                  onTap: () => Get.find<ItemController>()
                                      .navigateToItemPage(
                                          storename:
                                              reviewItemList![index].storeName,
                                          reviewItemList![index],
                                          context),
                                  child: ReviewItemCard(
                                    item:
                                        itemController.reviewedItemList![index],
                                  ),
                                ),
                              );
                            },
                          );
                        }),
                      ),
                    ]),
                  ),
                  if (showBackButton)
                    Positioned(
                      top: 185,
                      left: 0,
                      child: ArrowIconButton(
                        isRight: false,
                        onTap: () => scrollController.animateTo(
                            scrollController.offset - Dimensions.webMaxWidth,
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.easeInOut),
                      ),
                    ),
                  if (showForwardButton)
                    Positioned(
                      top: 185,
                      right: 0,
                      child: ArrowIconButton(
                        onTap: () => scrollController.animateTo(
                            scrollController.offset + Dimensions.webMaxWidth,
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.easeInOut),
                      ),
                    ),
                ])
              : const WebBestReviewItemShimmer()
          : const SizedBox();
    });
  }
}

class WebBestReviewItemShimmer extends StatelessWidget {
  const WebBestReviewItemShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
              vertical: Dimensions.paddingSizeSmall,
              horizontal: Dimensions.paddingSizeDefault),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 200,
                height: 20,
                color: Colors.grey[300],
              ),
              Container(
                width: 100,
                height: 20,
                color: Colors.grey[300],
              ),
            ],
          ),
        ),
        SizedBox(
          height: 285,
          width: Get.width,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(
                vertical: Dimensions.paddingSizeDefault),
            itemCount: 8,
            itemBuilder: (context, index) {
              return Padding(
                padding: EdgeInsets.only(
                  bottom: Dimensions.paddingSizeDefault,
                  top: Dimensions.paddingSizeDefault,
                  left: Get.find<LocalizationController>().isLtr
                      ? 0
                      : Dimensions.paddingSizeDefault,
                  right: Get.find<LocalizationController>().isLtr
                      ? Dimensions.paddingSizeDefault
                      : 0,
                ),
                child: Shimmer(
                  duration: const Duration(seconds: 2),
                  enabled: true,
                  child: Container(
                    width: 210,
                    height: 285,
                    decoration: BoxDecoration(
                      borderRadius:
                          BorderRadius.circular(Dimensions.radiusSmall),
                      color: Colors.grey[300],
                    ),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Stack(children: [
                              Padding(
                                padding: const EdgeInsets.all(
                                    Dimensions.paddingSizeExtraSmall),
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.all(
                                      Radius.circular(Dimensions.radiusSmall)),
                                  child: Container(
                                    color: Colors.grey[300],
                                    width: 210,
                                    height: 285,
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 10,
                                right: 10,
                                child: Icon(Icons.favorite,
                                    size: 20,
                                    color: Theme.of(context).cardColor),
                              ),
                              Positioned(
                                bottom: 0,
                                left: 0,
                                right: 0,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal:
                                          Dimensions.paddingSizeDefault),
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Container(
                                        height: 100,
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(
                                            Dimensions.paddingSizeSmall),
                                        decoration: BoxDecoration(
                                            borderRadius: const BorderRadius
                                                .only(
                                                topLeft: Radius.circular(
                                                    Dimensions.radiusDefault),
                                                topRight: Radius.circular(
                                                    Dimensions.radiusDefault)),
                                            color: Theme.of(context).cardColor),
                                        child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Container(
                                                width: 100,
                                                height: 10,
                                                color: Colors.grey[300],
                                              ),
                                              const SizedBox(
                                                  height: Dimensions
                                                      .paddingSizeSmall),
                                              Container(
                                                width: 100,
                                                height: 10,
                                                color: Colors.grey[300],
                                              ),
                                            ]),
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
            },
          ),
        ),
      ],
    );
  }
}
