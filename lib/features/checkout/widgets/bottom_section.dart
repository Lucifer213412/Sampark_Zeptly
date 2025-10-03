import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zapitly_store_at_door/features/cart/controllers/cart_controller.dart';
import 'package:zapitly_store_at_door/features/cart/domain/models/cart_model.dart';
import 'package:zapitly_store_at_door/features/checkout/widgets/payment_section.dart';
import 'package:zapitly_store_at_door/features/checkout/widgets/prescription_image_picker_widget.dart';
import 'package:zapitly_store_at_door/features/coupon/controllers/coupon_controller.dart';
import 'package:zapitly_store_at_door/features/splash/controllers/splash_controller.dart';
import 'package:zapitly_store_at_door/features/profile/controllers/profile_controller.dart';
import 'package:zapitly_store_at_door/common/models/config_model.dart';
import 'package:zapitly_store_at_door/features/checkout/controllers/checkout_controller.dart';
import 'package:zapitly_store_at_door/helper/auth_helper.dart';
import 'package:zapitly_store_at_door/helper/price_converter.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/styles.dart';
import 'package:zapitly_store_at_door/features/checkout/widgets/condition_check_box.dart';
import 'package:zapitly_store_at_door/features/checkout/widgets/coupon_section.dart';
import 'package:zapitly_store_at_door/features/checkout/widgets/note_prescription_section.dart';
import 'package:zapitly_store_at_door/features/checkout/widgets/partial_pay_view.dart';

class BottomSection extends StatefulWidget {
  final CheckoutController checkoutController;
  var gstamount;
  final double total;
  final Module module;
  final double subTotal;
  final double discount;
  final CouponController couponController;
  final bool taxIncluded;
  final double tax;
  final double deliveryCharge;
  final bool todayClosed;
  final bool tomorrowClosed;
  final double orderAmount;
  final List<CartModel?>? cartList;

  final double? maxCodOrderAmount;
  final int? storeId;
  final double? taxPercent;
  final double? discounttype;
  final double price;
  final double addOns;
  final Widget? checkoutButton;
  final bool isPrescriptionRequired;
  final double referralDiscount;
  final double variationPrice;
  final bool isCashOnDeliveryActive;
  final bool isDigitalPaymentActive;
  final bool isWalletActive;
  final bool isOfflinePaymentActive;

  BottomSection({
    super.key,
    required this.checkoutController,
    required this.total,
    required this.module,
    required this.subTotal,
    required this.discount,
    required this.couponController,
    required this.taxIncluded,
    required this.tax,
    this.discounttype,
    required this.deliveryCharge,
    required this.todayClosed,
    required this.tomorrowClosed,
    required this.orderAmount,
    this.maxCodOrderAmount,
    this.cartList,
    this.storeId,
    this.gstamount,
    this.taxPercent,
    required this.price,
    required this.addOns,
    this.checkoutButton,
    required this.isPrescriptionRequired,
    required this.referralDiscount,
    required this.variationPrice,
    required this.isCashOnDeliveryActive,
    required this.isDigitalPaymentActive,
    required this.isWalletActive,
    required this.isOfflinePaymentActive,
  });

  @override
  State<BottomSection> createState() => _BottomSectionState();
}

