import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/common/controllers/theme_controller.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_image.dart';
import 'package:dropdown_button2/dropdown_button2.dart';

import 'package:table_calendar/table_calendar.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_text_field.dart';
import 'package:zapitly_store_at_door/common/widgets/footer_view.dart';
import 'package:zapitly_store_at_door/common/widgets/web_menu_bar.dart';
import 'package:zapitly_store_at_door/features/address/controllers/address_controller.dart';
import 'package:zapitly_store_at_door/features/address/domain/models/address_model.dart';
import 'package:zapitly_store_at_door/features/home/screens/apply_susb_coupon_model.dart';
import 'package:zapitly_store_at_door/features/home/screens/subscoupon_model.dart';
import 'package:zapitly_store_at_door/features/profile/controllers/profile_controller.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:http/http.dart' as http;
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/util/styles.dart';

class Dailyorderui extends StatefulWidget {
  final String? name;
  final String? image;
  final String? price;
  final String? quantity;
  final String? itemid;
  final String? storeid;
  final String? categoryid;
  final String? moduleid;
  const Dailyorderui(
      {super.key,
      this.name,
      this.image,
      this.moduleid,
      this.categoryid,
      this.price,
      this.quantity,
      this.itemid,
      this.storeid});

  @override
  State<Dailyorderui> createState() => _DailyorderuiState();
}

class _DailyorderuiState extends State<Dailyorderui> {
  DateTime _focusedDay = DateTime.now();
  // .add(Duration(days: 1)); // Start from the next day
  DateTime _selectedDay = DateTime.now();
  // .add(Duration(days: 1)); // Initially set to today
  DateTime _today = DateTime.now(); // Reference to today's date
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
    log(" %%%%% iddddddddddd $id $name $latitude");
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

