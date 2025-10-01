import 'dart:convert';
import 'dart:developer';

import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:http/http.dart' as http;

import 'package:phone_numbers_parser/phone_numbers_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/common/controllers/theme_controller.dart';
import 'package:zapitly_store_at_door/features/home/screens/location_model.dart';
import 'package:zapitly_store_at_door/features/language/controllers/language_controller.dart';
import 'package:zapitly_store_at_door/features/location/controllers/location_controller.dart';
import 'package:zapitly_store_at_door/features/splash/controllers/splash_controller.dart';
import 'package:zapitly_store_at_door/features/profile/controllers/profile_controller.dart';
import 'package:zapitly_store_at_door/features/address/controllers/address_controller.dart';
import 'package:zapitly_store_at_door/features/address/domain/models/address_model.dart';
import 'package:zapitly_store_at_door/features/auth/controllers/auth_controller.dart';
import 'package:zapitly_store_at_door/features/location/widgets/permission_dialog_widget.dart';
import 'package:zapitly_store_at_door/helper/auth_helper.dart';
import 'package:zapitly_store_at_door/helper/custom_validator.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/helper/route_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/util/styles.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_app_bar.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_button.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_snackbar.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_text_field.dart';
import 'package:zapitly_store_at_door/common/widgets/footer_view.dart';
import 'package:zapitly_store_at_door/common/widgets/menu_drawer.dart';
import 'package:zapitly_store_at_door/features/location/screens/pick_map_screen.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:get/get.dart';

class AddAddressScreen extends StatefulWidget {
  final bool fromCheckout;
  final bool fromRide;
  final AddressModel? address;
  final int? zoneId;
  final bool forGuest;
  final bool fromNavBar;
  const AddAddressScreen(
      {super.key,
      required this.fromCheckout,
      required this.fromRide,
      this.address,
      this.zoneId,
      this.forGuest = false,
      this.fromNavBar = false});

  @override
  State<AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen> {
  final TextEditingController _levelController = TextEditingController();
  // final TextEditingController _addressController = TextEditingController();
  final TextEditingController _contactPersonNameController =
      TextEditingController();
  final TextEditingController _contactPersonNumberController =
      TextEditingController();
  final TextEditingController _streetNumberController = TextEditingController();
  final TextEditingController _houseController = TextEditingController();
  final TextEditingController _floorController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final FocusNode _addressNode = FocusNode();
  final FocusNode _levelNode = FocusNode();
  final FocusNode _nameNode = FocusNode();
  final FocusNode _numberNode = FocusNode();
  final FocusNode _streetNode = FocusNode();
  final FocusNode _houseNode = FocusNode();
  final FocusNode _floorNode = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  CameraPosition? _cameraPosition;
  late LatLng _initialPosition;
  bool _otherSelect = false;
  String? _countryDialCode =
      Get.find<AuthController>().getUserCountryCode().isNotEmpty
          ? Get.find<AuthController>().getUserCountryCode()
          : CountryCode.fromCountryCode(
                  Get.find<SplashController>().configModel!.country!)
              .dialCode;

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
    log("Latitudez pppppp: ${locationData['pincode']}");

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

    namez = locationData['name'];
    idz = locationData['id'];
    latitude = prefs.getString('latitude');
    longitude = prefs.getString('longitude');

    // ✅ Clear and add default
    addressesWithId.clear();
    addressesWithId.add({
      'address': "${locationData['name']}, ${locationData['address']}",
      'pincode': "${locationData['pincode']}",
      'id': "${locationData['id']}",
      'latitude': "${locationData['latitude']}",
      'longitude': "$longitude",
    });
    log("The address ee ${locationData['latitude']} ${longitude} ${locationData['id']}");

    // ✅ Set default as selected
    selectedAddressWithId = addressesWithId[0];
    addressid = selectedAddressWithId?['id'] ?? '';
    pincodecontroller.text = selectedAddressWithId?['pincode'] ?? '';
    ctcontroller.text = selectedAddressWithId?['address'] ?? '';

    // ✅ Await locationchecksss and call setState after data update
    if (latitude != null && longitude != null) {
      await locationchecksss(latitude, longitude); // wait until complete
    }

    setState(() {}); // ✅ Rebuild Dropdown after all addresses loaded
  }

  List<Map<String, String>> addressesWithId =
      []; // List to store the addresses and ids
  Map<String, String>? selectedAddressWithId; // Selected address and ID

