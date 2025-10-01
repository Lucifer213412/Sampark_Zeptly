import 'dart:async';
import 'dart:developer';
import 'package:photo_view/photo_view.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/features/auth/controllers/auth_controller.dart';
import 'package:zapitly_store_at_door/features/splash/controllers/splash_controller.dart';
import 'package:zapitly_store_at_door/features/order/controllers/order_controller.dart';
import 'package:zapitly_store_at_door/features/order/domain/models/order_details_model.dart';
import 'package:zapitly_store_at_door/features/order/domain/models/order_model.dart';
import 'package:zapitly_store_at_door/features/location/domain/models/zone_response_model.dart';
import 'package:zapitly_store_at_door/helper/address_helper.dart';
import 'package:zapitly_store_at_door/helper/auth_helper.dart';
import 'package:zapitly_store_at_door/helper/price_converter.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/helper/route_helper.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/util/styles.dart';
import 'package:zapitly_store_at_door/common/widgets/confirmation_dialog.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_app_bar.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_button.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_dialog.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_snackbar.dart';
import 'package:zapitly_store_at_door/common/widgets/footer_view.dart';
import 'package:zapitly_store_at_door/common/widgets/menu_drawer.dart';
import 'package:zapitly_store_at_door/features/checkout/widgets/offline_success_dialog.dart';
import 'package:zapitly_store_at_door/features/order/widgets/cancellation_dialogue_widget.dart';
import 'package:zapitly_store_at_door/features/order/widgets/order_calcuation_widget.dart';
import 'package:zapitly_store_at_door/features/order/widgets/order_info_widget.dart';
import 'package:zapitly_store_at_door/features/review/screens/rate_review_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OrderDetailsScreen extends StatefulWidget {
  final OrderModel? orderModel;
  // var orderModel;
  final int? orderId;
  final bool fromNotification;
  final bool fromOfflinePayment;
  final String? contactNumber;
  OrderDetailsScreen(
      {super.key,
      required this.orderModel,
      required this.orderId,
      this.fromNotification = false,
      this.fromOfflinePayment = false,
      this.contactNumber});

  @override
  OrderDetailsScreenState createState() => OrderDetailsScreenState();
}

class OrderDetailsScreenState extends State<OrderDetailsScreen> {
  Timer? _timer;
  double? _maxCodOrderAmount;
  bool? _isCashOnDeliveryActive = false;
  final ScrollController scrollController = ScrollController();

  void _loadData(BuildContext context, bool reload) async {
    await Get.find<OrderController>()
        .trackOrder(
            widget.orderId.toString(), reload ? null : widget.orderModel, false,
            contactNumber: widget.contactNumber)
        .then((value) {
      if (widget.fromOfflinePayment) {
        Future.delayed(
            const Duration(seconds: 2),
            () => showAnimatedDialog(
                Get.context!, OfflineSuccessDialog(orderId: widget.orderId)));
      }
    });
    Get.find<OrderController>().timerTrackOrder(widget.orderId.toString(),
        contactNumber: widget.contactNumber);
    Get.find<OrderController>().getOrderDetails(widget.orderId.toString());
  }