class _BottomSectionState extends State<BottomSection> {
  @override
  Widget build(BuildContext context) {
    bool takeAway = widget.checkoutController.orderType == 'take_away';
    bool isDesktop = ResponsiveHelper.isDesktop(context);
    bool isGuestLoggedIn = AuthHelper.isGuestLoggedIn();
    log("Rao sabh check your tax please ${widget.discounttype}");
    return Container(
      decoration: ResponsiveHelper.isDesktop(context)
          ? BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 5, spreadRadius: 1)
              ],
            )
          : null,
      padding:
          const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
      child: Column(children: [
        isDesktop
            ? pricingView(context: context, takeAway: takeAway)
            : const SizedBox(),

        const SizedBox(height: Dimensions.paddingSizeSmall),

        /// Coupon
        isDesktop && !isGuestLoggedIn
            ? CouponSection(
                storeId: widget.storeId,
                checkoutController: widget.checkoutController,
                total: widget.total,
                price: widget.price,
                discount: widget.discount,
                cartList: widget.cartList,
                addOns: widget.addOns,
                deliveryCharge: widget.deliveryCharge,
                variationPrice: widget.variationPrice,
              )
            : const SizedBox(),

        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            boxShadow: [
              BoxShadow(
                  color: Theme.of(context).primaryColor.withOpacity(0.05),
                  blurRadius: 10)
            ],
          ),
          padding: const EdgeInsets.symmetric(
              vertical: Dimensions.paddingSizeDefault,
              horizontal: Dimensions.paddingSizeLarge),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ///Payment..
            Container(
              decoration: isDesktop
                  ? const BoxDecoration()
                  : BoxDecoration(
                      color: Theme.of(context).cardColor,
                      boxShadow: [
                        BoxShadow(
                            color: Theme.of(context)
                                .primaryColor
                                .withOpacity(0.05),
                            blurRadius: 10)
                      ],
                    ),
              child: Column(children: [
                PaymentSection(
                  storeId: widget.storeId,
                  isCashOnDeliveryActive: widget.isCashOnDeliveryActive,
                  isDigitalPaymentActive: widget.isDigitalPaymentActive,
                  isWalletActive: widget.isWalletActive,
                  total: widget.total,
                  checkoutController: widget.checkoutController,
                  isOfflinePaymentActive: widget.isOfflinePaymentActive,
                ),
                SizedBox(
                    height: isGuestLoggedIn ? 0 : Dimensions.paddingSizeLarge),
                !isDesktop && !isGuestLoggedIn
                    ? PartialPayView(
                        totalPrice: widget.total,
                        isPrescription: widget.storeId != null)
                    : const SizedBox(),
              ]),
            ),

            ///Additional Note & prescription..
            NoteAndPrescriptionSection(
                checkoutController: widget.checkoutController,
                storeId: widget.storeId),

            isDesktop && !isGuestLoggedIn
                ? PartialPayView(
                    totalPrice: widget.total,
                    isPrescription: widget.storeId != null)
                : const SizedBox(),

            !isDesktop
                ? pricingView(context: context, takeAway: takeAway)
                : const SizedBox(),
            const SizedBox(height: Dimensions.paddingSizeLarge),

            ///ToDo : Prescription Image Picker
            PrescriptionImagePickerWidget(
                checkoutController: widget.checkoutController,
                storeId: widget.storeId,
                isPrescriptionRequired: widget.isPrescriptionRequired),

            const CheckoutCondition(),

            const SizedBox(height: Dimensions.paddingSizeLarge),
            ResponsiveHelper.isDesktop(context)
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text('total_amount'.tr,
                                    style: robotoMedium.copyWith(
                                        fontSize: Dimensions.fontSizeLarge,
                                        color: Theme.of(context).primaryColor)),
                                widget.storeId == null
                                    ? const SizedBox()
                                    : Text(
                                        'Once_your_order_is_confirmed_you_will_receive'
                                            .tr,
                                        style: robotoRegular.copyWith(
                                          fontSize:
                                              Dimensions.fontSizeOverSmall,
                                          color:
                                              Theme.of(context).disabledColor,
                                        ),
                                      ),
                              ],
                            ),
                            widget.storeId == null
                                ? const SizedBox()
                                : Text(
                                    'a_notification_with_your_bill_total'.tr,
                                    style: robotoRegular.copyWith(
                                      fontSize: Dimensions.fontSizeOverSmall,
                                      color: Theme.of(context).disabledColor,
                                    ),
                                  ),
                          ],
                        ),
                        PriceConverter.convertAnimationPrice(
                          widget.checkoutController.viewTotalPrice,
                          textStyle: robotoMedium.copyWith(
                              fontSize: Dimensions.fontSizeLarge,
                              color: widget.checkoutController.isPartialPay
                                  ? Theme.of(context)
                                      .textTheme
                                      .bodyMedium!
                                      .color
                                  : Theme.of(context).primaryColor),
                        ),
                      ])
                : const SizedBox(),
          ]),
        ),

        ResponsiveHelper.isDesktop(context)
            ? Padding(
                padding:
                    const EdgeInsets.only(top: Dimensions.paddingSizeLarge),
                child: widget.checkoutButton,
              )
            : const SizedBox(),
      ]),
    );
  }

  Widget pricingView({required BuildContext context, required bool takeAway}) {
    return Column(children: [
      ResponsiveHelper.isDesktop(context)
          ? Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: Dimensions.paddingSizeDefault,
                    vertical: Dimensions.paddingSizeSmall),
                child: Text('order_summary'.tr,
                    style: robotoBold.copyWith(
                        fontSize: Dimensions.fontSizeLarge)),
              ),
            )
          : const SizedBox(),
      Padding(
        padding: EdgeInsets.symmetric(
            horizontal: ResponsiveHelper.isDesktop(context)
                ? Dimensions.paddingSizeLarge
                : 0),
        child: Column(
          children: [
            widget.storeId == null
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                        Text(
                            widget.module.addOn!
                                ? 'subtotal'.tr
                                : 'item_price'.tr,
                            style: robotoMedium),
                        Text(widget.subTotal.toString(),
                            style: robotoMedium,
                            textDirection: TextDirection.ltr),
                      ])
                : const SizedBox(),
            // SizedBox(
            //     height:
            //         widget.storeId == null ? Dimensions.paddingSizeSmall : 0),
            widget.storeId == null
                ? const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                        // Text('discount'.tr, style: robotoRegular),
                        // Text(
                        //     '(-) ${PriceConverter.convertPrice(widget.discount)}',
                        //     style: robotoRegular,
                        //     textDirection: TextDirection.ltr),
                      ])
                : const SizedBox(),
            const SizedBox(height: Dimensions.paddingSizeSmall),
            (widget.couponController.discount! > 0 ||
                    widget.couponController.freeDelivery)
                ? Column(children: [
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('coupon_discount'.tr, style: robotoRegular),
                          (widget.couponController.coupon != null &&
                                  widget.couponController.coupon!.couponType ==
                                      'free_delivery')
                              ? Text(
                                  'free_delivery'.tr,
                                  style: robotoRegular.copyWith(
                                      color: Theme.of(context).primaryColor),
                                )
                              : Text(
                                  '(-) ${PriceConverter.convertPrice(widget.couponController.discount)}',
                                  style: robotoRegular,
                                  textDirection: TextDirection.ltr,
                                ),
                        ]),
                    const SizedBox(height: Dimensions.paddingSizeSmall),
                  ])
                : const SizedBox(),
            widget.referralDiscount > 0
                ? Column(children: [
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('referral_discount'.tr, style: robotoRegular),
                          Text(
                            '(-) ${PriceConverter.convertPrice(widget.referralDiscount)}',
                            style: robotoRegular,
                            textDirection: TextDirection.ltr,
                          ),
                        ]),
                    const SizedBox(height: Dimensions.paddingSizeSmall),
                  ])
                : const SizedBox(),
            widget.storeId == null
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                        Text(
                            '${'vat_tax'.tr} ${widget.taxIncluded ? 'tax_included'.tr : ''}',
                            style: robotoRegular),
                        Text(
                            (widget.taxIncluded ? '' : '(+) ') +
                                widget.gstamount.toString(),
                            // PriceConverter.convertPrice(widget.tax),
                            style: robotoRegular,
                            textDirection: TextDirection.ltr),
                      ])
                : const SizedBox(),
            SizedBox(
                height:
                    widget.storeId == null ? Dimensions.paddingSizeSmall : 0),
            (!takeAway &&
                    Get.find<SplashController>().configModel!.dmTipsStatus == 1)
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('delivery_man_tips'.tr, style: robotoRegular),
                      Text(
                          '(+) ${PriceConverter.convertPrice(widget.checkoutController.tips)}',
                          style: robotoRegular,
                          textDirection: TextDirection.ltr),
                    ],
                  )
                : const SizedBox.shrink(),
            SizedBox(
                height: !takeAway &&
                        Get.find<SplashController>()
                                .configModel!
                                .dmTipsStatus ==
                            1
                    ? Dimensions.paddingSizeSmall
                    : 0.0),
            (widget.checkoutController.store!.extraPackagingStatus! &&
                    Get.find<CartController>().needExtraPackage)
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('extra_packaging'.tr, style: robotoRegular),
                      Text(
                          '(+) ${PriceConverter.convertPrice(widget.checkoutController.store!.extraPackagingAmount!)}',
                          style: robotoRegular,
                          textDirection: TextDirection.ltr),
                    ],
                  )
                : const SizedBox.shrink(),
            SizedBox(
                height:
                    widget.checkoutController.store!.extraPackagingStatus! &&
                            Get.find<CartController>().needExtraPackage
                        ? Dimensions.paddingSizeSmall
                        : 0.0),
            (AuthHelper.isGuestLoggedIn() &&
                    widget.checkoutController.guestAddress == null)
                ? const SizedBox()
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                        Text('delivery_fee'.tr, style: robotoRegular),
                        widget.checkoutController.distance == -1
                            ? Text(
                                'calculating'.tr,
                                style:
                                    robotoRegular.copyWith(color: Colors.red),
                              )
                            : (widget.deliveryCharge == 0 ||
                                    (widget.couponController.coupon != null &&
                                        widget.couponController.coupon!
                                                .couponType ==
                                            'free_delivery'))
                                ? Text(
                                    'free'.tr,
                                    style: robotoRegular.copyWith(
                                        color: Theme.of(context).primaryColor),
                                  )
                                : Text(
                                    '(+) ${PriceConverter.convertPrice(widget.deliveryCharge)}',
                                    style: robotoRegular,
                                    textDirection: TextDirection.ltr,
                                  ),
                      ]),
            SizedBox(
                height: Get.find<SplashController>()
                            .configModel!
                            .additionalChargeStatus! &&
                        !(AuthHelper.isGuestLoggedIn() &&
                            widget.checkoutController.guestAddress == null)
                    ? Dimensions.paddingSizeSmall
                    : 0),
            Get.find<SplashController>().configModel!.additionalChargeStatus!
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                        Text(
                            Get.find<SplashController>()
                                .configModel!
                                .additionalChargeName!,
                            style: robotoRegular),
                        Text(
                          '(+) ${PriceConverter.convertPrice(Get.find<SplashController>().configModel!.additionCharge)}',
                          style: robotoRegular,
                          textDirection: TextDirection.ltr,
                        ),
                      ])
                : const SizedBox(),
            SizedBox(
                height: widget.checkoutController.isPartialPay
                    ? Dimensions.paddingSizeSmall
                    : 0),
            widget.checkoutController.isPartialPay
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                        Text('paid_by_wallet'.tr, style: robotoRegular),
                        Text(
                            '(-) ${PriceConverter.convertPrice(Get.find<ProfileController>().userInfoModel!.walletBalance!)}',
                            style: robotoRegular,
                            textDirection: TextDirection.ltr),
                      ])
                : const SizedBox(),
            SizedBox(
                height: widget.checkoutController.isPartialPay
                    ? Dimensions.paddingSizeSmall
                    : 0),
            widget.checkoutController.isPartialPay
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                        Text(
                          'due_payment'.tr,
                          style: robotoMedium.copyWith(
                              fontSize: Dimensions.fontSizeLarge,
                              color: !ResponsiveHelper.isDesktop(context)
                                  ? Theme.of(context)
                                      .textTheme
                                      .bodyMedium!
                                      .color
                                  : Theme.of(context).primaryColor),
                        ),
                        PriceConverter.convertAnimationPrice(
                          widget.checkoutController.viewTotalPrice,
                          textStyle: robotoMedium.copyWith(
                              fontSize: Dimensions.fontSizeLarge,
                              color: !ResponsiveHelper.isDesktop(context)
                                  ? Theme.of(context)
                                      .textTheme
                                      .bodyMedium!
                                      .color
                                  : Theme.of(context).primaryColor),
                        )
                      ])
                : const SizedBox(),
            Padding(
              padding: const EdgeInsets.symmetric(
                  vertical: Dimensions.paddingSizeSmall),
              child: Divider(
                  thickness: 1,
                  color: Theme.of(context).hintColor.withOpacity(0.5)),
            ),
          ],
        ),
      ),
    ]);
  }
}