  List<Locationmodel>? locationdart;
  var c = 0;
  var show = true;
  Future<void> locationchecksss(var lat, var long) async {
    try {
      var response = await http.get(Uri.parse(
          "${AppConstants.baseUrl}${AppConstants.listOfApartments}?lat=${lat.toString()}&lng=${long.toString()}&radius=1000"));

      if (response.statusCode == 200) {
        var jsondecodes = jsonDecode(response.body);

        if (jsondecodes.isNotEmpty) {
          for (var apartment in jsondecodes) {
            if (apartment['address'] != null &&
                apartment['id'] != null &&
                apartment['pin_code'] != null) {
              if (!addressesWithId
                  .any((a) => a['id'] == apartment['id'].toString())) {
                addressesWithId.add({
                  'address': "${apartment['name']}, ${apartment['address']}",
                  'pincode': apartment['pin_code'].toString(),
                  'id': apartment['id'].toString(),
                  'latitude': apartment['latitude'].toString(),
                  'longitude': apartment['longitude'].toString(),
                });
              }
            }
          }
          store = true;
          setState(() {
            show = false;
          });
        } else {
          c = 2;
          store = false;
          setState(() {
            show = false;
          });
        }
        log("%%%%%%% check society response $jsondecodes");
      } else {
        c = 2;
        notres = true;
        setState(() {
          show = false;
        });
      }
    } catch (e) {
      notres = true;
      c = 2;
      log("%%%%%%% the answers ${e}");
      setState(() {
        show = false;
      });
    }
  }

  var ctcontroller = TextEditingController();
  var pincodecontroller = TextEditingController();

  var addressid;
  @override
  void initState() {
    super.initState();
    fetchLatLng();
    fetchLonglat();
    initCall();

    if (widget.address != null) {
      splitPhoneNumber(widget.address!.contactPersonNumber!);
      _contactPersonNameController.text =
          widget.address!.contactPersonName ?? '';
      _emailController.text = widget.address!.email ?? '';
      _streetNumberController.text = widget.address!.streetNumber ?? '';
      _houseController.text = widget.address!.house ?? '';
      _floorController.text = widget.address!.floor ?? '';
    } else if (Get.find<ProfileController>().userInfoModel != null &&
        _contactPersonNameController.text.isEmpty) {
      _contactPersonNameController.text =
          '${Get.find<ProfileController>().userInfoModel!.fName} ${Get.find<ProfileController>().userInfoModel!.lName}';
      splitPhoneNumber(Get.find<ProfileController>().userInfoModel!.phone!);
    }
  }

  void initCall() {
    Get.find<LocationController>().setAddressTypeIndex(0, isUpdate: false);
    if (AuthHelper.isLoggedIn() &&
        Get.find<ProfileController>().userInfoModel == null) {
      Get.find<ProfileController>().getUserInfo();
    }
    if (widget.address == null) {
      _initialPosition = LatLng(
        double.parse(
            Get.find<SplashController>().configModel!.defaultLocation!.lat ??
                '0'),
        double.parse(
            Get.find<SplashController>().configModel!.defaultLocation!.lng ??
                '0'),
      );
    } else {
      Get.find<LocationController>().setUpdateAddress(widget.address!);
      _initialPosition = LatLng(
        double.parse(widget.address!.latitude ?? '0'),
        double.parse(widget.address!.longitude ?? '0'),
      );

      if (widget.address!.addressType == 'home') {
        Get.find<LocationController>().setAddressTypeIndex(0, isUpdate: false);
      } else if (widget.address!.addressType == 'office') {
        Get.find<LocationController>().setAddressTypeIndex(1, isUpdate: false);
      } else {
        Get.find<LocationController>().setAddressTypeIndex(2, isUpdate: false);
        _levelController.text = widget.address!.addressType!;
        _otherSelect = true;
      }
    }
  }

