import 'dart:developer';
import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/features/order/controllers/order_controller.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/styles.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_app_bar.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_button.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_text_field.dart';

class RefundRequestScreen extends StatefulWidget {
  final String? orderId;
  const RefundRequestScreen({super.key, required this.orderId});

  @override
  State<RefundRequestScreen> createState() => _RefundRequestScreenState();
}

class _RefundRequestScreenState extends State<RefundRequestScreen> {
  final TextEditingController _noteController = TextEditingController();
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
    Get.find<OrderController>().selectReason(0, isUpdate: false);
    Get.find<OrderController>().pickRefundImage(true);
    Get.find<OrderController>().getRefundReasons();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
          lang: longitude,
          lat: latitude,
          address: prefs?.getString('name') ?? 'your_location',
          title: 'refund_request'.tr),
      body: SafeArea(
        child: GetBuilder<OrderController>(builder: (orderController) {
          return Center(
            child: (orderController.refundReasons != null &&
                    orderController.refundReasons!.isNotEmpty)
                ? Container(
                    width: context.width > 700 ? 700 : context.width,
                    padding:
                        const EdgeInsets.all(Dimensions.paddingSizeDefault),
                    alignment: Alignment.center,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('what_is_wrong_with_this_order'.tr,
                                        style: robotoBold.copyWith(
                                            fontSize:
                                                Dimensions.fontSizeDefault)),
                                    const SizedBox(
                                        height: Dimensions.paddingSizeDefault),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal:
                                              Dimensions.paddingSizeSmall),
                                      decoration: BoxDecoration(
                                          color: Theme.of(context).cardColor,
                                          borderRadius: BorderRadius.circular(
                                              Dimensions.radiusSmall),
                                          border: Border.all(
                                              color: Theme.of(context)
                                                  .disabledColor)),
                                      child: DropdownButton<String>(
                                        value: orderController.refundReasons![
                                            orderController
                                                .selectedReasonIndex],
                                        items: orderController.refundReasons!
                                            .map((String? items) {
                                          return DropdownMenuItem(
                                              value: items,
                                              child: Text(items!.tr));
                                        }).toList(),
                                        onChanged: (value) {
                                          orderController.selectReason(
                                              orderController.refundReasons!
                                                  .indexOf(value));
                                          if (_noteController.text.isNotEmpty) {
                                            _noteController.text = '';
                                          }
                                          if (orderController.refundImage !=
                                              null) {
                                            orderController
                                                .pickRefundImage(true);
                                          }
                                        },
                                        isExpanded: true,
                                        underline: const SizedBox(),
                                      ),
                                    ),
                                    const SizedBox(
                                        height: Dimensions.paddingSizeLarge),
                                    orderController.selectedReasonIndex != 0
                                        ? Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                                Text('additional_note'.tr,
                                                    style: robotoMedium),
                                                const SizedBox(
                                                    height: Dimensions
                                                        .paddingSizeDefault),
                                                Container(
                                                  decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              Dimensions
                                                                  .radiusSmall),
                                                      border: Border.all(
                                                          color: Theme.of(
                                                                  context)
                                                              .disabledColor)),
                                                  child: CustomTextField(
                                                    controller: _noteController,
                                                    titleText:
                                                        'ex_please_provide_any_note'
                                                            .tr,
                                                    maxLines: 3,
                                                    inputType:
                                                        TextInputType.multiline,
                                                    inputAction:
                                                        TextInputAction.newline,
                                                    capitalization:
                                                        TextCapitalization
                                                            .sentences,
                                                  ),
                                                ),
                                                const SizedBox(
                                                    height: Dimensions
                                                        .paddingSizeLarge),
                                                DottedBorder(
                                                  color: Theme.of(context)
                                                      .disabledColor,
                                                  strokeWidth: 2,
                                                  strokeCap: StrokeCap.butt,
                                                  dashPattern: const [8, 5],
                                                  padding:
                                                      const EdgeInsets.all(0),
                                                  borderType: BorderType.RRect,
                                                  radius: const Radius.circular(
                                                      Dimensions.radiusSmall),
                                                  child: Stack(children: [
                                                    ClipRRect(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              Dimensions
                                                                  .radiusSmall),
                                                      child: orderController
                                                                  .refundImage !=
                                                              null
                                                          ? GetPlatform.isWeb
                                                              ? Image.network(
                                                                  orderController
                                                                      .refundImage!
                                                                      .path,
                                                                  width: context
                                                                      .width,
                                                                  height: 150,
                                                                  fit: BoxFit
                                                                      .cover,
                                                                )
                                                              : Image.file(
                                                                  File(orderController
                                                                      .refundImage!
                                                                      .path),
                                                                  width: context
                                                                      .width,
                                                                  height: 150,
                                                                  fit: BoxFit
                                                                      .cover,
                                                                )
                                                          : InkWell(
                                                              onTap: () =>
                                                                  orderController
                                                                      .pickRefundImage(
                                                                          false),
                                                              child: Container(
                                                                width: context
                                                                    .width,
                                                                height: 150,
                                                                alignment:
                                                                    Alignment
                                                                        .center,
                                                                child: Column(
                                                                    mainAxisAlignment:
                                                                        MainAxisAlignment
                                                                            .center,
                                                                    children: [
                                                                      Icon(
                                                                          Icons
                                                                              .cloud_download_rounded,
                                                                          size:
                                                                              34,
                                                                          color:
                                                                              Theme.of(context).disabledColor),
                                                                      const SizedBox(
                                                                          height:
                                                                              Dimensions.paddingSizeSmall),
                                                                      Text(
                                                                          'upload_image'
                                                                              .tr,
                                                                          style: robotoMedium.copyWith(
                                                                              fontSize: Dimensions.fontSizeExtraLarge,
                                                                              color: Theme.of(context).disabledColor)),
                                                                    ]),
                                                              ),
                                                            ),
                                                    ),
                                                    orderController
                                                                .refundImage !=
                                                            null
                                                        ? Positioned(
                                                            bottom: 0,
                                                            right: 0,
                                                            top: 0,
                                                            left: 0,
                                                            child: InkWell(
                                                              onTap: () =>
                                                                  orderController
                                                                      .pickRefundImage(
                                                                          false),
                                                              child: Container(
                                                                decoration:
                                                                    BoxDecoration(
                                                                  borderRadius:
                                                                      BorderRadius.circular(
                                                                          Dimensions
                                                                              .radiusSmall),
                                                                ),
                                                                child:
                                                                    Container(
                                                                  margin:
                                                                      const EdgeInsets
                                                                          .all(
                                                                          25),
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    border: Border.all(
                                                                        width:
                                                                            2,
                                                                        color: Theme.of(context)
                                                                            .disabledColor),
                                                                    shape: BoxShape
                                                                        .circle,
                                                                  ),
                                                                  child: Icon(
                                                                      Icons
                                                                          .camera_alt,
                                                                      color: Theme.of(
                                                                              context)
                                                                          .disabledColor),
                                                                ),
                                                              ),
                                                            ),
                                                          )
                                                        : const SizedBox(),
                                                  ]),
                                                ),
                                              ])
                                        : const SizedBox(),
                                  ]),
                            ),
                          ),
                          CustomButton(
                            buttonText: 'submit_refund_request'.tr,
                            isLoading: orderController.isLoading,
                            onPressed: () =>
                                orderController.submitRefundRequest(
                                    _noteController.text.trim(),
                                    widget.orderId),
                          ),
                        ]),
                  )
                : const CircularProgressIndicator(),
          );
        }),
      ),
    );
  }
}
