import 'dart:developer';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:zapitly_store_at_door/common/widgets/card_design/visit_again_card.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_image.dart';
import 'package:zapitly_store_at_door/features/store/controllers/store_controller.dart';
import 'package:zapitly_store_at_door/features/store/domain/models/store_model.dart';
import 'package:zapitly_store_at_door/features/home/widgets/components/custom_triangle_shape.dart';
import 'package:zapitly_store_at_door/features/store/screens/store_screen.dart';
import 'package:zapitly_store_at_door/helper/route_helper.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/styles.dart';

class Newvisit extends StatefulWidget {
  final bool? fromFood;
  final Store? store;

  const Newvisit({super.key, this.store, this.fromFood = false});

  @override
  State<Newvisit> createState() => _NewvisitState();
}

class _NewvisitState extends State<Newvisit> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<StoreController>(builder: (storeController) {
      List<Store>? stores = storeController.visitAgainStoreList;
      log("stores ${stores?[0].items?[0].name}");

      return stores != null
          ? stores.isNotEmpty
              ? Padding(
                  padding: const EdgeInsets.only(
                      bottom: Dimensions.paddingSizeDefault),
                  child: Stack(clipBehavior: Clip.none, children: [
                    Container(
                      height: 150,
                      width: double.infinity,
                      color: Theme.of(context).primaryColor,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(
                          top: Dimensions.paddingSizeSmall),
                      child: Column(children: [
                        Text(
                            widget.fromFood!
                                ? "wanna_try_again".tr
                                : "visit_again".tr,
                            style: robotoBold.copyWith(
                                color: Theme.of(context).cardColor)),
                        const SizedBox(height: Dimensions.paddingSizeSmall),
                        Text(
                          'get_your_recent_purchase_from_the_shop_you_recently_visited'
                              .tr,
                          style: robotoRegular.copyWith(
                              color: Theme.of(context).cardColor,
                              fontSize: Dimensions.fontSizeSmall),
                        ),
                        const SizedBox(height: Dimensions.paddingSizeSmall),
                        // CarouselSlider.builder(
                        //   itemCount: stores.length,
                        //   options: CarouselOptions(
                        //     aspectRatio: 2.0,
                        //     enlargeCenterPage: true,
                        //     disableCenter: true,
                        //   ),
                        //   itemBuilder:
                        //       (BuildContext context, int index, int realIndex) {
                        //     return
                        // VisitAgainCard(
                        //     store: stores[0], fromFood: widget.fromFood!),

                        (stores[0].items?.length ?? 0) > 0
                            ? Container(
                                alignment: Alignment.center,
                                height: 190,
                                // width: 200,
                                child: ListView.builder(
                                  itemCount: stores[0].items?.length,
                                  scrollDirection: Axis.horizontal,
                                  // physics: const NeverScrollableScrollPhysics(),
                                  shrinkWrap: true,
                                  itemBuilder: (context, index) {
                                    return InkWell(
                                      onTap: () {
                                        Get.toNamed(
                                          RouteHelper.getStoreRoute(
                                              id: stores[0].id, page: 'store'),
                                          arguments: StoreScreen(
                                              store: stores, fromModule: false),
                                        );
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.only(
                                            right: Dimensions
                                                .paddingSizeExtraSmall),
                                        child: Container(
                                          width: 500,
                                          decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              border: Border.all(
                                                  width: 0.5,
                                                  color: Colors.grey)),
                                          child: Column(
                                            children: [
                                              Padding(
                                                padding:
                                                    const EdgeInsets.all(8.0),
                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          (widget.fromFood!)
                                                              ? 100
                                                              : Dimensions
                                                                  .radiusSmall),
                                                  child: CustomImage(
                                                    image:
                                                        '${stores[0].items![index].imageFullUrl}',
                                                    fit: BoxFit.cover,
                                                    height: 70,
                                                    width: 70,
                                                  ),
                                                ),
                                              ),
                                              index ==
                                                      stores[0].items!.length -
                                                          1
                                                  ? Positioned(
                                                      top: 0,
                                                      left: 0,
                                                      right: 0,
                                                      bottom: 0,
                                                      child: Container(
                                                        decoration:
                                                            BoxDecoration(
                                                          borderRadius: BorderRadius
                                                              .circular((widget
                                                                      .fromFood!)
                                                                  ? 100
                                                                  : Dimensions
                                                                      .radiusSmall),
                                                          color: Colors.black
                                                              .withOpacity(0.5),
                                                        ),
                                                        child: Center(
                                                            child: Text(
                                                          (stores[0].itemCount! >
                                                                  20)
                                                              ? '20+'
                                                              : '${stores[0].itemCount}',
                                                          style: robotoMedium
                                                              .copyWith(
                                                                  color: Colors
                                                                      .white,
                                                                  fontSize:
                                                                      Dimensions
                                                                          .fontSizeExtraSmall),
                                                        )),
                                                      ),
                                                    )
                                                  : const SizedBox(),
                                              Text(
                                                "${stores[0].name}",
                                                style: TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.all(8.0),
                                                child: Text(
                                                  '${stores[0].items![index].name}',
                                                  maxLines: 2,
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.all(0.0),
                                                child: Text(
                                                  'Rs. ${stores[0].items![index].price}',
                                                ),
                                              )
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              )
                            : const SizedBox(),
                        //   },
                        // ),
                      ]),
                    ),
                    const Positioned(
                      top: 20,
                      left: 10,
                      child: TriangleWidget(),
                    ),
                    const Positioned(
                      top: 10,
                      right: 100,
                      child: TriangleWidget(),
                    ),
                  ]),
                )
              : const SizedBox()
          : const VisitAgainShimmerView();
    });
  }
}

class VisitAgainShimmerView extends StatelessWidget {
  const VisitAgainShimmerView({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeDefault),
      child: Stack(clipBehavior: Clip.none, children: [
        Container(
          height: 150,
          width: double.infinity,
          color: Theme.of(context).cardColor,
        ),
        Padding(
          padding: const EdgeInsets.only(top: Dimensions.paddingSizeSmall),
          child: Column(children: [
            Shimmer(
              child: Container(
                height: 10,
                width: 100,
                color: Theme.of(context).shadowColor,
              ),
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),
            Shimmer(
              child: Container(
                height: 10,
                width: 200,
                color: Theme.of(context).shadowColor,
              ),
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),
            CarouselSlider.builder(
              itemCount: 5,
              options: CarouselOptions(
                aspectRatio: 2.2,
                enlargeCenterPage: true,
                disableCenter: true,
              ),
              itemBuilder: (BuildContext context, int index, int realIndex) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                  child: Shimmer(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius:
                            BorderRadius.circular(Dimensions.radiusDefault),
                        color: Theme.of(context).shadowColor,
                      ),
                    ),
                  ),
                );
              },
            ),
          ]),
        ),
      ]),
    );
  }
}
