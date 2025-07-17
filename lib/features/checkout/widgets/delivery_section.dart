import 'dart:convert';
import 'dart:developer';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/common/widgets/address_widget.dart';
import 'package:zapitly_store_at_door/features/address/domain/models/address_model.dart';
import 'package:zapitly_store_at_door/features/checkout/controllers/checkout_controller.dart';
import 'package:zapitly_store_at_door/helper/auth_helper.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/helper/route_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/styles.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_dropdown.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_text_field.dart';
import 'package:zapitly_store_at_door/features/checkout/widgets/guest_delivery_address.dart';
import 'package:http/http.dart' as http;

class DeliverySection extends StatefulWidget {
  final CheckoutController checkoutController;
  final List<AddressModel> address;
  final List<DropdownItem<int>> addressList;
  final TextEditingController guestNameTextEditingController;
  final TextEditingController guestNumberTextEditingController;
  final TextEditingController guestEmailController;
  final FocusNode guestNumberNode;
  final FocusNode guestEmailNode;
  final String? lati;
  final String? longi;
  final int? storeId;

  const DeliverySection({
    super.key,
    this.lati,
    this.longi,
    this.storeId,
    required this.checkoutController,
    required this.address,
    required this.addressList,
    required this.guestNameTextEditingController,
    required this.guestNumberTextEditingController,
    required this.guestNumberNode,
    required this.guestEmailController,
    required this.guestEmailNode,
  });

  @override
  State<DeliverySection> createState() => _DeliverySectionState();
}

class _DeliverySectionState extends State<DeliverySection> {
  DateTime? _lastSnackbarTime; // Define this globally or in a controller
  bool showing = false;
  Future<bool> fetchAddress({
    required BuildContext context,
    required String latitude,
    required String longitude,
    required String storeId,
  }) async {
    setState(() {
      showing = true;
    });
    final Uri url = Uri.parse(
      'https://demo.aidigitalmart.com/grocery/api/v1/customer/order/select-address?lat=$latitude&lng=$longitude&store_id=$storeId',
    );

    try {
      print("API Response:11 $url");

      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString(AppConstants.token);

      var headers = {
        'Accept': 'application/json',
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
        'moduleId': '1',
        'zoneId': '[1]',
        'X-localization': 'en',
        'latitude': latitude,
        'longitude': longitude,
      };

      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('API Response: 11   $data');
        log("API Response: 11 $url");

        if (data['status'] == true) {
          setState(() {
            showing = false;
          });
          return true;
        } else {
          setState(() {
            showing = false;
          });
          if (_lastSnackbarTime == null ||
              DateTime.now().difference(_lastSnackbarTime!) >
                  const Duration(seconds: 3)) {
            _lastSnackbarTime = DateTime.now();

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                duration: Duration(seconds: 2),
                backgroundColor: Colors.red,
                content: Text(
                  'Store does not exist in this address range Please change address.',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            );
            setState(() {
              showing = false;
            });
            return false;
          }
        }
      } else {
        setState(() {
          showing = false;
        });
        print('API Failed: ${response.statusCode}');
      }
    } catch (e) {
      setState(() {
        showing = false;
      });
      print('Error: $e');
    }
    setState(() {
      showing = false;
    });

