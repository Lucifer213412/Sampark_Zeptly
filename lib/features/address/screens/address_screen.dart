import 'dart:developer';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_ink_well.dart';
import 'package:zapitly_store_at_door/features/address/controllers/address_controller.dart';
import 'package:zapitly_store_at_door/features/address/widgets/address_confirmation_dialogue.dart';
import 'package:zapitly_store_at_door/common/widgets/address_widget.dart';
import 'package:zapitly_store_at_door/helper/auth_helper.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/helper/route_helper.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/util/styles.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_app_bar.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_snackbar.dart';
import 'package:zapitly_store_at_door/common/widgets/footer_view.dart';
import 'package:zapitly_store_at_door/common/widgets/menu_drawer.dart';
import 'package:zapitly_store_at_door/common/widgets/no_data_screen.dart';
import 'package:zapitly_store_at_door/common/widgets/not_logged_in_screen.dart';
import 'package:zapitly_store_at_door/common/widgets/web_page_title_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddressScreen extends StatefulWidget {
  final bool fromDashboard;
  const AddressScreen({super.key, this.fromDashboard = false});

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  final ScrollController scrollController = ScrollController();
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
    initCall();
  }

  void initCall() {
    if (AuthHelper.isLoggedIn()) {
      Get.find<AddressController>().getAddressList();
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isLoggedIn = AuthHelper.isLoggedIn();
    return GetBuilder<AddressController>(builder: (addressController) {
      return Scaffold(
        appBar: CustomAppBar(
            lang: longitude,
            lat: latitude,
            address: prefs?.getString('name') ?? 'your_location',
            title: 'my_address'.tr,
            backButton: widget.fromDashboard ? false : true),
        endDrawer: const MenuDrawer(),
        endDrawerEnableOpenDragGesture: false,
        floatingActionButton: ResponsiveHelper.isDesktop(context) || !isLoggedIn
            ? null
            : (addressController.addressList != null &&
                    addressController.addressList!.isEmpty)
                ? null
                : FloatingActionButton(
                    backgroundColor: Theme.of(context).primaryColor,
                    onPressed: () => Get.toNamed(RouteHelper.getAddAddressRoute(
                        false, false, 0,
                        isNavbar: true)),
                    child: Icon(Icons.add, color: Theme.of(context).cardColor),
                  ),
        floatingActionButtonLocation: ResponsiveHelper.isDesktop(context)
            ? FloatingActionButtonLocation.centerFloat
            : null,
        body: Container(
          height: context.height,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(ResponsiveHelper.isDesktop(context)
                  ? Images.addressCity
                  : Images.city),
              alignment: ResponsiveHelper.isDesktop(context)
                  ? Alignment.center
                  : Alignment.bottomCenter,
              fit: BoxFit.fitWidth,
            ),
          ),
          child: isLoggedIn
              ? RefreshIndicator(
                  onRefresh: () async {
                    await addressController.getAddressList();
                  },
                  child: SingleChildScrollView(
                    controller: scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      children: [
                        WebScreenTitleWidget(title: 'address'.tr),
                        Center(
                            child: FooterView(
                          minHeight: 0.45,
                          child: SizedBox(
                            width: Dimensions.webMaxWidth,
                            child: Column(
                              children: [
                                ResponsiveHelper.isDesktop(context)
                                    ? const SizedBox(
                                        height: Dimensions.paddingSizeSmall)
                                    : const SizedBox(),
                                addressController.addressList != null
                                    ? addressController.addressList!.isNotEmpty
                                        ? Padding(
                                            padding: ResponsiveHelper.isMobile(
                                                    context)
                                                ? const EdgeInsets.all(
                                                    Dimensions.paddingSizeSmall)
                                                : EdgeInsets.zero,
                                            child: GridView.builder(
                                              gridDelegate:
                                                  SliverGridDelegateWithFixedCrossAxisCount(
                                                crossAxisSpacing:
                                                    Dimensions.paddingSizeLarge,
                                                mainAxisSpacing:
                                                    ResponsiveHelper.isDesktop(
                                                            context)
                                                        ? Dimensions
                                                            .paddingSizeLarge
                                                        : 0.01,
                                                childAspectRatio:
                                                    ResponsiveHelper.isDesktop(
                                                            context)
                                                        ? 4
                                                        : 4,
                                                crossAxisCount:
                                                    ResponsiveHelper.isMobile(
                                                            context)
                                                        ? 1
                                                        : 3,
                                              ),
                                              physics:
                                                  const NeverScrollableScrollPhysics(),
                                              shrinkWrap: true,
                                              itemCount:
                                                  ResponsiveHelper.isDesktop(
                                                          context)
                                                      ? (addressController
                                                              .addressList!
                                                              .length +
                                                          1)
                                                      : addressController
                                                          .addressList!.length,
                                              itemBuilder: (context, index) {
                                                return (ResponsiveHelper
                                                            .isDesktop(
                                                                context) &&
                                                        (index ==
                                                            addressController
                                                                .addressList!
                                                                .length))
                                                    ? Container(
                                                        margin: const EdgeInsets
                                                            .only(
                                                            bottom: Dimensions
                                                                .paddingSizeSmall),
                                                        decoration:
                                                            BoxDecoration(
                                                          color:
                                                              Theme.of(context)
                                                                  .cardColor,
                                                          borderRadius: BorderRadius
                                                              .circular(Dimensions
                                                                  .radiusDefault),
                                                          boxShadow: [
                                                            BoxShadow(
                                                                color: Theme.of(
                                                                        context)
                                                                    .primaryColor
                                                                    .withOpacity(
                                                                        0.1),
                                                                blurRadius: 5,
                                                                spreadRadius: 1)
                                                          ],
                                                        ),
                                                        child: CustomInkWell(
                                                          onTap: () => Get
                                                              .toNamed(RouteHelper
                                                                  .getAddAddressRoute(
                                                                      false,
                                                                      false,
                                                                      0)),
                                                          padding: const EdgeInsets
                                                              .all(Dimensions
                                                                  .paddingSizeSmall),
                                                          radius: Dimensions
                                                              .radiusDefault,
                                                          child: Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              Icon(
                                                                  Icons
                                                                      .add_circle_outline,
                                                                  color: Theme.of(
                                                                          context)
                                                                      .primaryColor),
                                                              const SizedBox(
                                                                  height: Dimensions
                                                                      .paddingSizeSmall),
                                                              Text(
                                                                  'add_new_address'
                                                                      .tr,
                                                                  style: robotoRegular.copyWith(
                                                                      color: Theme.of(
                                                                              context)
                                                                          .primaryColor,
                                                                      fontSize:
                                                                          Dimensions
                                                                              .fontSizeSmall)),
                                                            ],
                                                          ),
                                                        ))
                                                    : AddressWidget(
                                                        address: addressController
                                                                .addressList![
                                                            index],
                                                        fromAddress: true,
                                                        onTap: () {
                                                          Get.toNamed(RouteHelper
                                                              .getMapRoute(
                                                                  addressController
                                                                          .addressList![
                                                                      index],
                                                                  'address',
                                                                  false));
                                                        },
                                                        onEditPressed: () {
                                                          Get.toNamed(RouteHelper
                                                              .getEditAddressRoute(
                                                                  addressController
                                                                          .addressList![
                                                                      index]));
                                                        },
                                                        onRemovePressed: () {
                                                          if (Get
                                                              .isSnackbarOpen) {
                                                            Get.back();
                                                          }
                                                          Get.dialog(
                                                            barrierDismissible:
                                                                false,
                                                            AddressConfirmDialogue(
                                                                icon: Images
                                                                    .locationConfirm,
                                                                title:
                                                                    'are_you_sure'
                                                                        .tr,
                                                                description:
                                                                    'you_want_to_delete_this_location'
                                                                        .tr,
                                                                onYesPressed:
                                                                    () {
                                                                  addressController
                                                                      .deleteUserAddressByID(
                                                                          addressController
                                                                              .addressList![index]
                                                                              .id,
                                                                          index)
                                                                      .then((response) {
                                                                    Get.back();
                                                                    showCustomSnackBar(
                                                                        response
                                                                            .message,
                                                                        isError:
                                                                            !response.isSuccess);
                                                                  });
                                                                }),
                                                          );
                                                        },
                                                      );
                                              },
                                            ),
                                          )
                                        : NoDataScreen(
                                            text: 'no_saved_address_found'.tr,
                                            fromAddress: true)
                                    : const Center(
                                        child: CircularProgressIndicator()),
                              ],
                            ),
                          ),
                        ))
                      ],
                    ),
                  ),
                )
              : NotLoggedInScreen(callBack: (value) {
                  initCall();
                  setState(() {});
                }),
        ),
        bottomNavigationBar: widget.fromDashboard
            ? Container(height: GetPlatform.isIOS ? 80 : 65)
            : const SizedBox(),
      );
    });
  }
}
