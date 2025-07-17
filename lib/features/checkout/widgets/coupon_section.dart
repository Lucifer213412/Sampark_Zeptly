import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/common/controllers/theme_controller.dart';
import 'package:zapitly_store_at_door/features/cart/domain/models/cart_model.dart';
import 'package:zapitly_store_at_door/features/checkout/widgets/coupon_models.dart';
import 'package:zapitly_store_at_door/features/coupon/controllers/coupon_controller.dart';
import 'package:zapitly_store_at_door/features/coupon/domain/models/coupon_model.dart';
import 'package:zapitly_store_at_door/features/language/controllers/language_controller.dart';
import 'package:zapitly_store_at_door/features/profile/controllers/profile_controller.dart';
import 'package:zapitly_store_at_door/features/store/controllers/store_controller.dart';
import 'package:zapitly_store_at_door/features/checkout/controllers/checkout_controller.dart';
import 'package:zapitly_store_at_door/helper/price_converter.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/util/styles.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_snackbar.dart';
import 'package:zapitly_store_at_door/features/checkout/widgets/coupon_bottom_sheet.dart';
import 'package:http/http.dart' as http;

class CouponSection extends StatefulWidget {
  final int? storeId;
  final CheckoutController checkoutController;
  final double total;
  final double price;
  final double discount;
  final List<CartModel?>? cartList;

  final double addOns;
  final double deliveryCharge;
  final double variationPrice;
  const CouponSection(
      {super.key,
      this.storeId,
      required this.checkoutController,
      required this.total,
      required this.price,
      required this.discount,
      this.cartList,
      required this.addOns,
      required this.deliveryCharge,
      required this.variationPrice});

  @override
  State<CouponSection> createState() => _CouponSectionState();
}

class _CouponSectionState extends State<CouponSection> {
  List<ListCouponModel>? allcouponlist;
  String formatDate(String date) {
    DateTime parsedDate = DateTime.parse(date);
    return "${parsedDate.day} ${_getMonthName(parsedDate.month)} ${parsedDate.year}";
  }

  SharedPreferences? sharedPreferences;

  String _getMonthName(int month) {
    List<String> months = [
      "",
      "January",
      "February",
      "March",
      "April",
      "May",
      "June",
      "July",
      "August",
      "September",
      "October",
      "November",
      "December"
    ];
    return months[month];
  }