  String _formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date); // Format the date as required
  }

  void fetchLatLng() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    Map<String, String?> locationData = await fetchFullLocation();

    log("IDz: ${locationData['id']}");
    log("Namez: $namez ${locationData['name']}");

    log("Latitudez: ${locationData['latitude']}");
    log("Zone IDz: ${locationData['zoneid']}");
    log("Countryz: ${locationData['country']}");
    namez = locationData['name'];
    idz = locationData['id'];
    // Fetch the saved latitude and longitude
    latitude = prefs.getString('latitude');
    longitude = prefs.getString('longitude');
    log("tttttttttttttttttttttttttt $latitude");
    log("tttttttttttttttttttttttttt $longitude");

    if (latitude != null && longitude != null) {
      // locationchecksss(latitude, longitude);

      // await homelocationmarket(lat: latitude, long: longitude);
    }
    log("the lll $latitude $longitude");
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
  var loading = false;
  void dailysubscription(
      {var storeid,
      var itemid,
      var quantity,
      var startdate,
      var pincode,
      var timeduration,
      var couponid,
      var address}) async {
    var url = Uri.parse("${AppConstants.baseUrl}${AppConstants.subscriptions}");

    var headers = {
      'Accept': 'application/json',
      'Content-Type':
          'application/json', // Ensure the server interprets the body as JSON
      'Authorization': 'Bearer ${prefs?.getString(AppConstants.token)}',
    };

    var body = jsonEncode({
      "module_id": '1',
      "store_id": storeid.toString(),
      "start_date": startdate,
      "frequency": "daily",
      'time_duration': '$timeduration',
      'coupon_id': '$couponid',
      "item_id": itemid,
      "address": address,
      "pincode": pincode,
      "details": [
        {"quantity": quantity, "date": null, "day": null}
      ]
    });
    log(" the ahirs store id  body $body ->>>>>>>>>>>>>>> $headers");
    setState(() {
      loading = true;
    });
    try {
      var response = await http.post(url, headers: headers, body: body);

      if (response.statusCode == 200) {
        log('Success: ${response.body}');
        var mes = jsonDecode(response.body);
        setState(() {
          loading = false;
        });
        showCustomDialog(context);
        // Get.back();
      } else {
        log('Failed: ${response.statusCode}, Response: ${response.body}');
        var mes = jsonDecode(response.body);
        setState(() {
          loading = false;
        });
        if (mes['errors'][0]["message"] ==
            "The start date must be a date after today.") {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.red,
              content: Text("${mes['errors'][0]["message"]}"),
              duration: const Duration(
                  seconds: 2), // How long the SnackBar will be visible
            ),
          );
          return;
        } else if (mes['message'] == 'This item has already been subscribed.') {
          var mes = jsonDecode(response.body);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.red,
              content: Text("${['message']}"),
              duration: const Duration(
                  seconds: 2), // How long the SnackBar will be visible
            ),
          );
          return;
        } else {}
        // Get.back(); // Navigate back after success
      }
    } catch (e) {
      log('Exception: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          content: Text("This item has already been subscribed."),
          duration:
              Duration(seconds: 2), // How long the SnackBar will be visible
        ),
      );
      setState(() {
        loading = false;
      });
    }
  }

  void showCustomDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Container(
            height: 240,
            child: Column(
              children: [
                Image.asset(
                    Get.find<ThemeController>().darkTheme
                        ? Images.congratulationDark
                        : Images.congratulationLight,
                    width: 100,
                    height: 100),
                Text('congratulations'.tr,
                    style: robotoMedium.copyWith(
                        fontSize: Dimensions.fontSizeLarge)),
                const SizedBox(height: Dimensions.paddingSizeSmall),
                const Text("Congratulations your subscribtion has been done"),
                const SizedBox(
                  height: 20,
                ),
                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                  },
                  child: Container(
                    // height: 100,
                    width: double.infinity,
                    color: Colors.green,
                    child: const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Center(
                        child: Text(
                          "Ok",
                          style: TextStyle(color: Colors.white, fontSize: 20),
                        ),
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }

  var zoness;

  void fetchLonglat() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    Map<String, String?> locationData = await fetchFullLocation();

    log("IDz: ${locationData['id']}");
    log("Namez: $namez ${locationData['name']}");

    log("Latitudez: ${locationData['latitude']}");
    log("Zone IDz: ${locationData['zoneid']}");
    log("Countryz: ${locationData['country']}");
    namez = locationData['name'];
    idz = locationData['id'];
    zoness = prefs?.getString('zoneid');

    // Fetch the saved latitude and longitude
    latitude = prefs.getString('latitude');
    longitude = prefs.getString('longitude');
    log("tttttttttttttttttttttttttt $latitude");
    log("tttttttttttttttttttttttttt $longitude");

    if (latitude != null && longitude != null) {
      locationchecksss(latitude, longitude);

      // await homelocationmarket(lat: latitude, long: longitude);
    }
    log("the lll $latitude $longitude");
    if (prefs.getString('latitude') == null ||
        prefs.getString('longitude') == null) {
      // getUserCurrentLocation();
    }
    setState(() {});
  }

  List<Map<String, String>> addressesWithId =
      []; // List to store the addresses and ids
  Map<String, String>? selectedAddressWithId;
  var c = 0;

  List<Subscouponmodel>? allcouponlist;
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

  String? selectedSlot;

  Future<void> apifunction() async {
    String apiUrl = "${AppConstants.baseUrl}/api/v1/coupon/list/new";

    Map<String, String> headers = {
      "Content-Type": "application/json",
      "Accept": "application/json",
      "Authorization": "Bearer YOUR_AUTH_TOKEN", // Replace with actual token
      "latitude": "28.4455326",
      "longitude": "77.0431213",
      "moduleid": "${widget.moduleid}",
      "x-localization": "en",
      "zoneid": "[1]",
    };
    String totalPriceStr =
        widget.price?.replaceAll(RegExp(r'[^0-9.]'), '') ?? "";
    String quantityStr =
        widget.quantity?.replaceAll(RegExp(r'[^0-9.]'), '') ?? "0";

    double totalPrice = double.parse(totalPriceStr);
    double quantity = double.parse(quantityStr);

    double singlePrice = (quantity != 0) ? totalPrice / quantity : 0;

    print(singlePrice);

    Map<String, dynamic> body = {
      "user_id": "${Get.find<ProfileController>().userInfoModel?.id}",
      "module_id": "${widget.moduleid}",
      "store_id": "${widget.storeid}",
      "details": [
        {
          "item_name": "${widget.name}",
          "item_id": "${widget.itemid}",
          "category_id": "${widget.categoryid}",
          "quantity": "${widget.quantity}",
          "price": "$singlePrice",
          "total_price": "${widget.price}",
          "subscription": "Daily"
        }
      ]
    };
    log("the body of this is the $body");
    try {
      var response = await http.post(
        Uri.parse(apiUrl),
        headers: headers,
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        allcouponlist =
            subscouponmodelFromJson(jsonDecode(jsonEncode(response.body)));
        if (ResponsiveHelper.isDesktop(context)) {
          List<Subscouponmodel> filteredCoupons = (allcouponlist ?? [])
              .where((coupon) =>
                  coupon.cKey == "Subscription" && coupon.cValue == "Daily")
              .toList();
          log("the filter length ${filteredCoupons.length}");
          if (filteredCoupons.isEmpty) {
            showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  title: const Text('Error'),
                  content: const Text('Coupon not found!'),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop(); // Close the dialog
                      },
                      child: const Text('OK'),
                    ),
                  ],
                );
              },
            );
          } else {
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
                            itemCount: filteredCoupons?.length ?? 0,
                            shrinkWrap: true,
                            itemBuilder: (context, index) {
                              var coupon = filteredCoupons[index];
                              return InkWell(
                                onTap: () {
                                  // widget.checkoutController.couponController
                                  //         .text =
                                  couponcode = coupon.code.toString() ?? "";

                                  couponidss = coupon.id.toString() ?? "";
                                  log("the couponidss ${couponidss}");
                                  setState(() {});
                                  Navigator.pop(context);
                                },
                                child: Container(
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 8.0),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8.0),
                                    boxShadow: [
                                      const BoxShadow(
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
                                              coupon.discountType == 'percent'
                                                  ? Images.percentCouponOffer
                                                  : coupon.couponType ==
                                                          'free_delivery'
                                                      ? Images.freeDelivery
                                                      : Images.money,
                                              height: 25,
                                              width: 25,
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              "${coupon.discount} ${coupon.discountType == 'percent' ? '%' : ''}",
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            Text(
                                              coupon.store?.name ?? "",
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
                                                "${coupon.title}",
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                "${formatDate(coupon.startDate.toString() ?? "")} to ${formatDate(coupon.expireDate.toString() ?? "")} ",
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                "*Min Purchase of ${coupon.discount}",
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
          }
        } else {
          List<Subscouponmodel> filteredCoupons = (allcouponlist ?? [])
              .where((coupon) =>
                  coupon.cKey == "Subscription" && coupon.cValue == "Daily")
              .toList();
          log("the filter length ${filteredCoupons.length}");
          if (filteredCoupons.length == 0) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Coupon not found!',
                  style: TextStyle(color: Colors.white),
                ),
                backgroundColor: Colors.red,
                duration: Duration(seconds: 1),
              ),
            );
          } else {
            showModalBottomSheet(
              context: context,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              builder: (context) {
                return Container(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: ListView.builder(
                      itemCount: filteredCoupons?.length ?? 0,
                      shrinkWrap: true,
                      itemBuilder: (context, index) {
                        var coupon =
                            filteredCoupons[index]; // Filtered list ka item
                        return filteredCoupons.length == 0
                            ? const Center(
                                child: Text(
                                  "No Coupons Found",
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                ),
                              )
                            : InkWell(
                                onTap: () {
                                  couponcode = coupon.code.toString();

                                  couponidss = coupon.id.toString() ?? "";
                                  log("the couponidss ${couponidss}");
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
                                        /// **Left Column - Discount Icon & Text**
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Image.asset(
                                              coupon.discountType == 'percent'
                                                  ? Images.percentCouponOffer
                                                  : coupon.couponType ==
                                                          'free_delivery'
                                                      ? Images.freeDelivery
                                                      : Images.money,
                                              height: 25,
                                              width: 25,
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              "${coupon.discount} ${coupon.discountType == 'percent' ? '%' : ''}",
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            Text(
                                              coupon.store?.name ?? "",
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
                                            color: Colors.grey),
                                        const SizedBox(width: 10),

                                        /// **Right Column - Coupon Details**
                                        Expanded(
                                          flex: 3,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                coupon.title ?? "",
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                "${formatDate(coupon.startDate.toString())} to ${formatDate(coupon.expireDate.toString())}",
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                "*Min Purchase of ${coupon.minPurchase}",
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
                );
              },
            );
          }
        }
        print("API Response: ${response.body}");
      } else {
        print("Error: ${response.statusCode} - ${response.body}");
      }
    } catch (e) {
      print("API Error: $e");
    }
  }

  var ctcontroller = TextEditingController();
  var pincodecontroller = TextEditingController();
  var _houseController = TextEditingController();
  var couponcode = " Add Voucher";
  var couponidss;
  var _streetNumberController = TextEditingController();
  var _floorController = TextEditingController();
  List<AddressModel>? addressdrop;
  var addressid;
  void locationchecksss(var lat, var long) async {
    try {
      log("the %%%%%%% $lat and $long");
      var response = await http.get(Uri.parse(
          "${AppConstants.baseUrl}${AppConstants.listOfApartments}?lat=${lat.toString()}&lng=${long.toString()}&radius=500"));
      if (response.statusCode == 200) {
        var jsondecodes = jsonDecode(response.body);
        addressesWithId.clear(); // Clear the previous list
        if (jsondecodes.isNotEmpty) {
          for (var apartment in jsondecodes) {
            if (apartment['address'] != null &&
                apartment['id'] != null &&
                apartment['pin_code'] != null) {
              // Add both address and id to the list
              addressesWithId.add({
                'address': apartment['address'],
                'pincode': apartment['pin_code'].toString(),
                'id': apartment['id'].toString(),
              });
            }
          }
          store = true;
          setState(() {});
        } else {
          c = 2;
          store = false;
          log("%%%%%%% the data is not found ");
          setState(() {});
        }
        log("%%%%%%% check society response $jsondecodes");
      } else {
        c = 2;

        notres = true;
        log("%%%%%%% check society response ${response.statusCode}");
        setState(() {});
      }
    } catch (e) {
      notres = true;
      c = 2;

      log("%%%%%%% the answers $e");
      setState(() {});
    }
  }

  Applysubscritpioncoupon? applycoupons;
  void checkcoupon({var code, var storeid}) async {
    try {
      var url = Uri.parse(
          "${AppConstants.baseUrl}/api/v1/coupon/apply?code=$code&store_id=$storeid");
      SharedPreferences sharedPreferences = await Get.find<SharedPreferences>();

      var tokenss = await sharedPreferences.getString(AppConstants.token);
      if (tokenss == null) {
        log("Error: Token not found!");
        return;
      }

      var headers = {
        "moduleId": "1",
        "Content-Type": "application/json;charset=UTF-8",
        "zoneId": "1",
        "X-localization":
            "${sharedPreferences.getString(AppConstants.languageCode) ?? AppConstants.languages[0].languageCode!}",
        "latitude": "$latitude",
        "longitude": "$longitude",
        "Authorization": "Bearer $tokenss"
      };

      log("Requesting: $url with headers: $headers");

      var response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        applycoupons = applysubscritpioncouponFromJson(
            jsonDecode(jsonEncode(response.body)));
        log("api chl gyi yeh ${response.body}");
        double totalAmount =
            double.tryParse(widget.price!.replaceAll(RegExp(r'[^0-9]'), '')) ??
                0.0;
        double minPurchase = (applycoupons?.minPurchase ?? 0).toDouble();
        String discountType = applycoupons?.discountType ?? "";
        double discountPercent = (applycoupons?.discount ?? 0).toDouble();
        double discountAmount = (applycoupons?.discount ?? 0).toDouble();
        double maxDiscount = (applycoupons?.maxDiscount ?? 0).toDouble();
        log("api chl gyi yeh $totalAmount");

        if (totalAmount < minPurchase) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 1), // Snackbar duration

              content: Text(
                  'Coupon Not Applicable Minimum purchase required is $minPurchase'),
            ),
          );
          // Get.snackbar("Coupon Not Applicable",
          //     "Minimum purchase required is $minPurchase",
          //     snackPosition: SnackPosition.BOTTOM);
          return;
        }

        double finalDiscount = 0;

        if (discountType == 'percent') {
          finalDiscount = (totalAmount * discountPercent) / 100;
          if (finalDiscount > maxDiscount) {
            finalDiscount = maxDiscount;
          }
        } else if (discountType == 'Amount') {
          finalDiscount =
              (discountAmount > maxDiscount) ? maxDiscount : discountAmount;
        }

        totalAmount -= finalDiscount;

        log("Final Amount after applying coupon: $totalAmount");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 1), // Snackbar duration

            content:
                Text('Coupon Applied, Discount of $finalDiscount applied!'),
          ),
        );
        // Get.snackbar("Coupon Applied", "Discount of $finalDiscount applied!",
        //     snackPosition: SnackPosition.BOTTOM);
      } else {
        log("Error: ${response.statusCode}, Response: ${response.body}");
      }
    } catch (e) {
      log("Exception occurred: $e");
    }
  }

  List<dynamic> addresses = []; // 🔹 Store fetched addresses
  int? selectedAddressId; // 🔹 Selected address ID
  String extractPincode(String address) {
    RegExp regex = RegExp(r'\d{6}'); // ✅ Find all 6-digit numbers
    Iterable<Match> matches = regex.allMatches(address);

    if (matches.isNotEmpty) {
      return matches.last.group(0)!; // ✅ Last 6-digit number return karo
    }
    return "N/A"; // ✅ Agar na mile toh "N/A"
  }

  Future<void> fetchAddressList() async {
    SharedPreferences sharedPreferences = Get.find<SharedPreferences>();

    var tokenss = sharedPreferences.getString(AppConstants.token);
    final String url = '${AppConstants.baseUrl}/api/v1/customer/address/list';
    final Map<String, String> headers = {
      'Accept': 'application/json',
      'latitude': '28.4455414',
      'longitude': '77.0430913',
      'zoneId': '[1]',
      'X-localization': 'en',
      'moduleId': '1',
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $tokenss'
    };

    try {
      final response = await http.get(Uri.parse(url), headers: headers);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          addresses = data["addresses"];
          isLoading = false; // ✅ Hide loader after response
          // ✅ Store addresses in state
        });
        log("Response is the: ${response.statusCode}, ${response.body}");
      } else {
        print("Error: ${response.statusCode}, ${response.body}");
        setState(() {
          isLoading = false; // ✅ Hide loader even if API fails
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print("Exception: $e");
    }
  }

  bool isLoading = true; // ✅ Initial state
  int? selectedSlotId;
  List<Map<String, dynamic>> timeSlots = [];
  String formatTime(String time) {
    return time
        .replaceAllMapped(
          RegExp(r"(\d+)(AM|PM)"),
          (m) => "${m[1]} ${m[2]}",
        )
        .replaceAll("-", " - ");
  }

  // ✅ Fetch slots from API

  Future<void> fetchTimeSlots() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppConstants.token);

      final uri = Uri.parse(
          'https://demo.aidigitalmart.com/grocery/api/v1/customer/subscriptions-slots?store_id=${widget.storeid}');

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'latitude': '28.4455414',
          'longitude': '77.0430913',
          'zoneId': '[1]',
          'X-localization': 'en',
          'moduleId': '1',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token', // ✅ Add token here
        },
      );

      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('BODY  : ${response.body}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        final List<dynamic> rawList = decoded is List
            ? decoded
            : (decoded['data'] ?? decoded['slots'] ?? []);

        setState(() {
          timeSlots = rawList
              .map<Map<String, dynamic>>((e) => {
                    'id': e['id'],
                    'time_duration': formatTime(e['time_duration']),
                  })
              .toList();
        });
      } else {
        debugPrint('❌ Failed: status ${response.statusCode}');
      }
    } catch (e, s) {
      debugPrint('❌ Exception: $e\n$s');
    }
  }

  var selectedTimeSlotId;
  String? selectedTimeSlotText;
  @override
  void initState() {
    super.initState();

    // Run after the first frame is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      fetchAddressList();
      fetchTimeSlots();
    });

    fetchLatLng();
    fetchLonglat();
  }

  @override
  Widget build(BuildContext context) {
    log(
      "rao----- ${widget.price}--${widget.quantity}-------${(double.tryParse(widget.price ?? "0") ?? 0) / (double.tryParse(widget.quantity.toString()) ?? 1)}",
    );
    return Scaffold(
        appBar: ResponsiveHelper.isDesktop(context)
            ? WebMenuBar(
                lang: longitude,
                num: "1",
                token: '${prefs?.getString(AppConstants.token)}',
                zones: zoness,
                lat: latitude,
                address: prefs?.getString('name') ?? '',
              )
            : AppBar(
                automaticallyImplyLeading: true,
                centerTitle: true,
                title: const Text(
                  "Daily",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ),
        body: ResponsiveHelper.isDesktop(context)
            ? SingleChildScrollView(
                child: FooterView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                        minHeight: MediaQuery.of(context).size.height - 560),
                    child: SizedBox(
                      width: Dimensions.webMaxWidth,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Left side - Image
                          Expanded(
                            flex: 1,
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: CustomImage(
                                image: '${widget.image}',
                                height: ResponsiveHelper.isDesktop(context)
                                    ? 500
                                    : 200,
                                width: MediaQuery.of(context).size.width /
                                    2, // Adjust width if needed
                              ),
                            ),
                          ),
                          // Right side - Other content
                          Expanded(
                            flex: 2,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(
                                    "${widget.name}",
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 18),
                                  ),
                                ),
                                Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(8, 0, 8, 0),
                                  child: Align(
                                    alignment: Alignment.topLeft,
                                    child: Text(
                                      "Amount : ${widget.price}",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                                const Padding(
                                  padding: EdgeInsets.fromLTRB(8, 0, 8, 0),
                                  child: Text(
                                    "*Price of products on subscription may change as per market changes",
                                    style: TextStyle(
                                        fontWeight: FontWeight.normal,
                                        color: Colors.orange,
                                        fontSize: 16),
                                  ),
                                ),
                                Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(8, 0, 8, 8),
                                  child: Container(
                                    padding:
                                        const EdgeInsets.fromLTRB(5, 3, 5, 5),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                          color: Colors.grey, width: 0.5),
                                      borderRadius: BorderRadius.circular(8),
                                      color: Colors.white,
                                    ),
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton2<int>(
                                        isExpanded: true,
                                        // 🔽 Popup ki styling
                                        dropdownStyleData: DropdownStyleData(
                                          maxHeight: 250,
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            border: Border.all(
                                                color: Colors.black,
                                                width: 0.5),
                                          ),
                                        ),
                                        style: const TextStyle(
                                            color: Colors.black, fontSize: 14),
                                        value: selectedTimeSlotId,
                                        hint: const Text(
                                          "Choose Time Slot",
                                          style: TextStyle(
                                              fontWeight: FontWeight.normal,
                                              color: Colors.black),
                                        ),
                                        onChanged: (int? newValue) {
                                          if (newValue != null) {
                                            setState(() {
                                              selectedTimeSlotId = newValue;

                                              // Get the selected slot text from the list using ID
                                              final selectedSlot =
                                                  timeSlots.firstWhere(
                                                (slot) =>
                                                    slot['id'] == newValue,
                                                orElse: () => {},
                                              );

                                              selectedTimeSlotText =
                                                  selectedSlot[
                                                          'time_duration'] ??
                                                      '';

                                              print(
                                                  'Selected ID: $selectedTimeSlotId');
                                              print(
                                                  'Selected Time: $selectedTimeSlotText');
                                            });
                                          }
                                        },
                                        items: timeSlots.isEmpty
                                            ? [
                                                const DropdownMenuItem<int>(
                                                  value: null,
                                                  child: Text(
                                                    "Loading...",
                                                    style:
                                                        TextStyle(fontSize: 13),
                                                  ),
                                                )
                                              ]
                                            : timeSlots
                                                .map<DropdownMenuItem<int>>(
                                                    (slot) {
                                                return DropdownMenuItem<int>(
                                                  value: slot["id"],
                                                  child: Text(
                                                    slot["time_duration"],
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                );
                                              }).toList(),
                                      ),
                                    ),
                                  ),
                                ),
                                const Align(
                                  alignment: Alignment.topLeft,
                                  child: Padding(
                                    padding: EdgeInsets.fromLTRB(8, 0, 8, 0),
                                    child: Text(
                                      "Select Address",
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                          fontSize: 16),
                                    ),
                                  ),
                                ),
                                isLoading
                                    ? const Center(
                                        child: CircularProgressIndicator(
                                          color: Colors.blue,
                                        ), // ✅ Show loader
                                      )
                                    : Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                            8, 0, 8, 8),
                                        child: Container(
                                          padding: const EdgeInsets.fromLTRB(
                                              5, 3, 5, 5),
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                                color: Colors.grey, width: 0.5),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            color: Colors.white,
                                          ),
                                          child: DropdownButtonHideUnderline(
                                            child: DropdownButton2<int>(
                                              isExpanded: true,
                                              dropdownStyleData:
                                                  DropdownStyleData(
                                                maxHeight:
                                                    250, // Dropdown ki max height
                                                decoration: BoxDecoration(
                                                  color: Colors
                                                      .white, // Background color of dropdown
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          12), // Rounded corners
                                                  border: Border.all(
                                                      color: Colors.black,
                                                      width: 0.5),
                                                ),
                                              ),
                                              style: const TextStyle(
                                                  decoration: TextDecoration
                                                      .none, // Removes underline

                                                  color: Colors.black),
                                              value: selectedAddressId,
                                              hint: const Text(
                                                "Choose Address",
                                                style: TextStyle(
                                                    fontWeight:
                                                        FontWeight.normal,
                                                    color: Colors.black),
                                              ),
                                              onChanged: (int? newValue) {
                                                if (newValue != null) {
                                                  setState(() {
                                                    selectedAddressId =
                                                        newValue;

                                                    var selectedAddress =
                                                        addresses.firstWhere(
                                                      (address) =>
                                                          address["id"] ==
                                                          newValue,
                                                      orElse: () => null,
                                                    );

                                                    if (selectedAddress !=
                                                        null) {
                                                      // ✅ Controllers में वैल्यू सेट करें
                                                      var selectedAddress =
                                                          addresses.firstWhere(
                                                        (address) =>
                                                            address["id"] ==
                                                            newValue,
                                                        orElse: () => null,
                                                      );
                                                      addressid =
                                                          selectedAddress?[
                                                                  'id'] ??
                                                              '';
                                                      String addressString =
                                                          selectedAddress[
                                                                  'address'] ??
                                                              "";

                                                      pincodecontroller.text =
                                                          extractPincode(
                                                              addressString);
                                                      log("hihihi ${extractPincode(addressString)}");

                                                      _floorController.text =
                                                          selectedAddress[
                                                                  "floor"] ??
                                                              "";
                                                      _houseController.text =
                                                          selectedAddress[
                                                                  "house"] ??
                                                              "";
                                                      ctcontroller.text =
                                                          selectedAddress?[
                                                                  'address'] ??
                                                              '';
                                                      _streetNumberController
                                                              .text =
                                                          selectedAddress?[
                                                              'house'];
                                                    }
                                                  });
                                                }
                                              },
                                              items: addresses.isEmpty
                                                  ? [
                                                      const DropdownMenuItem<
                                                          int>(
                                                        value: null,
                                                        child: Text(
                                                          "Please add your address",
                                                          style: TextStyle(
                                                              fontSize: 13,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .normal),
                                                        ),
                                                      )
                                                    ]
                                                  : addresses
                                                      .asMap()
                                                      .entries
                                                      .map<
                                                          DropdownMenuItem<
                                                              int>>((entry) {
                                                      int index = entry.key;
                                                      var address = entry.value;
                                                      return DropdownMenuItem<
                                                          int>(
                                                        value: address["id"],
                                                        child: Text(
                                                          "house no-${address["house"]}, street-${address["road"]}, "
                                                          "${address["floor"] != null ? "Floor-${address["floor"]}, " : ""}"
                                                          "${address["address"]}",
                                                          maxLines: 3,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style: const TextStyle(
                                                              fontSize: 14,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .normal),
                                                        ),
                                                      );
                                                    }).toList(),

                                              // ✅ Remove default underline under selected item
                                              // underline: SizedBox.shrink(),
                                            ),
                                          ),
                                        ),
                                      ),
                                Row(
                                  children: [
                                    Expanded(
                                      child: InkWell(
                                        onTap: () {
                                          apifunction();
                                        },
                                        child: Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Container(
                                            decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                border: Border.all(
                                                    color: Colors.grey,
                                                    width: 0.5)),
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.fromLTRB(
                                                      8.0, 12, 8, 12),
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text(
                                                    couponcode,
                                                    style: const TextStyle(),
                                                  ),
                                                  InkWell(
                                                    onTap: () {
                                                      couponcode =
                                                          ' Add Voucher';
                                                      setState(() {});
                                                    },
                                                    child: couponcode !=
                                                            ' Add Voucher'
                                                        ? const Icon(
                                                            Icons.close,
                                                            color: Colors.red,
                                                          )
                                                        : const SizedBox(),
                                                  )
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: InkWell(
                                        onTap: () {
                                          if (couponcode != ' Add Voucher') {
                                            checkcoupon(
                                                storeid: widget.storeid,
                                                code: couponcode);
                                          } else {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  "Please select a coupon",
                                                  style: TextStyle(
                                                      color: Colors.white),
                                                ),
                                                backgroundColor: Colors.red,
                                                duration: Duration(seconds: 2),
                                              ),
                                            );
                                          }
                                        },
                                        child: Container(
                                          decoration: BoxDecoration(
                                              color: Colors.green,
                                              borderRadius:
                                                  BorderRadius.circular(10)),
                                          child: const Padding(
                                            padding: EdgeInsets.fromLTRB(
                                                8.0, 12, 8, 12),
                                            child: Text(
                                              "Apply",
                                              style: TextStyle(
                                                  fontSize: 15,
                                                  color: Colors.white),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Center(
                                  child: TableCalendar(
                                    firstDay: DateTime.utc(2020, 1, 1),
                                    lastDay: DateTime.now()
                                        .add(const Duration(days: 365)),
                                    focusedDay: _focusedDay,
                                    selectedDayPredicate: (day) {
                                      return isSameDay(_selectedDay, day);
                                    },
                                    onDaySelected: (selectedDay, focusedDay) {
                                      setState(() {
                                        _selectedDay = selectedDay;
                                        _focusedDay = focusedDay;
                                      });
                                    },
                                    onPageChanged: (focusedDay) {
                                      _focusedDay = focusedDay;
                                    },
                                    calendarBuilders: CalendarBuilders(
                                      disabledBuilder: (context, date, _) {
                                        return Text(
                                          '${date.day}',
                                          style: const TextStyle(
                                            color: Colors.grey,
                                          ),
                                        );
                                      },
                                      selectedBuilder: (context, date, _) {
                                        return Padding(
                                          padding: const EdgeInsets.all(5.0),
                                          child: Container(
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              color: Colors.blue.shade100,
                                              borderRadius:
                                                  BorderRadius.circular(100),
                                            ),
                                            child: Text(
                                              '${date.day}',
                                              style: const TextStyle(
                                                  color: Colors.white),
                                            ),
                                          ),
                                        );
                                      },
                                      defaultBuilder: (context, date, _) {
                                        if (date.isAfter(_selectedDay)) {
                                          return Padding(
                                            padding: const EdgeInsets.all(5.0),
                                            child: Container(
                                              alignment: Alignment.center,
                                              decoration: BoxDecoration(
                                                color: const Color.fromARGB(
                                                    255, 205, 176, 225),
                                                borderRadius:
                                                    BorderRadius.circular(100),
                                              ),
                                              child: Text(
                                                '${date.day}',
                                                style: const TextStyle(
                                                    color: Colors.black),
                                              ),
                                            ),
                                          );
                                        }
                                        return null;
                                      },
                                    ),
                                    enabledDayPredicate: (day) {
                                      return day.isAfter(_today) ||
                                          isSameDay(day, _today);
                                    },
                                  ),
                                ),
                                Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: InkWell(
                                      onTap: () {
                                        if (ctcontroller.text
                                            .toString()
                                            .isEmpty) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              duration: Duration(
                                                  seconds:
                                                      1), // Snackbar duration

                                              content:
                                                  Text('Choose address please'),
                                            ),
                                          );
                                        } else if (pincodecontroller.text
                                            .toString()
                                            .isEmpty) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              duration: Duration(
                                                  seconds:
                                                      1), // Snackbar duration

                                              content:
                                                  Text('Please fill pincode'),
                                            ),
                                          );
                                        } else if (_houseController.text
                                            .toString()
                                            .isEmpty) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              duration: Duration(
                                                  seconds:
                                                      1), // Snackbar duration

                                              content: Text(
                                                  'Please fill the house number'),
                                            ),
                                          );
                                        } else if (_streetNumberController.text
                                            .toString()
                                            .isEmpty) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              duration: Duration(
                                                  seconds:
                                                      1), // Snackbar duration

                                              content: Text(
                                                  'Please fill the street number'),
                                            ),
                                          );
                                        } else if (selectedTimeSlotText ==
                                            null) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              backgroundColor: Colors.red,
                                              duration: Duration(
                                                  seconds:
                                                      1), // Snackbar duration

                                              content: Text(
                                                  'Please Choose Delivery time slot'),
                                            ),
                                          );
                                        } else {
                                          var dates = _formatDate(_selectedDay);
                                          dailysubscription(
                                              itemid: widget.itemid,
                                              quantity: widget.quantity,
                                              storeid: widget.storeid,
                                              couponid: couponidss,
                                              timeduration: selectedTimeSlotText
                                                  .toString(),
                                              pincode: pincodecontroller.text
                                                  .toString(),
                                              address:
                                                  "flat/house number ${_houseController.text.toString()} Floor number ${_floorController.text.toString()} street number ${_streetNumberController.text.toString()} ${ctcontroller.text.toString()}",
                                              startdate: dates);
                                        }
                                      },
                                      child: Container(
                                        width: 200, // Full width of the device
                                        height: 50, // Height of the button
                                        child: Container(
                                          color: Colors.green,
                                          child: Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Center(
                                              child: loading
                                                  ? const Center(
                                                      child:
                                                          CircularProgressIndicator(
                                                        color: Colors.white,
                                                      ),
                                                    )
                                                  : const Text(
                                                      'Subscribe Now',
                                                      style: TextStyle(
                                                          fontSize: 14,
                                                          color: Colors.white),
                                                    ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
            : SingleChildScrollView(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(0.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
                            child: CustomImage(
                              image: '${widget.image}',
                              height: 200,
                              width: 315,
                            ),
                          ),
                          const SizedBox(
                            height: 30,
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              "${widget.name}",
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600, fontSize: 18),
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Align(
                                      alignment: Alignment.topLeft,
                                      child: Text(
                                        "Amount : ${widget.price}",
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Text(
                                      "Selected Date: ${_formatDate(_selectedDay)}", // Display the selected date
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 16,
                                          color: Colors.black),
                                    ),
                                  ),
                                ],
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  "Quantity : ${widget.quantity}",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text(
                        "*Price of products on subscription may change as per market changes",
                        style: TextStyle(
                            fontWeight: FontWeight.normal,
                            color: Colors.orange,
                            fontSize: 16),
                      ),
                    ),
                    // const SizedBox(height: Dimensions.paddingSizeExtremeLarge),
                    /// 🟢 VARIABLES (State ke andar declare karein)

                    /// 🟢 WIDGET (jahan aap dropdown dikhाना chahte hain)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(5, 3, 5, 5),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey, width: 0.5),
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.white,
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton2<int>(
                            isExpanded: true,
                            // 🔽 Popup ki styling
                            dropdownStyleData: DropdownStyleData(
                              maxHeight: 250,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border:
                                    Border.all(color: Colors.black, width: 0.5),
                              ),
                            ),
                            style: const TextStyle(
                                color: Colors.black, fontSize: 14),
                            value: selectedTimeSlotId,
                            hint: const Text(
                              "Choose Time Slot",
                              style: TextStyle(
                                  fontWeight: FontWeight.normal,
                                  color: Colors.black),
                            ),
                            onChanged: (int? newValue) {
                              if (newValue != null) {
                                setState(() {
                                  selectedTimeSlotId = newValue;

                                  // Get the selected slot text from the list using ID
                                  final selectedSlot = timeSlots.firstWhere(
                                    (slot) => slot['id'] == newValue,
                                    orElse: () => {},
                                  );

                                  selectedTimeSlotText =
                                      selectedSlot['time_duration'] ?? '';

                                  print('Selected ID: $selectedTimeSlotId');
                                  print('Selected Time: $selectedTimeSlotText');
                                });
                              }
                            },
                            items: timeSlots.isEmpty
                                ? [
                                    const DropdownMenuItem<int>(
                                      value: null,
                                      child: Text(
                                        "Loading...",
                                        style: TextStyle(fontSize: 13),
                                      ),
                                    )
                                  ]
                                : timeSlots.map<DropdownMenuItem<int>>((slot) {
                                    return DropdownMenuItem<int>(
                                      value: slot["id"],
                                      child: Text(
                                        slot["time_duration"],
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    );
                                  }).toList(),
                          ),
                        ),
                      ),
                    ),

                    const Align(
                      alignment: Alignment.topLeft,
                      child: Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text(
                          "Select Address",
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                              fontSize: 16),
                        ),
                      ),
                    ),
                    isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: Colors.blue,
                            ), // ✅ Show loader
                          )
                        : Padding(
                            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                            child: Container(
                              padding: const EdgeInsets.fromLTRB(5, 3, 5, 5),
                              decoration: BoxDecoration(
                                border:
                                    Border.all(color: Colors.grey, width: 0.5),
                                borderRadius: BorderRadius.circular(8),
                                color: Colors.white,
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton2<int>(
                                  isExpanded: true,
                                  dropdownStyleData: DropdownStyleData(
                                    maxHeight: 250, // Dropdown ki max height
                                    decoration: BoxDecoration(
                                      color: Colors
                                          .white, // Background color of dropdown
                                      borderRadius: BorderRadius.circular(
                                          12), // Rounded corners
                                      border: Border.all(
                                          color: Colors.black, width: 0.5),
                                    ),
                                  ),
                                  style: const TextStyle(
                                      decoration: TextDecoration
                                          .none, // Removes underline

                                      color: Colors.black),
                                  value: selectedAddressId,
                                  hint: const Text(
                                    "Choose Address",
                                    style: TextStyle(
                                        fontWeight: FontWeight.normal,
                                        color: Colors.black),
                                  ),
                                  onChanged: (int? newValue) {
                                    if (newValue != null) {
                                      setState(() {
                                        selectedAddressId = newValue;

                                        var selectedAddress =
                                            addresses.firstWhere(
                                          (address) =>
                                              address["id"] == newValue,
                                          orElse: () => null,
                                        );

                                        if (selectedAddress != null) {
                                          // ✅ Controllers में वैल्यू सेट करें
                                          var selectedAddress =
                                              addresses.firstWhere(
                                            (address) =>
                                                address["id"] == newValue,
                                            orElse: () => null,
                                          );
                                          addressid =
                                              selectedAddress?['id'] ?? '';
                                          String addressString =
                                              selectedAddress['address'] ?? "";

                                          pincodecontroller.text =
                                              extractPincode(addressString);
                                          log("hihihi ${extractPincode(addressString)}");

                                          _floorController.text =
                                              selectedAddress["floor"] ?? "";
                                          _houseController.text =
                                              selectedAddress["house"] ?? "";
                                          ctcontroller.text =
                                              selectedAddress?['address'] ?? '';
                                          _streetNumberController.text =
                                              selectedAddress?['house'];
                                        }
                                      });
                                    }
                                  },
                                  items: addresses.isEmpty
                                      ? [
                                          const DropdownMenuItem<int>(
                                            value: null,
                                            child: Text(
                                              "Please add your address",
                                              style: TextStyle(
                                                  fontSize: 13,
                                                  fontWeight:
                                                      FontWeight.normal),
                                            ),
                                          )
                                        ]
                                      : addresses
                                          .asMap()
                                          .entries
                                          .map<DropdownMenuItem<int>>((entry) {
                                          int index = entry.key;
                                          var address = entry.value;
                                          return DropdownMenuItem<int>(
                                            value: address["id"],
                                            child: Text(
                                              "house no-${address["house"]}, street-${address["road"]}, "
                                              "${address["floor"] != null ? "Floor-${address["floor"]}, " : ""}"
                                              "${address["address"]}",
                                              maxLines: 3,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight:
                                                      FontWeight.normal),
                                            ),
                                          );
                                        }).toList(),

                                  // ✅ Remove default underline under selected item
                                  // underline: SizedBox.shrink(),
                                ),
                              ),
                            ),
                          ),

                    // Padding(
                    //   padding: const EdgeInsets.all(8.0),
                    //   child: CustomTextField(
                    //     labelText: 'Pincode',
                    //     titleText: 'Pincode',
                    //     controller: pincodecontroller,
                    //     isEnabled: false,
                    //   ),
                    // ),

                    // Padding(
                    //   padding: const EdgeInsets.all(8.0),
                    //   child: CustomTextField(
                    //     labelText: '${'house/Flat'}',
                    //     titleText: 'write_house_number'.tr,
                    //     inputType: TextInputType.text,
                    //     controller: _houseController,
                    //   ),
                    // ),

                    // Row(children: [
                    //   Expanded(
                    //       child: Padding(
                    //     padding: const EdgeInsets.all(8.0),
                    //     child: CustomTextField(
                    //       labelText: '${'street_number'.tr}',
                    //       titleText: 'write_street_number'.tr,
                    //       inputType: TextInputType.streetAddress,
                    //       controller: _streetNumberController,
                    //     ),
                    //   )),
                    //   const SizedBox(width: Dimensions.paddingSizeLarge),
                    //   Expanded(
                    //     child: Padding(
                    //       padding: const EdgeInsets.all(8.0),
                    //       child: CustomTextField(
                    //         labelText: "${'floor'.tr}",
                    //         titleText: 'write_floor_number'.tr,
                    //         inputType: TextInputType.text,
                    //         // focusNode: _floorNode,
                    //         inputAction: TextInputAction.done,
                    //         controller: _floorController,
                    //       ),
                    //     ),
                    //   ),
                    // ]),
                    // Row(
                    //   children: [
                    //     Expanded(
                    //       child: InkWell(
                    //         onTap: () {
                    //           apifunction();
                    //         },
                    //         child: Padding(
                    //           padding: const EdgeInsets.all(8.0),
                    //           child: Container(
                    //             decoration: BoxDecoration(
                    //                 borderRadius: BorderRadius.circular(10),
                    //                 border: Border.all(
                    //                     color: Colors.grey, width: 0.5)),
                    //             child: Padding(
                    //               padding:
                    //                   const EdgeInsets.fromLTRB(8.0, 12, 8, 12),
                    //               child: Row(
                    //                 mainAxisAlignment:
                    //                     MainAxisAlignment.spaceBetween,
                    //                 children: [
                    //                   Text(
                    //                     couponcode,
                    //                     style: const TextStyle(),
                    //                   ),
                    //                   InkWell(
                    //                     onTap: () {
                    //                       couponcode = ' Add Voucher';
                    //                       setState(() {});
                    //                     },
                    //                     child: couponcode != ' Add Voucher'
                    //                         ? const Icon(
                    //                             Icons.close,
                    //                             color: Colors.red,
                    //                           )
                    //                         : const SizedBox(),
                    //                   )
                    //                 ],
                    //               ),
                    //             ),
                    //           ),
                    //         ),
                    //       ),
                    //     ),
                    //     Padding(
                    //       padding: const EdgeInsets.all(8.0),
                    //       child: InkWell(
                    //         onTap: () {
                    //           if (couponcode != ' Add Voucher') {
                    //             checkcoupon(
                    //                 storeid: widget.storeid, code: couponcode);
                    //           } else {
                    //             ScaffoldMessenger.of(context).showSnackBar(
                    //               const SnackBar(
                    //                 content: Text(
                    //                   "Please select a coupon",
                    //                   style: TextStyle(color: Colors.white),
                    //                 ),
                    //                 backgroundColor: Colors.red,
                    //                 duration: Duration(seconds: 2),
                    //               ),
                    //             );
                    //           }
                    //         },
                    //         child: Container(
                    //           decoration: BoxDecoration(
                    //               color: Colors.green,
                    //               borderRadius: BorderRadius.circular(10)),
                    //           child: const Padding(
                    //             padding: EdgeInsets.fromLTRB(8.0, 12, 8, 12),
                    //             child: Text(
                    //               "Apply",
                    //               style: TextStyle(
                    //                   fontSize: 15, color: Colors.white),
                    //             ),
                    //           ),
                    //         ),
                    //       ),
                    //     ),
                    //   ],
                    // ),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(8.0, 0, 8, 0),
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Text(
                          "Select Coupon",
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold, // Bold text
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              apifunction();
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Container(
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                        color: Colors.grey, width: 0.5)),
                                child: Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(8.0, 12, 8, 12),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        couponcode,
                                        style: const TextStyle(),
                                      ),
                                      InkWell(
                                        onTap: () {
                                          couponcode = ' Add Voucher';
                                          setState(() {});
                                        },
                                        child: couponcode != ' Add Voucher'
                                            ? const Icon(
                                                Icons.close,
                                                color: Colors.red,
                                              )
                                            : const SizedBox(),
                                      )
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: InkWell(
                            onTap: () {
                              if (couponcode != ' Add Voucher') {
                                checkcoupon(
                                    storeid: widget.storeid, code: couponcode);
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Please select a coupon",
                                      style: TextStyle(color: Colors.white),
                                    ),
                                    backgroundColor: Colors.red,
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                              }
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                  color: Colors.green,
                                  borderRadius: BorderRadius.circular(10)),
                              child: const Padding(
                                padding: EdgeInsets.fromLTRB(8.0, 12, 8, 12),
                                child: Text(
                                  "Apply",
                                  style: TextStyle(
                                      fontSize: 15, color: Colors.white),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    Align(
                      alignment: Alignment.topLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 8.0),
                        child: Row(
                          children: [
                            const Text(
                              "Choose Start Date for Subscription",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                  fontSize: 16),
                            ),
                            const SizedBox(
                              width: 10,
                            ),
                            Container(
                              height: 22,
                              width: 22,
                              decoration: BoxDecoration(
                                  color:
                                      const Color.fromARGB(255, 205, 176, 225),
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                          ],
                        ),
                      ),
                    ),

                    TableCalendar(
                        pageAnimationEnabled: true,
                        firstDay: DateTime.utc(
                            2020, 1, 1), // First day of the calendar range
                        lastDay: DateTime.now().add(const Duration(
                            days: 365)), // Future dates till 1 year
                        focusedDay:
                            _focusedDay, // The day to focus on when the calendar first opens
                        selectedDayPredicate: (day) {
                          return isSameDay(_selectedDay,
                              day); // Predicate to check the selected day
                        },
                        onDaySelected: (selectedDay, focusedDay) {
                          setState(() {
                            _selectedDay = selectedDay;
                            _focusedDay = focusedDay;
                          });
                        },
                        onPageChanged: (focusedDay) {
                          _focusedDay = focusedDay;
                        },
                        headerStyle: const HeaderStyle(
                          formatButtonVisible: false, // Hide format button
                          // Background transparent
                        ),
                        calendarBuilders: CalendarBuilders(
                          // Customizing the appearance of the day cells
                          disabledBuilder: (context, date, _) {
                            return Center(
                              child: Text(
                                '${date.day}',
                                style: const TextStyle(
                                  color: Colors
                                      .grey, // Grey color for past date text
                                ),
                              ),
                            );
                          },
                          // Customizing the selected day
                          selectedBuilder: (context, date, _) {
                            return Padding(
                              padding: const EdgeInsets.all(5.0),
                              child: Container(
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: Colors.blue
                                      .shade100, // Blue color for selected date
                                  borderRadius: BorderRadius.circular(100),
                                ),
                                child: Text(
                                  '${date.day}',
                                  style: const TextStyle(
                                      color: Colors
                                          .white), // White text color for selected date
                                ),
                              ),
                            );
                          },
                          // Customizing future dates after selected date
                          defaultBuilder: (context, date, _) {
                            if (date.isAfter(_selectedDay)) {
                              // Highlight future dates after the selected day in red
                              return Padding(
                                padding: const EdgeInsets.all(5.0),
                                child: Container(
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: const Color.fromARGB(255, 205, 176,
                                        225), // Red color for future dates
                                    borderRadius: BorderRadius.circular(100),
                                  ),
                                  child: Text(
                                    '${date.day}',
                                    style: const TextStyle(
                                        color:
                                            Colors.black), // Black text color
                                  ),
                                ),
                              );
                            }
                            return null; // Default behavior for other dates
                          },
                        ),
                        // Disable all the past dates (so they cannot be selected)
                        enabledDayPredicate: (day) {
                          return day
                              .isAfter(DateTime.now()); // Only future dates
                        }),
                  ],
                ),
              ),
        bottomNavigationBar: ResponsiveHelper.isDesktop(context)
            ? const SizedBox()
            : Padding(
                padding: const EdgeInsets.all(8.0),
                child: InkWell(
                  onTap: () {
                    if (ctcontroller.text.toString().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          backgroundColor: Colors.red,
                          duration: Duration(seconds: 1), // Snackbar duration

                          content: Text('Choose address please'),
                        ),
                      );
                    } else if (pincodecontroller.text.toString().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          duration: Duration(seconds: 1), // Snackbar duration

                          content: Text('Please fill pincode'),
                        ),
                      );
                    } else if (_houseController.text.toString().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          duration: Duration(seconds: 1), // Snackbar duration

                          content: Text('Please fill the house number'),
                        ),
                      );
                    } else if (_streetNumberController.text
                        .toString()
                        .isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          duration: Duration(seconds: 1), // Snackbar duration

                          content: Text('Please fill the street number'),
                        ),
                      );
                    } else if (selectedTimeSlotText == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          backgroundColor: Colors.red,
                          duration: Duration(seconds: 1), // Snackbar duration

                          content: Text('Please Choose Delivery time slot'),
                        ),
                      );
                    } else {
                      log("rrrrrrrrrrrr$selectedTimeSlotText");
                      var dates = _formatDate(_selectedDay);
                      dailysubscription(
                          itemid: widget.itemid,
                          quantity: widget.quantity,
                          couponid: couponidss,
                          timeduration: selectedTimeSlotText.toString(),
                          storeid: widget.storeid,
                          pincode: pincodecontroller.text.toString(),
                          address:
                              "flat/house number ${_houseController.text.toString()} Floor number ${_floorController.text.toString()} street number ${_streetNumberController.text.toString()} ${ctcontroller.text.toString()}",
                          startdate: dates);
                    }
                  },
                  child: Container(
                    width: double.infinity, // Full width of the device
                    height: 50, // Height of the button
                    child: Container(
                      color: Colors.green,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Center(
                          child: loading
                              ? const Center(
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Subscribe Now',
                                  style: TextStyle(
                                      fontSize: 16, color: Colors.white),
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              ));
  }
}