  void splitPhoneNumber(String number) async {
    try {
      PhoneNumber phoneNumber = PhoneNumber.parse(number);
      _countryDialCode = '+${phoneNumber.countryCode}';
      _contactPersonNumberController.text =
          phoneNumber.international.substring(_countryDialCode!.length);
    } catch (e) {
      debugPrint('number can\'t parse : $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      endDrawer: const MenuDrawer(),
      endDrawerEnableOpenDragGesture: false,
      appBar: CustomAppBar(
          lang: longitude,
          lat: latitude,
          address: prefs?.getString('name') ?? 'your_location',
          title: widget.forGuest
              ? 'set_address'.tr
              : widget.address == null
                  ? 'add_new_address'.tr
                  : 'update_address'.tr),
      body: SafeArea(
        child: GetBuilder<ProfileController>(builder: (profileController) {
          return GetBuilder<LocationController>(builder: (locationController) {
            return show == true
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : Column(children: [
                    Expanded(
                        child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                          vertical: Dimensions.paddingSizeSmall,
                          horizontal: Dimensions.paddingSizeLarge),
                      child: Center(
                          child: SizedBox(
                              width: Dimensions.webMaxWidth,
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(
                                        height: Dimensions.paddingSizeSmall),

                                    const SizedBox(
                                        height: Dimensions.paddingSizeSmall),
                                    SizedBox(
                                        height: 50,
                                        child: ListView.builder(
                                          shrinkWrap: true,
                                          scrollDirection: Axis.horizontal,
                                          itemCount: locationController
                                              .addressTypeList.length,
                                          itemBuilder: (context, index) =>
                                              Padding(
                                            padding: const EdgeInsets.only(
                                                right: Dimensions
                                                    .paddingSizeSmall),
                                            child: InkWell(
                                              onTap: () {
                                                _otherSelect = index == 2;
                                                locationController
                                                    .setAddressTypeIndex(index);
                                              },
                                              child: Container(
                                                padding: const EdgeInsets
                                                    .symmetric(
                                                    horizontal: Dimensions
                                                        .paddingSizeLarge,
                                                    vertical: Dimensions
                                                        .paddingSizeSmall),
                                                decoration: BoxDecoration(
                                                    borderRadius: BorderRadius.circular(
                                                        Dimensions
                                                            .radiusDefault),
                                                    color: locationController.addressTypeIndex == index
                                                        ? Theme.of(context)
                                                            .primaryColor
                                                            .withOpacity(0.1)
                                                        : Theme.of(context)
                                                            .cardColor,
                                                    boxShadow: locationController
                                                                .addressTypeIndex ==
                                                            index
                                                        ? null
                                                        : const [
                                                            BoxShadow(
                                                                color: Colors
                                                                    .black12,
                                                                spreadRadius: 1,
                                                                blurRadius: 5)
                                                          ],
                                                    border: Border.all(
                                                        color: locationController.addressTypeIndex == index
                                                            ? Theme.of(context)
                                                                .primaryColor
                                                            : Theme.of(context)
                                                                .disabledColor)),
                                                child: SizedBox(
                                                  height: 24,
                                                  width: 24,
                                                  child: Image.asset(
                                                    index == 0
                                                        ? Images.homeIcon
                                                        : index == 1
                                                            ? Images.workIcon
                                                            : Images.otherIcon,
                                                    color: locationController
                                                                .addressTypeIndex ==
                                                            index
                                                        ? Theme.of(context)
                                                            .primaryColor
                                                        : Theme.of(context)
                                                            .disabledColor,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        )),
                                    SizedBox(
                                        height: _otherSelect
                                            ? Dimensions.paddingSizeLarge
                                            : 0),
                                    _otherSelect
                                        ? CustomTextField(
                                            labelText:
                                                '${'level_name'.tr}(${'optional'.tr})',
                                            titleText: 'write_level_name'.tr,
                                            inputType: TextInputType.text,
                                            controller: _levelController,
                                            focusNode: _levelNode,
                                            nextFocus: _addressNode,
                                            capitalization:
                                                TextCapitalization.words,
                                          )
                                        : const SizedBox(),

                                    const SizedBox(
                                        height: Dimensions.paddingSizeLarge),
                                    widget.address != null
                                        ? Container(
                                            decoration: BoxDecoration(
                                                color: Colors.green.shade300,
                                                borderRadius:
                                                    BorderRadius.circular(10)),
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.all(8.0),
                                              child: Column(
                                                children: [
                                                  const Align(
                                                    alignment:
                                                        Alignment.topLeft,
                                                    child: Text(
                                                      "Current Address",
                                                      style: TextStyle(
                                                          color: Colors.black,
                                                          fontWeight:
                                                              FontWeight.w700),
                                                    ),
                                                  ),
                                                  Align(
                                                    alignment:
                                                        Alignment.topLeft,
                                                    child: Text(
                                                      widget.address?.address ??
                                                          "",
                                                      style: const TextStyle(
                                                          color: Colors.black,
                                                          fontWeight: FontWeight
                                                              .normal),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          )
                                        : const SizedBox(),

                                    const SizedBox(
                                        height:
                                            Dimensions.paddingSizeExtraLarge),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal:
                                              8.0), // Padding around text
                                      decoration: BoxDecoration(
                                        borderRadius:
                                            BorderRadius.circular(12.0),
                                        color: Colors.white, // Background color
                                        border: Border.all(
                                          color: Colors
                                              .grey.shade300, // Border color
                                          width: 0.5, // Border width
                                        ),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(5.0),
                                        child:
                                            DropdownButton<Map<String, String>>(
                                          value: selectedAddressWithId,
                                          hint: Text(
                                            widget.address == null
                                                ? "Select Location"
                                                : "Edit Location",
                                            style: const TextStyle(
                                                color: Colors.black),
                                          ),
                                          items: addressesWithId.map(
                                              (Map<String, String>
                                                  addressWithId) {
                                            bool isSelected =
                                                selectedAddressWithId ==
                                                    addressWithId;

                                            return DropdownMenuItem<
                                                Map<String, String>>(
                                              value: addressWithId,
                                              child: Container(
                                                margin: const EdgeInsets
                                                    .symmetric(
                                                    vertical:
                                                        10.0), // <-- margin between items
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Container(
                                                      height: 15,
                                                      width: 15,
                                                      decoration: BoxDecoration(
                                                        border: Border.all(
                                                          width: 1.5,
                                                          color: Colors
                                                              .black, // Always black outer border
                                                        ),
                                                        shape: BoxShape.circle,
                                                      ),
                                                      child: isSelected
                                                          ? Padding(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .all(
                                                                      3.0), // margin inside border
                                                              child: Container(
                                                                decoration:
                                                                    const BoxDecoration(
                                                                  color: Colors
                                                                      .green, // inner red circle
                                                                  shape: BoxShape
                                                                      .circle,
                                                                ),
                                                              ),
                                                            )
                                                          : null,
                                                    ),
                                                    const SizedBox(width: 10),
                                                    Expanded(
                                                      child: Text(
                                                          "${addressWithId['address']}."),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                          style: const TextStyle(
                                              color: Colors
                                                  .black), // Text color inside the dropdown
                                          icon: const Icon(
                                              Icons.arrow_drop_down,
                                              color: Colors
                                                  .black), // Arrow icon color
                                          isExpanded: true,
                                          underline:
                                              Container(), // No underline under the dropdown
                                          itemHeight: null,

                                          selectedItemBuilder:
                                              (BuildContext context) {
                                            return addressesWithId.map(
                                                (Map<String, String>
                                                    addressWithId) {
                                              return Align(
                                                alignment: Alignment.centerLeft,
                                                child: Text(
                                                  "${addressWithId['address']}.", // Only text when collapsed
                                                  style: const TextStyle(
                                                      color: Colors.black),
                                                ),
                                              );
                                            }).toList();
                                          },

                                          onChanged:
                                              (Map<String, String>? newValue) {
                                            setState(() {
                                              selectedAddressWithId = newValue;
                                              addressid = newValue?['id'] ?? '';
                                              pincodecontroller.text =
                                                  newValue?['pincode'] ?? '';
                                              ctcontroller.text =
                                                  newValue?['address'] ?? '';
                                              latitude =
                                                  newValue?['latitude']; // 🆕
                                              longitude =
                                                  newValue?['longitude'];
                                              log("The address ${ctcontroller.text.toString()} --- ${newValue?['latitude'] ?? ''} -- $longitude  $addressid"); // Set selected address to the TextField
                                            });
                                          },
                                        ),
                                      ),
                                    ),

                                    const SizedBox(
                                        height: Dimensions.paddingSizeLarge),
                                    SizedBox(
                                        height: widget.forGuest
                                            ? Dimensions.paddingSizeExtremeLarge
                                            : 0),
                                    CustomTextField(
                                      labelText: 'house/Flat',
                                      titleText: 'write_house_number'.tr,
                                      inputType: TextInputType.text,
                                      focusNode: _houseNode,
                                      nextFocus: _floorNode,
                                      controller: _houseController,
                                    ),

                                    const SizedBox(
                                        height: Dimensions.paddingSizeLarge),
                                    Row(children: [
                                      Expanded(
                                          child: CustomTextField(
                                        labelText: 'street_number'.tr,
                                        titleText: 'write_street_number'.tr,
                                        inputType: TextInputType.streetAddress,
                                        focusNode: _streetNode,
                                        nextFocus: _houseNode,
                                        controller: _streetNumberController,
                                      )),
                                      const SizedBox(
                                          width: Dimensions
                                              .paddingSizeExtremeLarge),
                                      Expanded(
                                        child: CustomTextField(
                                          labelText: 'floor'.tr,
                                          titleText: 'write_floor_number'.tr,
                                          inputType: TextInputType.text,
                                          focusNode: _floorNode,
                                          inputAction: TextInputAction.done,
                                          controller: _floorController,
                                        ),
                                      ),
                                    ]),
                                    const SizedBox(
                                        height: Dimensions.paddingSizeLarge),
                                    TextFormField(
                                      enabled: false,

                                      // inputType: TextInputType.streetAddress,
                                      controller: pincodecontroller,
                                      // focusNode: _addressNode,
                                      // showBorder: false,
                                      decoration: InputDecoration(
                                        labelText: 'Pincode',
                                        // hintText: 'e.g. Rahul',
                                        // prefixIcon: Icon(Icons.person),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                              12.0), // Border radius added
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(12.0),
                                          borderSide: const BorderSide(
                                              color: Colors
                                                  .blue), // Enabled border styling
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(12.0),
                                          borderSide: const BorderSide(
                                              color: Colors.green,
                                              width: 2.0), // Focused border
                                        ),
                                      ),
                                    ),
                                    // CustomTextField(
                                    //   labelText: 'Pincode',
                                    //   titleText: 'Pincode',
                                    //   // inputType: TextInputType.streetAddress,
                                    //   controller: pincodecontroller,
                                    //   // focusNode: _addressNode,
                                    //   // showBorder: false,
                                    //   isEnabled: false,
                                    // ),
                                    const SizedBox(
                                        height:
                                            Dimensions.paddingSizeExtremeLarge),
                                    CustomTextField(
                                      labelText: 'contact_person_name'.tr,
                                      titleText: 'write_name'.tr,
                                      inputType: TextInputType.name,
                                      controller: _contactPersonNameController,
                                      focusNode: _nameNode,
                                      nextFocus: _numberNode,
                                      capitalization: TextCapitalization.words,
                                    ),
                                    const SizedBox(
                                        height:
                                            Dimensions.paddingSizeExtremeLarge),

                                    CustomTextField(
                                      labelText: 'contact_person_number'.tr,
                                      titleText: 'write_number'.tr,
                                      controller:
                                          _contactPersonNumberController,
                                      focusNode: _numberNode,
                                      nextFocus: widget.forGuest
                                          ? _emailFocus
                                          : _streetNode,
                                      inputType: TextInputType.phone,
                                      isPhone: true,
                                      onCountryChanged:
                                          (CountryCode countryCode) {
                                        _countryDialCode = countryCode.dialCode;
                                      },
                                      countryDialCode: _countryDialCode ??
                                          Get.find<LocalizationController>()
                                              .locale
                                              .countryCode,
                                    ),
                                    const SizedBox(
                                        height:
                                            Dimensions.paddingSizeExtremeLarge),
                                    widget.forGuest
                                        ? CustomTextField(
                                            labelText: 'email'.tr,
                                            titleText: 'enter_email'.tr,
                                            controller: _emailController,
                                            focusNode: _emailFocus,
                                            nextFocus: _streetNode,
                                            inputType:
                                                TextInputType.emailAddress,
                                            prefixIcon: Icons.mail,
                                          )
                                        : const SizedBox(),

                                    const SizedBox(
                                        height: Dimensions.paddingSizeLarge),
                                  ]))),
                    )),
                    button(locationController),
                  ]);
          });
        }),
      ),
    );
  }

  void _checkPermission(Function onTap) async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      showCustomSnackBar('you_have_to_allow'.tr);
    } else if (permission == LocationPermission.deniedForever) {
      Get.dialog(const PermissionDialogWidget());
    } else {
      onTap();
    }
  }

  Widget button(LocationController locationController) {
    return Container(
      width: Dimensions.webMaxWidth,
      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
      child: CustomButton(
        radius: Dimensions.radiusSmall,
        isBold: false,
        isLoading: savees,
        buttonText: widget.forGuest
            ? 'done'.tr
            : widget.address == null
                ? 'save_location'.tr
                : 'update_address'.tr,
        onPressed: () async => _onSaveOrUpdateButtonPressed(locationController),
      ),
    );
  }

  void _onSaveOrUpdateButtonPressed(
      LocationController locationController) async {
    String numberWithCountryCode =
        _countryDialCode! + _contactPersonNumberController.text;
    PhoneValid phoneValid =
        await CustomValidator.isPhoneValid(numberWithCountryCode);
    numberWithCountryCode = phoneValid.phone;

    AddressModel? addressModel = _prepareAddressModel(
        locationController, phoneValid.isValid, numberWithCountryCode);
    if (addressModel == null) {
      return;
    }

    if (widget.forGuest) {
      addressModel.email = _emailController.text;
      Get.back(result: addressModel);
    } else {
      if (widget.address == null) {
        _addAddress(addressModel);
      } else {
        _updateAddress(addressModel);
      }
    }
  }

  AddressModel? _prepareAddressModel(LocationController locationController,
      bool isValid, String numberWithCountryCode) {
    setState(() {
      savees = true;
    });
    String? addressType =
        locationController.addressTypeList[locationController.addressTypeIndex];
    if (locationController.addressTypeIndex == 2) {
      addressType = _levelController.text.isNotEmpty
          ? _levelController.text.trim()
          : locationController
              .addressTypeList[locationController.addressTypeIndex];
    }

    if (ctcontroller.text.isEmpty) {
      setState(() {
        savees = false;
      });
      showCustomSnackBar('please_enter_the_delivery_address'.tr);
    } else if (_contactPersonNameController.text.isEmpty) {
      setState(() {
        savees = false;
      });
      showCustomSnackBar('please_enter_the_contact_person_name'.tr);
    } else if (_contactPersonNumberController.text.isEmpty) {
      setState(() {
        savees = false;
      });
      showCustomSnackBar('please_enter_the_phone_number'.tr);
    } else if (!isValid) {
      setState(() {
        savees = false;
      });
      showCustomSnackBar('invalid_phone_number'.tr);
    } else if (widget.forGuest && _emailController.text.isEmpty) {
      showCustomSnackBar('please_enter_contact_person_email'.tr);
      setState(() {
        savees = false;
      });
    } else if (_streetNumberController.text.isEmpty) {
      showCustomSnackBar('please enter the street number');
      setState(() {
        savees = false;
      });
    } else if (_houseController.text.isEmpty) {
      showCustomSnackBar('please enter the house/flat number');
      setState(() {
        savees = false;
      });
    } else {
      AddressModel addressModel = AddressModel(
        id: int.parse(addressid),
        addressType: addressType,
        pincode: pincodecontroller.text.toString(),
        contactPersonName: _contactPersonNameController.text,
        contactPersonNumber:
            _countryDialCode! + _contactPersonNumberController.text,
        address: ctcontroller.text,
        latitude: latitude.toString(),
        longitude: longitude.toString(),
        zoneId: locationController.zoneID,
        streetNumber: _streetNumberController.text,
        house: _houseController.text,
        floor: _floorController.text,
      );
      return addressModel;
    }
    return null;
  }

  var savees = false;

  void _addAddress(AddressModel addressModel) {
    Get.find<AddressController>()
        .addAddress(addressModel, widget.fromCheckout, widget.zoneId)
        .then((response) {
      if (response.isSuccess && !widget.fromCheckout) {
        widget.fromNavBar
            ? Get.back()
            : Get.offNamed(RouteHelper.getAddressRoute());

        setState(() {
          savees = false;
        });

        showCustomSnackBar('new_address_added_successfully'.tr, isError: false);
      } else if (response.isSuccess && widget.fromCheckout) {
        AddressModel? addressModel;
        try {
          addressModel = Get.find<AddressController>().addressList![0];
        } catch (_) {}
        Get.back(result: addressModel);
        showCustomSnackBar(response.message, isError: false);
      } else {
        showCustomSnackBar(response.message);
      }
    });
  }

  void _updateAddress(AddressModel addressModel) {
    Get.find<AddressController>()
        .updateAddress(addressModel, widget.address!.id)
        .then((response) {
      if (response.isSuccess) {
        Get.back();
        showCustomSnackBar(response.message, isError: false);
      } else {
        showCustomSnackBar(response.message);
      }
    });
  }
}