  Future<void> apifunction() async {
    String apiUrl = "${AppConstants.baseUrl}/api/v1/coupon/list/new";

    Map<String, String> headers = {
      "Content-Type": "application/json",
      "Accept": "application/json",
      "Authorization": "Bearer YOUR_AUTH_TOKEN", // Replace with actual token
      "latitude": "28.4455326",
      "longitude": "77.0431213",
      "moduleid": "1",
      "x-localization": "en",
      "zoneid": "[1]",
    };

    // Convert `widget.cartList` to API-compatible format
    List<Map<String, dynamic>> details = widget.cartList?.map((cartItem) {
          return {
            "item_name": cartItem?.item?.name ?? "",
            "item_id": cartItem?.item?.id?.toString() ?? "",
            "category_id": cartItem?.item?.categoryId?.toString() ?? "",
            "quantity": cartItem?.quantity?.toString() ?? "0",
            "price": cartItem?.price?.toString() ?? "0",
            "total_price":
                ((cartItem?.quantity ?? 0) * (cartItem?.price ?? 0)).toString(),
          };
        }).toList() ??
        [];
    Map<String, dynamic> body = {
      "user_id": "${Get.find<ProfileController>().userInfoModel?.id}",
      "module_id": "${widget.cartList?[0]?.item?.moduleId}",
      "store_id": "${widget.cartList?[0]?.item?.storeId}",
      "details": details, // Use dynamically generated list
    };
    log("the body of this is the ${body}");
    try {
      var response = await http.post(
        Uri.parse(apiUrl),
        headers: headers,
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        log("rao rao rao ${response.body}");
        allcouponlist =
            listCouponModelFromJson(jsonDecode(jsonEncode(response.body)));
        if (allcouponlist?.length != 0) {
          if (ResponsiveHelper.isDesktop(context)) {
            showDialog(
              context: context,
              builder: (context) {
                return Dialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Container(
                    width: MediaQuery.of(context).size.width *
                        0.6, // Adjust width here
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Align(
                          alignment: Alignment.topRight,
                          child: IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              Navigator.pop(context);
                            },
                          ),
                        ),
                        Expanded(
                          child: ListView.builder(
                            itemCount: allcouponlist?.length ?? 0,
                            shrinkWrap: true,
                            itemBuilder: (context, index) {
                              return InkWell(
                                onTap: () {
                                  widget.checkoutController.couponController
                                          .text =
                                      allcouponlist?[index].code.toString() ??
                                          "";
                                  setState(() {});
                                  Navigator.pop(context);
                                },
                                child: Container(
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 8.0),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8.0),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Colors.black12,
                                        blurRadius: 5,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Image.asset(
                                              allcouponlist?[index]
                                                          .discountType ==
                                                      'percent'
                                                  ? Images.percentCouponOffer
                                                  : allcouponlist?[index]
                                                              .couponType ==
                                                          'free_delivery'
                                                      ? Images.freeDelivery
                                                      : Images.money,
                                              height: 25,
                                              width: 25,
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              "${allcouponlist?[index].discount} ${allcouponlist?[index].discountType == 'percent' ? '%' : ''}",
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            Text(
                                              allcouponlist?[index]
                                                      .store
                                                      ?.name ??
                                                  "",
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(width: 10),
                                        Container(
                                          height: 80,
                                          width: 2,
                                          color: Colors.grey,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          flex: 3,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                "${allcouponlist?[index].title}",
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                "${formatDate(allcouponlist?[index].startDate.toString() ?? "")} to ${formatDate(allcouponlist?[index].expireDate.toString() ?? "")} ",
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                "*Min Purchase of ${allcouponlist?[index].minPurchase}",
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        Align(
                          alignment: Alignment.bottomRight,
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              child: const Text("Close"),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          } else {
            showModalBottomSheet(
                context: context,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                builder: (context) {
                  return Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: ListView.builder(
                      itemCount: allcouponlist?.length ?? 0,
                      shrinkWrap: true,
                      itemBuilder: (context, index) {
                        return InkWell(
                          onTap: () async {
                            var couponcodeqq =
                                allcouponlist?[index].code.toString() ?? "";
                            Navigator.pop(context);
                            double totalPrice = widget.total;

                            if (couponcodeqq.isNotEmpty) {
                              if (Get.find<CouponController>().discount! < 1 &&
                                  !Get.find<CouponController>().freeDelivery) {
                                if (couponcodeqq.isNotEmpty &&
                                    !Get.find<CouponController>().isLoading) {
                                  log("the ahirs are the 11111");

                                  Get.find<CouponController>()
                                      .applyCoupon(
                                          couponcodeqq,
                                          (widget.price - widget.discount) +
                                              widget.addOns +
                                              widget.variationPrice,
                                          widget.deliveryCharge,
                                          Get.find<StoreController>().store!.id)
                                      .then((discount) {
                                    log("the ahirs are the 00000000");

                                    //checkoutController.couponController.text = 'coupon_applied'.tr;
                                    if (discount! > 0) {
                                      log("the ahirs are the 222222");

                                      widget.checkoutController.couponController
                                          .text = allcouponlist?[index]
                                              .code
                                              .toString() ??
                                          "";
                                      setState(() {});
                                      showCustomSnackBar(
                                        '${'you_got_discount_of'.tr} ${PriceConverter.convertPrice(discount)}',
                                        isError: false,
                                      );
                                      if (widget.checkoutController
                                              .isPartialPay ||
                                          widget.checkoutController
                                                  .paymentMethodIndex ==
                                              1) {
                                        log("the ahirs are the 333333");

                                        totalPrice = totalPrice - discount;
                                        widget.checkoutController
                                            .checkBalanceStatus(
                                                totalPrice, discount);
                                      }
                                    }
                                  });
                                } else if (couponcodeqq.isEmpty) {
                                  log("the ahirs are the 66666");

                                  showCustomSnackBar('enter_a_coupon_code'.tr);
                                }
                              } else {
                                log("the ahirs are the 5555555");
                                totalPrice = totalPrice +
                                    Get.find<CouponController>().discount!;
                                Get.find<CouponController>()
                                    .removeCouponData(true);
                                widget.checkoutController.couponController
                                    .text = '';
                                if (widget.checkoutController.isPartialPay ||
                                    widget.checkoutController
                                            .paymentMethodIndex ==
                                        1) {
                                  log("the ahirs are the 66666");

                                  widget.checkoutController
                                      .checkBalanceStatus(totalPrice, 0);
                                }
                              }
                            } else {
                              showCustomSnackBar('enter_a_coupon_code'.tr);
                            }
                          },
                          child: Container(
                            margin: const EdgeInsets.symmetric(
                                vertical: 8.0), // Adds spacing between items
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8.0),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 5,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  /// **Left Column - Discount Icon & Text**
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Image.asset(
                                        allcouponlist?[index].discountType ==
                                                'percent'
                                            ? Images.percentCouponOffer
                                            : allcouponlist?[index]
                                                        .couponType ==
                                                    'free_delivery'
                                                ? Images.freeDelivery
                                                : Images.money,
                                        height: 25,
                                        width: 25,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "${allcouponlist?[index].discount} ${allcouponlist?[index].discountType == 'percent' ? '%' : ''}",
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        allcouponlist?[index].store?.name ?? "",
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(width: 10), // Adjusted spacing

                                  Container(
                                    height: 80,
                                    width: 2,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(width: 10), // Adjusted spacing

                                  /// **Right Column - Beautyproduct (Proper Alignment)**
                                  Expanded(
                                    flex: 3, // Adjusted to move closer
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "${allcouponlist?[index].title}",
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          "${formatDate(allcouponlist?[index].startDate.toString() ?? "")} to ${formatDate(allcouponlist?[index].expireDate.toString() ?? "")}",
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          "*Min Purchase of ${allcouponlist?[index].minPurchase}",
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                });
          }
        } else {
          log("Rao sabh hai bro");
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: const Text('No coupon found'),
            backgroundColor: Colors.red,
            duration: const Duration(milliseconds: 350),
            action: SnackBarAction(
              label: '', // Empty label hata diya, ab Retry button dikhai dega
              textColor:
                  Colors.white, // Optional: Button ka color set karne ke liye
              onPressed: () {
                // Retry logic ya koi aur action yahan likho
              },
            ),
          ));
        }
        print("API Response: ${response.body}");
      } else {
        print("Error: ${response.statusCode} - ${response.body}");
      }
    } catch (e) {
      print("API Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    log("the checkout is the ${widget.storeId}");
    double totalPrice = widget.total;
    return widget.storeId == null
        ? GetBuilder<CouponController>(
            builder: (couponController) {
              return Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  boxShadow: [
                    BoxShadow(
                        color: Theme.of(context).primaryColor.withOpacity(0.05),
                        blurRadius: 10)
                  ],
                ),
                padding: const EdgeInsets.symmetric(
                    horizontal: Dimensions.paddingSizeLarge),
                child: Column(children: [
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('promo_code'.tr, style: robotoMedium),
                        InkWell(
                          onTap: () {
                            if (ResponsiveHelper.isDesktop(context)) {
                              apifunction();
                            } else {
                              apifunction();
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(children: [
                              Text('add_voucher'.tr,
                                  style: robotoMedium.copyWith(
                                      fontSize: Dimensions.fontSizeSmall,
                                      color: Theme.of(context).primaryColor)),
                              const SizedBox(
                                  width: Dimensions.paddingSizeExtraSmall),
                              Icon(Icons.add,
                                  size: 20,
                                  color: Theme.of(context).primaryColor),
                            ]),
                          ),
                        )
                      ]),
                  const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius:
                          BorderRadius.circular(Dimensions.radiusDefault),
                      border: Border.all(
                          color: Theme.of(context).primaryColor, width: 0.2),
                    ),
                    padding: const EdgeInsets.only(left: 5),
                    child: Row(children: [
                      Expanded(
                        child: SizedBox(
                          height: 45,
                          child: TextField(
                            enabled: false,
                            controller:
                                widget.checkoutController.couponController,
                            style: robotoRegular.copyWith(
                                height: ResponsiveHelper.isMobile(context)
                                    ? null
                                    : 2),
                            decoration: InputDecoration(
                              hintText: 'Coupon code',
                              hintStyle: robotoRegular.copyWith(
                                  color: Theme.of(context).hintColor),
                              isDense: true,
                              filled: true,
                              enabled: couponController.discount == 0,
                              fillColor: Theme.of(context).cardColor,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.horizontal(
                                  left: Radius.circular(
                                      Get.find<LocalizationController>().isLtr
                                          ? 10
                                          : 0),
                                  right: Radius.circular(
                                      Get.find<LocalizationController>().isLtr
                                          ? 0
                                          : 10),
                                ),
                                borderSide: BorderSide.none,
                              ),
                              prefixIcon: Padding(
                                padding: const EdgeInsets.all(15),
                                child: Image.asset(Images.couponIcon,
                                    height: 10,
                                    width: 20,
                                    color: Theme.of(context).primaryColor),
                              ),
                            ),
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () async {
                          // if (widget.checkoutController.couponController.text
                          //     .isNotEmpty) {
                          //   if (Get.find<CouponController>().discount! < 1 &&
                          //       !Get.find<CouponController>().freeDelivery) {
                          //     if (widget.checkoutController.couponController
                          //             .text.isNotEmpty &&
                          //         !Get.find<CouponController>().isLoading) {
                          //       log("the ahirs are the 11111");

                          //       Get.find<CouponController>()
                          //           .applyCoupon(
                          //               widget.checkoutController
                          //                   .couponController.text,
                          //               (widget.price - widget.discount) +
                          //                   widget.addOns +
                          //                   widget.variationPrice,
                          //               widget.deliveryCharge,
                          //               Get.find<StoreController>().store!.id)
                          //           .then((discount) {
                          //         log("the ahirs are the 00000000");

                          //         //checkoutController.couponController.text = 'coupon_applied'.tr;
                          //         if (discount! > 0) {
                          //           log("the ahirs are the 222222");

                          //           showCustomSnackBar(
                          //             '${'you_got_discount_of'.tr} ${PriceConverter.convertPrice(discount)}',
                          //             isError: false,
                          //           );
                          //           if (widget
                          //                   .checkoutController.isPartialPay ||
                          //               widget.checkoutController
                          //                       .paymentMethodIndex ==
                          //                   1) {
                          //             log("the ahirs are the 333333");

                          //             totalPrice = totalPrice - discount;
                          //             widget.checkoutController
                          //                 .checkBalanceStatus(
                          //                     totalPrice, discount);
                          //           }
                          //         }
                          //       });
                          //     } else if (widget.checkoutController
                          //         .couponController.text.isEmpty) {
                          //       log("the ahirs are the 66666");

                          //       showCustomSnackBar('enter_a_coupon_code'.tr);
                          //     }
                          //   } else {
                          //     log("the ahirs are the 5555555");
                          //     totalPrice =
                          //         totalPrice + couponController.discount!;
                          //     Get.find<CouponController>()
                          //         .removeCouponData(true);
                          //     widget.checkoutController.couponController.text =
                          //         '';
                          //     if (widget.checkoutController.isPartialPay ||
                          //         widget.checkoutController
                          //                 .paymentMethodIndex ==
                          //             1) {
                          //       log("the ahirs are the 66666");

                          //       widget.checkoutController
                          //           .checkBalanceStatus(totalPrice, 0);
                          //     }
                          //   }
                          // } else {
                          //   showCustomSnackBar('enter_a_coupon_code'.tr);
                          // }
                        },
                        child:
                            widget.checkoutController.couponController.text !=
                                    ''
                                ? Container(
                                    height: 40,
                                    width: 60,
                                    alignment: Alignment.center,
                                    margin: const EdgeInsets.all(
                                        Dimensions.paddingSizeExtraSmall),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).primaryColor,
                                      borderRadius: BorderRadius.circular(
                                          Dimensions.radiusDefault),
                                    ),
                                    child: const Text(
                                      'Applied',
                                      style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.white),
                                    ),
                                    // child: (couponController.discount! <= 0 &&
                                    //         !couponController.freeDelivery)
                                    //     ? !couponController.isLoading
                                    //         ? Text(
                                    //             ''.tr,
                                    //             style: robotoMedium.copyWith(
                                    //                 color: Theme.of(context).cardColor),
                                    //           )
                                    //         : const SizedBox(
                                    //             height: 30,
                                    //             width: 30,
                                    //             child: CircularProgressIndicator(
                                    //                 valueColor:
                                    //                     AlwaysStoppedAnimation<Color>(
                                    //                         Colors.white)),
                                    //           )
                                    //     : Icon(Icons.clear,
                                    //         color: Theme.of(context).colorScheme.error),
                                  )
                                : const SizedBox(),
                      ),
                    ]),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeLarge),
                ]),
              );
            },
          )
        : const SizedBox();
  }
}