  void _startApiCall() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 10), (timer) async {
      await Get.find<OrderController>().timerTrackOrder(
          widget.orderId.toString(),
          contactNumber: widget.contactNumber);
    });
  }

  SharedPreferences? prefs;
  Future<Map<String, String?>> fetchFullLocation() async {
    // Get the SharedPreferences instance
    prefs = await SharedPreferences.getInstance();

    // Retrieve the values stored in SharedPreferences
    String? id = prefs?.getString('id');
    String? name = prefs?.getString('name');
    String? latitude = prefs?.getString('latitude');
    String? zoneid = prefs?.getString('zoneid');
    String? country = prefs?.getString('country');
    String? state = prefs?.getString('state');
    String? city = prefs?.getString('city');
    String? pincode = prefs?.getString('pincode');
    String? address = prefs?.getString('address');
    String? createdat = prefs?.getString('createdat');
    String? updatedAt = prefs?.getString('updatedAt');
    String? distance = prefs?.getString('distance');
    log(" %%%%% iddddddddddd ${id} ${name} ${latitude}");
    // Return the values as a map
    return {
      'id': id,
      'name': name,
      'latitude': latitude,
      'zoneid': zoneid,
      'country': country,
      'state': state,
      'city': city,
      'pincode': pincode,
      'address': address,
      'createdat': createdat,
      'updatedAt': updatedAt,
      'distance': distance,
    };
  }

  void fetchLatLng() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    Map<String, String?> locationData = await fetchFullLocation();

    log("IDz: ${locationData['id']}");
    log("Namez: ${namez} ${locationData['name']}");

    log("Latitudez: ${locationData['latitude']}");
    log("Zone IDz: ${locationData['zoneid']}");
    log("Countryz: ${locationData['country']}");
    namez = locationData['name'];
    idz = locationData['id'];
    // Fetch the saved latitude and longitude
    latitude = prefs.getString('latitude');
    longitude = prefs.getString('longitude');
    log("tttttttttttttttttttttttttt ${latitude}");
    log("tttttttttttttttttttttttttt ${longitude}");

    if (latitude != null && longitude != null) {
      // locationchecksss(latitude, longitude);

      // await homelocationmarket(lat: latitude, long: longitude);
    }
    log("the lll ${latitude} ${longitude}");
    if (prefs.getString('latitude') == null ||
        prefs.getString('longitude') == null ||
        prefs.getString('name') == null ||
        prefs.getString('id') == null) {
      // getUserCurrentLocation();
    }
    setState(() {});
  }

  var idz;
  var namez;
  var latitude;
  var longitude;
  var notres = false;
  var store;
  void fetchLonglat() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    Map<String, String?> locationData = await fetchFullLocation();

    log("IDz: ${locationData['id']}");
    log("Namez: ${namez} ${locationData['name']}");

    log("Latitudez: ${locationData['latitude']}");
    log("Zone IDz: ${locationData['zoneid']}");
    log("Countryz: ${locationData['country']}");
    namez = locationData['name'];
    idz = locationData['id'];
    // Fetch the saved latitude and longitude
    latitude = prefs.getString('latitude');
    longitude = prefs.getString('longitude');
    log("tttttttttttttttttttttttttt ${latitude}");
    log("tttttttttttttttttttttttttt ${longitude}");

    if (latitude != null && longitude != null) {
      // locationchecksss(latitude, longitude);

      // await homelocationmarket(lat: latitude, long: longitude);
    }
    log("the lll ${latitude} ${longitude}");
    if (prefs.getString('latitude') == null ||
        prefs.getString('longitude') == null) {
      // getUserCurrentLocation();
    }
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    fetchLatLng();
    fetchLonglat();
    _loadData(context, false);

    _startApiCall();
  }

  @override
  void dispose() {
    _timer?.cancel();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: Navigator.canPop(context),
      onPopInvokedWithResult: (didPop, result) async {
        if (widget.fromNotification || widget.fromOfflinePayment) {
          Get.offAllNamed(RouteHelper.getInitialRoute());
        } else {
          return;
        }
      },
      child: Scaffold(
        appBar: CustomAppBar(
            lang: longitude,
            lat: latitude,
            address: prefs?.getString('name') ?? 'your_location',
            title: 'order_details'.tr,
            onBackPressed: () {
              if (widget.fromNotification || widget.fromOfflinePayment) {
                Get.offAllNamed(RouteHelper.getInitialRoute());
              } else {
                Get.back();
              }
            }),
        endDrawer: const MenuDrawer(),
        endDrawerEnableOpenDragGesture: false,
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: SafeArea(
            child: GetBuilder<OrderController>(builder: (orderController) {
          double deliveryCharge = 0;
          double itemsPrice = 0;
          double discount = 0;
          double couponDiscount = 0;
          double tax = 0;
          double addOns = 0;
          double dmTips = 0;
          double additionalCharge = 0;
          double extraPackagingCharge = 0;
          double referrerBonusAmount = 0;
          OrderModel? order = orderController.trackModel;
          bool parcel = false;
          bool prescriptionOrder = false;
          bool taxIncluded = false;
          bool ongoing = false;
          bool showChatPermission = true;
          if (orderController.orderDetails != null && order != null) {
            parcel = order.orderType == 'parcel';
            prescriptionOrder = order.prescriptionOrder!;
            deliveryCharge = order.deliveryCharge!;
            couponDiscount = order.couponDiscountAmount!;
            discount = order.storeDiscountAmount! +
                order.flashAdminDiscountAmount! +
                order.flashStoreDiscountAmount!;
            tax = order.totalTaxAmount!;
            dmTips = order.dmTips!;
            taxIncluded = order.taxStatus!;
            additionalCharge = order.additionalCharge!;
            extraPackagingCharge = order.extraPackagingAmount!;
            referrerBonusAmount = order.referrerBonusAmount!;
            if (prescriptionOrder) {
              double orderAmount = order.orderAmount ?? 0;
              itemsPrice = (orderAmount + discount) -
                  ((taxIncluded ? 0 : tax) + deliveryCharge) -
                  dmTips -
                  additionalCharge;
            } else {
              for (OrderDetailsModel orderDetails
                  in orderController.orderDetails!) {
                for (AddOn addOn in orderDetails.addOns!) {
                  addOns = addOns + (addOn.price! * addOn.quantity!);
                }
                itemsPrice =
                    itemsPrice + (orderDetails.price! * orderDetails.quantity!);
              }
            }

            if (!parcel && order.store != null) {
              for (ZoneData zData
                  in AddressHelper.getUserAddressFromSharedPref()!.zoneData!) {
                if (zData.id == order.store!.zoneId) {
                  _isCashOnDeliveryActive = zData.cashOnDelivery;
                }
                for (Modules m in zData.modules!) {
                  if (m.id == order.store!.moduleId) {
                    _maxCodOrderAmount = m.pivot!.maximumCodOrderAmount;
                    break;
                  }
                }
              }
            }

            if (order.store != null) {
              if (order.store!.storeBusinessModel == 'commission') {
                showChatPermission = true;
              } else if (order.store!.storeSubscription != null &&
                  order.store!.storeBusinessModel == 'subscription') {
                showChatPermission = order.store!.storeSubscription!.chat == 1;
              } else {
                showChatPermission = false;
              }
            } else {
              showChatPermission = AuthHelper.isLoggedIn();
            }

            ongoing = (order.orderStatus != 'delivered' &&
                order.orderStatus != 'failed' &&
                order.orderStatus != 'canceled' &&
                order.orderStatus != 'refund_requested' &&
                order.orderStatus != 'refunded' &&
                order.orderStatus != 'refund_request_canceled');
          }
          double subTotal = itemsPrice + addOns;
          double total = itemsPrice +
              addOns -
              discount +
              (taxIncluded ? 0 : tax) +
              deliveryCharge -
              couponDiscount +
              dmTips +
              additionalCharge +
              extraPackagingCharge -
              referrerBonusAmount;

          return orderController.orderDetails != null &&
                  order != null &&
                  orderController.trackModel != null
              ? Column(children: [
                  ResponsiveHelper.isDesktop(context)
                      ? Container(
                          height: 64,
                          color:
                              Theme.of(context).primaryColor.withOpacity(0.10),
                          child: Center(
                              child: Text('order_details'.tr,
                                  style: robotoMedium)),
                        )
                      : const SizedBox(),
                  Expanded(
                      child: SingleChildScrollView(
                    controller: scrollController,
                    physics: const BouncingScrollPhysics(),
                    child: FooterView(
                        child: SizedBox(
                            width: Dimensions.webMaxWidth,
                            child: Column(
                              children: [
                                ResponsiveHelper.isDesktop(context)
                                    ? Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                            Expanded(
                                              flex: 6,
                                              child: OrderInfoWidget(
                                                order: order,
                                                ongoing: ongoing,
                                                parcel: parcel,
                                                prescriptionOrder:
                                                    prescriptionOrder,
                                                timerCancel: () =>
                                                    _timer?.cancel(),
                                                startApiCall: () =>
                                                    _startApiCall(),
                                                orderController:
                                                    orderController,
                                                showChatPermission:
                                                    showChatPermission,
                                              ),
                                            ),
                                            const SizedBox(
                                                width: Dimensions
                                                    .paddingSizeLarge),
                                            Expanded(
                                              flex: 4,
                                              child: OrderCalculationWidget(
                                                orderController:
                                                    orderController,
                                                order: order,
                                                ongoing: ongoing,
                                                parcel: parcel,
                                                prescriptionOrder:
                                                    prescriptionOrder,
                                                deliveryCharge: deliveryCharge,
                                                itemsPrice: itemsPrice,
                                                discount: discount,
                                                couponDiscount: couponDiscount,
                                                tax: tax,
                                                addOns: addOns,
                                                dmTips: dmTips,
                                                taxIncluded: taxIncluded,
                                                subTotal: subTotal,
                                                total: total,
                                                bottomView: _bottomView(
                                                    orderController,
                                                    order,
                                                    parcel,
                                                    total),
                                                extraPackagingAmount:
                                                    extraPackagingCharge,
                                                referrerBonusAmount:
                                                    referrerBonusAmount,
                                                timerCancel: () =>
                                                    _timer?.cancel(),
                                                startApiCall: () =>
                                                    _startApiCall(),
                                              ),
                                            ),
                                          ])
                                    : const SizedBox(),
                                ResponsiveHelper.isDesktop(context)
                                    ? const SizedBox()
                                    : OrderInfoWidget(
                                        order: order,
                                        ongoing: ongoing,
                                        parcel: parcel,
                                        prescriptionOrder: prescriptionOrder,
                                        timerCancel: () => _timer?.cancel(),
                                        startApiCall: () => _startApiCall(),
                                        orderController: orderController,
                                        showChatPermission: showChatPermission,
                                      ),
                                ResponsiveHelper.isDesktop(context)
                                    ? const SizedBox()
                                    : OrderCalculationWidget(
                                        orderController: orderController,
                                        order: order,
                                        ongoing: ongoing,
                                        parcel: parcel,
                                        prescriptionOrder: prescriptionOrder,
                                        deliveryCharge: deliveryCharge,
                                        itemsPrice: itemsPrice,
                                        discount: discount,
                                        couponDiscount: couponDiscount,
                                        tax: tax,
                                        addOns: addOns,
                                        dmTips: dmTips,
                                        taxIncluded: taxIncluded,
                                        subTotal: subTotal,
                                        total: total,
                                        bottomView: _bottomView(orderController,
                                            order, parcel, total),
                                        extraPackagingAmount:
                                            extraPackagingCharge,
                                        referrerBonusAmount:
                                            referrerBonusAmount,
                                        timerCancel: () => _timer?.cancel(),
                                        startApiCall: () => _startApiCall(),
                                      ),
                              ],
                            ))),
                  )),
                  ResponsiveHelper.isDesktop(context)
                      ? const SizedBox()
                      : _bottomView(orderController, order, parcel, total),
                ])
              : const Center(child: CircularProgressIndicator());
        })),
      ),
    );
  }

  void openDialog(BuildContext context, String imageUrl) => showDialog(
        context: context,
        builder: (BuildContext context) {
          return Dialog(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Dimensions.radiusLarge)),
            child: Stack(children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
                child: PhotoView(
                  tightMode: true,
                  imageProvider: NetworkImage(imageUrl),
                  heroAttributes: PhotoViewHeroAttributes(tag: imageUrl),
                ),
              ),
              Positioned(
                  top: 0,
                  right: 0,
                  child: IconButton(
                    splashRadius: 5,
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.cancel, color: Colors.red),
                  )),
            ]),
          );
        },
      );

  Widget _bottomView(OrderController orderController, OrderModel order,
      bool parcel, double totalPrice) {
    return Column(children: [
      !orderController.showCancelled
          ? Center(
              child: SizedBox(
                width: Dimensions.webMaxWidth,
                child: Row(children: [
                  ((order.orderStatus == 'pending' &&
                              order.paymentMethod != 'digital_payment') ||
                          order.orderStatus == 'accepted' ||
                          order.orderStatus == 'confirmed' ||
                          order.orderStatus == 'processing' ||
                          order.orderStatus == 'handover' ||
                          order.orderStatus == 'picked_up')
                      ? Expanded(
                          child: CustomButton(
                            buttonText:
                                parcel ? 'track_delivery'.tr : 'track_order'.tr,
                            margin: ResponsiveHelper.isDesktop(context)
                                ? null
                                : const EdgeInsets.all(
                                    Dimensions.paddingSizeSmall),
                            onPressed: () async {
                              _timer?.cancel();
                              await Get.toNamed(
                                      RouteHelper.getOrderTrackingRoute(
                                          order.id, widget.contactNumber))
                                  ?.whenComplete(() {
                                _startApiCall();
                              });
                            },
                          ),
                        )
                      : const SizedBox(),
                  (order.orderStatus == 'confirmed' ||
                          order.orderStatus == 'accepted' ||
                          order.orderStatus == 'confirmed' ||
                          order.orderStatus == 'processing' ||
                          order.orderStatus == 'handover' ||
                          order.orderStatus == 'picked_up')
                      ? Expanded(
                          child: Padding(
                            padding: ResponsiveHelper.isDesktop(context)
                                ? const EdgeInsets.all(
                                    Dimensions.paddingSizeSmall)
                                : const EdgeInsets.all(
                                    Dimensions.paddingSizeSmall),
                            child: TextButton(
                              style: TextButton.styleFrom(
                                  minimumSize: const Size(1, 50),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                        Dimensions.radiusDefault),
                                    side: BorderSide(
                                        width: 2,
                                        color: Theme.of(context).disabledColor),
                                  )),
                              onPressed: () {
                                orderController.setOrderCancelReason('');
                                Get.dialog(CancellationDialogueWidget(
                                    orderId: order.id,
                                    contactNumber: widget.contactNumber));
                              },
                              child: Text(
                                  parcel
                                      ? 'cancel_delivery'.tr
                                      : 'cancel_order'.tr,
                                  style: robotoBold.copyWith(
                                    color: Theme.of(context).disabledColor,
                                    fontSize: Dimensions.fontSizeLarge,
                                  )),
                            ),
                          ),
                        )
                      : const SizedBox(),
                  order.orderStatus == 'pending'
                      ? const SizedBox(width: Dimensions.paddingSizeSmall)
                      : const SizedBox(),
                  (order.orderStatus == 'pending' &&
                          (Get.find<AuthController>().isLoggedIn()
                              ? true
                              : (orderController.orderDetails != null &&
                                      orderController
                                          .orderDetails!.isNotEmpty &&
                                      orderController
                                              .orderDetails?[0].isGuest ==
                                          1
                                  ? true
                                  : false)))
                      ? Expanded(
                          child: Padding(
                          padding: ResponsiveHelper.isDesktop(context)
                              ? EdgeInsets.zero
                              : const EdgeInsets.all(
                                  Dimensions.paddingSizeSmall),
                          child: TextButton(
                            style: TextButton.styleFrom(
                                minimumSize: const Size(1, 50),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                      Dimensions.radiusDefault),
                                  side: BorderSide(
                                      width: 2,
                                      color: Theme.of(context).disabledColor),
                                )),
                            onPressed: () {
                              orderController.setOrderCancelReason('');
                              Get.dialog(CancellationDialogueWidget(
                                  orderId: order.id,
                                  contactNumber: widget.contactNumber));
                            },
                            child: Text(
                                parcel
                                    ? 'cancel_delivery'.tr
                                    : 'cancel_order'.tr,
                                style: robotoBold.copyWith(
                                  color: Theme.of(context).disabledColor,
                                  fontSize: Dimensions.fontSizeLarge,
                                )),
                          ),
                        ))
                      : const SizedBox(),
                ]),
              ),
            )
          : Center(
              child: Container(
                width: Dimensions.webMaxWidth,
                height: 50,
                margin: ResponsiveHelper.isDesktop(context)
                    ? null
                    : const EdgeInsets.all(Dimensions.paddingSizeSmall),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border.all(
                      width: 2, color: Theme.of(context).primaryColor),
                  borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                ),
                child: Text('order_cancelled'.tr,
                    style: robotoMedium.copyWith(
                        color: Theme.of(context).primaryColor)),
              ),
            ),
      !AuthHelper.isGuestLoggedIn() &&
              (order.orderStatus == 'delivered' &&
                  (parcel
                      ? order.deliveryMan != null
                      : (orderController.orderDetails!.isNotEmpty &&
                          orderController.orderDetails![0].itemCampaignId ==
                              null)))
          ? Center(
              child: Container(
                width: Dimensions.webMaxWidth,
                padding: ResponsiveHelper.isDesktop(context)
                    ? null
                    : const EdgeInsets.all(Dimensions.paddingSizeSmall),
                child: CustomButton(
                  buttonText: 'review'.tr,
                  onPressed: () {
                    List<OrderDetailsModel> orderDetailsList = [];
                    List<int?> orderDetailsIdList = [];
                    for (var orderDetail in orderController.orderDetails!) {
                      if (!orderDetailsIdList
                          .contains(orderDetail.itemDetails!.id)) {
                        orderDetailsList.add(orderDetail);
                        orderDetailsIdList.add(orderDetail.itemDetails!.id);
                      }
                    }
                    Get.toNamed(RouteHelper.getReviewRoute(),
                        arguments: RateReviewScreen(
                          orderDetailsList: orderDetailsList,
                          deliveryMan: order.deliveryMan,
                          orderID: order.id,
                        ));
                  },
                ),
              ),
            )
          : const SizedBox(),
      (order.orderStatus == 'failed' &&
              Get.find<SplashController>().configModel!.cashOnDelivery!)
          ? Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(
                width: Dimensions.webMaxWidth,
                child: Padding(
                  padding: ResponsiveHelper.isDesktop(context)
                      ? EdgeInsets.zero
                      : const EdgeInsets.all(Dimensions.paddingSizeSmall),
                  child: TextButton(
                    style: TextButton.styleFrom(
                        minimumSize: const Size(1, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(Dimensions.radiusDefault),
                          side: BorderSide(
                              width: 2, color: Theme.of(context).disabledColor),
                        )),
                    onPressed: () {
                      orderController.setOrderCancelReason('');
                      Get.dialog(CancellationDialogueWidget(
                          orderId: order.id,
                          contactNumber: widget.contactNumber));
                    },
                    child:
                        Text(parcel ? 'cancel_delivery'.tr : 'cancel_order'.tr,
                            style: robotoBold.copyWith(
                              color: Theme.of(context).disabledColor,
                              fontSize: Dimensions.fontSizeLarge,
                            )),
                  ),
                ),
              ),
            )

          //  Center(
          //     child: Container(
          //       width: Dimensions.webMaxWidth,
          //       padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
          //       child: CustomButton(
          //         buttonText: 'switch_to_cash_on_delivery'.tr,
          //         onPressed: () {
          //           Get.dialog(ConfirmationDialog(
          //               icon: Images.warning,
          //               description: 'are_you_sure_to_switch'.tr,
          //               onYesPressed: () {
          //                 orderController
          //                     .switchToCOD(order.id.toString())
          //                     .then((isSuccess) {
          //                   Get.back();
          //                   if (isSuccess) {
          //                     Get.back();
          //                   }
          //                 });
          //               }));
          //         },
          //       ),
          //     ),
          //   )

          : const SizedBox(),
    ]);
  }
}