    // Default fallback
    return false;
  }

  bool isLoadingAddress = false;
  bool isAddressValidated = false;

  @override
  void initState() {
    super.initState();

    // Agar sirf ek hi valid address hai (0 index default hota hai mostly)
    if (widget.address.length == 2) {
      int defaultIndex = 1; // 1st actual address

      // Yeh isliye use hota hai taaki UI render ke baad kaam kare
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        setState(() {
          isLoadingAddress = true; // loading... dikhaao
        });

        final selectedAddress = widget.address[defaultIndex];

        // API se check karo ki store hai ya nahi
        bool isValid = await fetchAddress(
          context: context,
          latitude: selectedAddress.latitude!,
          longitude: selectedAddress.longitude!,
          storeId: widget.checkoutController.store?.id.toString() ?? '1',
        );

        setState(() {
          isLoadingAddress = false; // loading hataao
        });

        if (!isValid) {
          setState(() {});
          widget.checkoutController
              .setAddressIndex(null); // Ya 0 if default needed
          setState(() {});
          return; // Agar API ne bola "status: false", toh kuch mat karo
        }
        // ✅ Agar valid mila toh ab select karo
        widget.checkoutController.setAddressIndex(defaultIndex);
        widget.checkoutController.streetNumberController.text =
            selectedAddress.streetNumber ?? '';
        widget.checkoutController.houseController.text =
            selectedAddress.house ?? '';
        widget.checkoutController.floorController.text =
            selectedAddress.floor ?? '';

        // Distance calculate karo (agar zarurat hai)
        widget.checkoutController.getDistanceInKM(
          LatLng(
            double.parse(selectedAddress.latitude!),
            double.parse(selectedAddress.longitude!),
          ),
          LatLng(
            double.parse(widget.checkoutController.store!.latitude!),
            double.parse(widget.checkoutController.store!.longitude!),
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isGuestLoggedIn = AuthHelper.isGuestLoggedIn();
    bool takeAway = (widget.checkoutController.orderType == 'take_away');
    bool isDesktop = ResponsiveHelper.isDesktop(context);
    return Column(children: [
      isGuestLoggedIn
          ? GuestDeliveryAddress(
              checkoutController: widget.checkoutController,
              guestNumberNode: widget.guestNumberNode,
              guestNameTextEditingController:
                  widget.guestNameTextEditingController,
              guestNumberTextEditingController:
                  widget.guestNumberTextEditingController,
              guestEmailController: widget.guestEmailController,
              guestEmailNode: widget.guestEmailNode,
            )
          : !takeAway
              ? Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    boxShadow: [
                      BoxShadow(
                          color:
                              Theme.of(context).primaryColor.withOpacity(0.05),
                          blurRadius: 10)
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(
                      horizontal: Dimensions.paddingSizeLarge),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('deliver_to'.tr, style: robotoMedium),
                              TextButton.icon(
                                onPressed: () async {
                                  var address = await Get.toNamed(
                                      RouteHelper.getAddAddressRoute(
                                          true,
                                          false,
                                          widget.checkoutController.store!
                                              .zoneId));
                                  if (address != null) {
                                    setState(() => isLoadingAddress = true);

                                    bool isValid = await fetchAddress(
                                      context: context,
                                      latitude: address.latitude,
                                      longitude: address.longitude,
                                      storeId: widget
                                              .checkoutController.store?.id
                                              .toString() ??
                                          '1',
                                    );

                                    setState(() => isLoadingAddress = false);

                                    if (!isValid) {
                                      // ❌ Store out of range -> dropdown clear karo
                                      setState(() {
                                        widget.checkoutController
                                            .setAddressIndex(null);
                                      });
                                      return;
                                    }

                                    widget.checkoutController.getDistanceInKM(
                                      LatLng(double.parse(address.latitude),
                                          double.parse(address.longitude)),
                                      LatLng(
                                          double.parse(widget.checkoutController
                                              .store!.latitude!),
                                          double.parse(widget.checkoutController
                                              .store!.longitude!)),
                                    );
                                    widget
                                        .checkoutController
                                        .streetNumberController
                                        .text = address.streetNumber ?? '';
                                    widget.checkoutController.houseController
                                        .text = address.house ?? '';
                                    widget.checkoutController.floorController
                                        .text = address.floor ?? '';
                                  }
                                },
                                icon: const Icon(Icons.add, size: 20),
                                label: Text('add_new'.tr,
                                    style: robotoMedium.copyWith(
                                        fontSize: Dimensions.fontSizeSmall)),
                              ),
                            ]),
                        (widget.address.length == 1)
                            ? InkWell(
                                onTap: () async {},
                                child: Container(
                                  width: double.infinity,
                                  constraints: BoxConstraints(
                                      minHeight: isDesktop ? 90 : 75),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(
                                        Dimensions.radiusDefault),
                                    color: Theme.of(context)
                                        .primaryColor
                                        .withOpacity(0.1),
                                  ),
                                  child: const Padding(
                                    padding: EdgeInsets.fromLTRB(8, 12, 8, 8),
                                    child: Text(
                                      "  Add Your Address",
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ),
                              )
                            : Container(
                                width: double.infinity,
                                constraints: BoxConstraints(
                                    minHeight: isDesktop ? 90 : 60),
                                decoration: BoxDecoration(
                                  border: Border.all(width: 0.5),
                                  borderRadius: BorderRadius.circular(
                                      Dimensions.radiusDefault),
                                  // color: Theme.of(context)
                                  //     .primaryColor
                                  //     .withOpacity(0.1),
                                ),
                                child: showing == true
                                    ? Center(
                                        child: Align(
                                            alignment: Alignment.topLeft,
                                            child: Text("     Please Wait...")))
                                    : DropdownButtonHideUnderline(
                                        child: DropdownButton2(
                                          isExpanded: true,
                                          value: (widget.checkoutController
                                                          .addressIndex !=
                                                      null &&
                                                  widget.checkoutController
                                                          .addressIndex! >
                                                      0 &&
                                                  widget.checkoutController
                                                          .addressIndex! <
                                                      widget.address.length)
                                              ? widget.checkoutController
                                                  .addressIndex
                                              : null,
                                          onChanged: (int? newIndex) async {
                                            if (newIndex != null &&
                                                newIndex > 0 &&
                                                newIndex <
                                                    widget.address.length) {
                                              final selectedAddress =
                                                  widget.address[newIndex];

                                              // ✅ Call fetchAddress API to validate store availability
                                              bool isValid = await fetchAddress(
                                                context: context,
                                                latitude:
                                                    selectedAddress.latitude!,
                                                longitude:
                                                    selectedAddress.longitude!,
                                                storeId: widget
                                                        .checkoutController
                                                        .store
                                                        ?.id
                                                        .toString() ??
                                                    '1',
                                              );

                                              setState(() {
                                                isLoadingAddress =
                                                    false; // Hide loading
                                              });
                                              if (!isValid) {
                                                setState(() {});
                                                widget.checkoutController
                                                    .setAddressIndex(
                                                        null); // Ya 0 if default needed

                                                return; // ❌ Stop if no store in range
                                              }
                                              // ✅ Proceed if valid store found
                                              widget.checkoutController
                                                  .getDistanceInKM(
                                                LatLng(
                                                  double.parse(selectedAddress
                                                      .latitude!),
                                                  double.parse(selectedAddress
                                                      .longitude!),
                                                ),
                                                LatLng(
                                                  double.parse(widget
                                                      .checkoutController
                                                      .store!
                                                      .latitude!),
                                                  double.parse(widget
                                                      .checkoutController
                                                      .store!
                                                      .longitude!),
                                                ),
                                              );

                                              widget.checkoutController
                                                  .setAddressIndex(newIndex);
                                              widget
                                                  .checkoutController
                                                  .streetNumberController
                                                  .text = selectedAddress
                                                      .streetNumber ??
                                                  '';
                                              widget.checkoutController
                                                      .houseController.text =
                                                  selectedAddress.house ?? '';
                                              widget.checkoutController
                                                      .floorController.text =
                                                  selectedAddress.floor ?? '';
                                            }
                                          },
                                          items: List.generate(
                                              widget.address.length - 1,
                                              (index) {
                                            int actualIndex = index + 1;
                                            final addr =
                                                widget.address[actualIndex];
                                            return DropdownMenuItem(
                                              value: actualIndex,
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.fromLTRB(
                                                        4, 0, 4, 0),
                                                child: Text(
                                                  "House no.-${addr.house}, Street-${addr.streetNumber}, "
                                                  "${addr.floor != null ? 'Floor-${addr.floor}, ' : ''}"
                                                  "${addr.address ?? ''}",
                                                  style: const TextStyle(
                                                      fontSize: 14),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            );
                                          }),
                                          hint: Text(
                                            isLoadingAddress
                                                ? "Loading..."
                                                : "Choose Address",
                                            style: const TextStyle(
                                                color: Colors.black),
                                          ),
                                          style: TextStyle(
                                            color: Theme.of(context)
                                                .textTheme
                                                .bodyLarge
                                                ?.color,
                                            fontSize: 16,
                                          ),
                                          dropdownStyleData: DropdownStyleData(
                                            maxHeight: 1000,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      Dimensions.radiusDefault),
                                              border: Border.all(
                                                color: Colors.black,
                                                width: 0.8,
                                              ),
                                            ),
                                          ),
                                          buttonStyleData: ButtonStyleData(
                                            height: 50,
                                            decoration: BoxDecoration(
                                              color:
                                                  Theme.of(context).cardColor,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      Dimensions.radiusDefault),
                                              border: Border.all(
                                                  color: Colors.green,
                                                  width: 0.8),
                                            ),
                                          ),
                                        ),
                                      ),
                              )
                      ]))
              : const SizedBox(),
    ]);
  }
}
