import 'package:zapitly_store_at_door/common/models/module_model.dart';
import 'package:zapitly_store_at_door/common/widgets/cart_count_view.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_favourite_widget.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_image.dart';
import 'package:zapitly_store_at_door/common/widgets/discount_tag.dart';
import 'package:zapitly_store_at_door/common/widgets/hover/on_hover.dart';
import 'package:zapitly_store_at_door/common/widgets/hover/text_hover.dart';
import 'package:zapitly_store_at_door/common/widgets/not_available_widget.dart';
import 'package:zapitly_store_at_door/common/widgets/organic_tag.dart';
import 'package:zapitly_store_at_door/common/widgets/rating_bar.dart';
import 'package:zapitly_store_at_door/features/favourite/controllers/favourite_controller.dart';
import 'package:zapitly_store_at_door/features/item/controllers/item_controller.dart';
import 'package:zapitly_store_at_door/features/splash/controllers/splash_controller.dart';
import 'package:zapitly_store_at_door/features/item/domain/models/item_model.dart';
import 'package:zapitly_store_at_door/features/store/domain/models/store_model.dart';
import 'package:zapitly_store_at_door/features/home/widgets/web/web_store_shimmer_widget.dart';
import 'package:zapitly_store_at_door/features/store/screens/store_screen.dart';
import 'package:zapitly_store_at_door/helper/date_converter.dart';
import 'package:zapitly_store_at_door/helper/price_converter.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/helper/route_helper.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/common/widgets/no_data_screen.dart';
import 'package:zapitly_store_at_door/common/widgets/item_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zapitly_store_at_door/common/widgets/web_item_widget.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/util/styles.dart';

class WebItemsView extends StatefulWidget {
  final List<Item?>? items;
  final List<Store?>? stores;
  final String? storenamenew;
  final bool isStore;
  final bool fromStore;
  final EdgeInsetsGeometry padding;
  final bool isScrollable;
  final int shimmerLength;
  final String? noDataText;
  final String? storenameweb;

  final bool isCampaign;
  final bool inStorePage;
  final bool isFeatured;
  const WebItemsView(
      {super.key,
      required this.stores,
      required this.items,
      this.storenamenew,
      required this.isStore,
      this.storenameweb,
      this.isScrollable = false,
      this.shimmerLength = 20,
      this.padding = const EdgeInsets.all(Dimensions.paddingSizeSmall),
      this.noDataText,
      this.isCampaign = false,
      this.inStorePage = false,
      this.isFeatured = false,
      this.fromStore = false});

  @override
  State<WebItemsView> createState() => _WebItemsViewState();
}

class _WebItemsViewState extends State<WebItemsView> {
  @override
  Widget build(BuildContext context) {
    bool isNull = true;
    int length = 0;
    if (widget.isStore) {
      isNull = widget.stores == null;
      if (!isNull) {
        length = widget.stores!.length;
      }
    } else {
      isNull = widget.items == null;
      if (!isNull) {
        length = widget.items!.length;
      }
    }

    return Column(children: [
      !isNull
          ? length > 0
              ? GridView.builder(
                  key: UniqueKey(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisSpacing: Dimensions.paddingSizeLarge,
                    mainAxisSpacing: ResponsiveHelper.isDesktop(context)
                        ? Dimensions.paddingSizeLarge
                        : 0.01,
                    childAspectRatio: ResponsiveHelper.isDesktop(context)
                        ? widget.isStore
                            ? 1.1
                            : 0.9
                        : 1,
                    crossAxisCount: ResponsiveHelper.isMobile(context)
                        ? 1
                        : (widget.fromStore || widget.isStore)
                            ? 4
                            : 5,
                  ),
                  physics: widget.isScrollable
                      ? const BouncingScrollPhysics()
                      : const NeverScrollableScrollPhysics(),
                  shrinkWrap: widget.isScrollable ? false : true,
                  itemCount: length,
                  padding: widget.padding,
                  itemBuilder: (context, index) {
                    return WebItemWidget(
                      isStore: widget.isStore,
                      storename: widget.storenameweb,
                      item: widget.isStore ? null : widget.items![index],
                      isFeatured: widget.isFeatured,
                      store: widget.isStore ? widget.stores![index] : null,
                      index: index,
                      length: length,
                      isCampaign: widget.isCampaign,
                      inStore: widget.inStorePage,
                    );
                  },
                )
              : NoDataScreen(
                  text: widget.noDataText ??
                      (widget.isStore
                          ? Get.find<SplashController>()
                                  .configModel!
                                  .moduleConfig!
                                  .module!
                                  .showRestaurantText!
                              ? 'no_restaurant_available'.tr
                              : 'no_store_available'.tr
                          : 'no_item_available'.tr),
                )
          : GridView.builder(
              key: UniqueKey(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisSpacing: Dimensions.paddingSizeLarge,
                mainAxisSpacing: ResponsiveHelper.isDesktop(context)
                    ? Dimensions.paddingSizeLarge
                    : 0.01,
                childAspectRatio: ResponsiveHelper.isDesktop(context)
                    ? widget.isStore
                        ? 1.1
                        : 0.9
                    : 1,
                crossAxisCount: ResponsiveHelper.isMobile(context)
                    ? 1
                    : (widget.fromStore || widget.isStore)
                        ? 4
                        : 5,
              ),
              physics: widget.isScrollable
                  ? const BouncingScrollPhysics()
                  : const NeverScrollableScrollPhysics(),
              shrinkWrap: widget.isScrollable ? false : true,
              itemCount: widget.shimmerLength,
              padding: widget.padding,
              itemBuilder: (context, index) {
                return ResponsiveHelper.isDesktop(context)
                    ? const WebStoreShimmerWidget()
                    : ItemShimmer(
                        isEnabled: isNull,
                        isStore: widget.isStore,
                        hasDivider: index != widget.shimmerLength - 1);
              },
            ),
    ]);
  }
}
