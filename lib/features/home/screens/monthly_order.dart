import 'dart:convert';
import 'dart:developer';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:zapitly_store_at_door/common/controllers/theme_controller.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_image.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_text_field.dart';
import 'package:zapitly_store_at_door/common/widgets/footer_view.dart';
import 'package:zapitly_store_at_door/common/widgets/web_menu_bar.dart';
import 'package:zapitly_store_at_door/features/address/controllers/address_controller.dart';
import 'package:zapitly_store_at_door/features/address/domain/models/address_model.dart';
import 'package:zapitly_store_at_door/features/home/screens/apply_susb_coupon_model.dart';
import 'package:zapitly_store_at_door/features/home/screens/subscoupon_model.dart';
import 'package:zapitly_store_at_door/features/profile/controllers/profile_controller.dart';
import 'package:zapitly_store_at_door/helper/module_helper.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:http/http.dart' as http;
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/util/styles.dart';

class Monthlyui extends StatefulWidget {
  final String? name;
  final String? image;
  final String? price;

  final String? categoryid;
  final String? moduleid;

  final String? quantity;
  final String? itemid;
  final String? storeid;
  const Monthlyui(
      {super.key,
      this.name,
      this.image,
      this.price,
      this.quantity,
      this.itemid,
      this.moduleid,
      this.categoryid,
      this.storeid});

  @override
  State<Monthlyui> createState() => _MonthlyuiState();
}

class _MonthlyuiState extends State<Monthlyui> {
  Set<int> selectedNumbers = Set<int>();
  SharedPreferences? prefs;
  String? idz, namez, latitude, longitude;
  var loading = false;
  String _formatDate(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  var c = 0;

  var notres = false;
  var store;
  List<Map<String, String>> addressesWithId =
      []; // List to store the addresses and ids
  Map<String, String>? selectedAddressWithId;
  var ctcontroller = TextEditingController();
  var pincodecontroller = TextEditingController();
  var _houseController = TextEditingController();

  var _streetNumberController = TextEditingController();
  var _floorController = TextEditingController();

  var addressid;
  late DateTime _selectedDay;
  late DateTime _focusedDay;
  final List<DateTime> _selectedDates = []; // List to hold selected dates
  final DateTime _today =
      DateTime.now().add(const Duration(days: 1)); // Initially set to today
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

  var couponcode = " Add Voucher";
  Applysubscritpioncoupon? applycoupons;

  Future<void> apifunction(var totalprice, var totalquanity) async {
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

    Map<String, dynamic> body = {
      "user_id": "${Get.find<ProfileController>().userInfoModel?.id}",
      "module_id": "${widget.moduleid}",
      "store_id": "${widget.storeid}",
      "details": [
        {
          "item_name": "${widget.name}",
          "item_id": "${widget.itemid}",
          "category_id": "${widget.categoryid}",
          "quantity": "${totalquanity}",
          "price": "${widget.price}",
          "total_price": "${totalprice}",
          "subscription": "Monthly"
        }
      ]
    };
    log("the body of this is the ${body}");
    try {
      var response = await http.post(
        Uri.parse(apiUrl),
        headers: headers,
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        log("the body of this is the qqqqqqqqq ${response.body}");
        allcouponlist =
            subscouponmodelFromJson(jsonDecode(jsonEncode(response.body)));
        if (ResponsiveHelper.isDesktop(context)) {
          List<Subscouponmodel> filteredCoupons = (allcouponlist ?? [])
              .where((coupon) =>
                  coupon.cKey == "Subscription" && coupon.cValue == "Monthly")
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
                  coupon.cKey == "Subscription" && coupon.cValue == "Monthly")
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
        print("API Response: qqqqqqq ${response.body}");
      } else {
        print("Error:  qqqqqqqqq ${response.statusCode} - ${response.body}");
      }
    } catch (e) {
      print("API Error: qqqqqqqqq $e");
    }
  }

  void checkcoupon({var code, var storeid, var totatslamountss}) async {
    try {
      var url = Uri.parse(
          "${AppConstants.baseUrl}/api/v1/coupon/apply?code=${code}&store_id=${storeid}");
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
        double totalAmount = (totatslamountss is int)
            ? totatslamountss.toDouble()
            : double.tryParse(totatslamountss.toString()) ?? 0.0;
        double minPurchase = (applycoupons?.minPurchase ?? 0).toDouble();
        String discountType = applycoupons?.discountType ?? "";
        double discountPercent = (applycoupons?.discount ?? 0).toDouble();
        double discountAmount = (applycoupons?.discount ?? 0).toDouble();
        double maxDiscount = (applycoupons?.maxDiscount ?? 0).toDouble();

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
        } else if (discountType == 'amount') {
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

  Future<Map<String, String?>> fetchFullLocation() async {
    prefs = await SharedPreferences.getInstance();
    return {
      'id': prefs?.getString('id'),
      'name': prefs?.getString('name'),
      'latitude': prefs?.getString('latitude'),
      'zoneid': prefs?.getString('zoneid'),
      'country': prefs?.getString('country'),
      'state': prefs?.getString('state'),
      'city': prefs?.getString('city'),
      'pincode': prefs?.getString('pincode'),
      'address': prefs?.getString('address'),
      'createdat': prefs?.getString('createdat'),
      'updatedAt': prefs?.getString('updatedAt'),
      'distance': prefs?.getString('distance'),
    };
  }

  ScaffoldMessengerState? _scaffoldMessenger;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scaffoldMessenger = ScaffoldMessenger.of(context);
  }

  @override
  void dispose() {
    // Avoid accessing context here
    super.dispose();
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
    zoness = prefs?.getString('zoneid');

    log("tttttttttttttttttttttttttt ${latitude}");
    log("tttttttttttttttttttttttttt ${longitude}");

    if (latitude != null && longitude != null) {
      locationchecksss(latitude, longitude);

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

  // void fetchLatLng() async {
  //   Map<String, String?> locationData = await fetchFullLocation();
  //   log("IDz: ${locationData['id']}");
  //   log("Namez: ${locationData['name']}");
  //   latitude = locationData['latitude'];
  //   longitude = locationData['longitude'];
  //   idz = locationData['id'];
  //   namez = locationData['name'];
  //   if (latitude != null && longitude != null) {
  //     locationchecksss(latitude, longitude);
  //   }
  //   setState(() {});
  // }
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
  var couponidss;
  void dailysubscription(
      {var storeid,
      var itemid,
      var quantity,
      var timeduration,
      var couponid,
      var address,
      var pincode,
      List<DateTime>? selectedDates}) async {
    // Ensure that selectedDates is sorted (if necessary)
    // selectedDates?.sort((a, b) => a.compareTo(b));

    // Check if there are any selected dates
    if (selectedDates?.isEmpty ?? true) {
      _scaffoldMessenger?.showSnackBar(
        const SnackBar(
          content: Text("Please select at least one date."),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    var url = Uri.parse("${AppConstants.baseUrl}${AppConstants.subscriptions}");

    var headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer  ${prefs?.getString(AppConstants.token)}',
    };

    // Make sure to use a non-nullable value for startDate
    String startDate = selectedDates!.isNotEmpty
        ? _formatFullDate(selectedDates.first) // Safely access first element
        : ""; // Provide fallback if no date is selected (although we've already checked)

    // Include only the day (without month and year) in the details list
    List<Map<String, dynamic>> details =
        selectedDates.asMap().entries.map((entry) {
      int index = entry.key;
      DateTime date = entry.value;
      return {
        "quantity": _quantities[index],
        "date": _formatDayOnly(date),
        "day": null,
      };
    }).toList();

    var body = jsonEncode({
      "module_id": '1',
      "store_id": storeid.toString(),
      "start_date": startDate,
      'time_duration': '$timeduration',
      'coupon_id': '$couponid',
      "address": address,
      "pincode": pincode, // Full date for start_date
      "frequency": "monthly",
      "item_id": itemid.toString(),
      "details": details,
    });

    log("Request body: $body");
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        loading = true;
      });
    });

    try {
      var response = await http.post(url, headers: headers, body: body);

      if (response.statusCode == 200) {
        log('Success: ${response.body}');
        var mes = jsonDecode(response.body);
        // Get.back(); // Navigate back after success

        WidgetsBinding.instance.addPostFrameCallback((_) {
          setState(() {
            showCustomDialog(context);

            loading = false;
          });
        });

        // _scaffoldMessenger?.showSnackBar(
        //   SnackBar(
        //     content: Text("${mes['message']}"),
        //     duration: Duration(seconds: 2),
        //   ),
        // );
      } else {
        log('Failed: ${response.statusCode}, Response: ${response.body}');
        var mes = jsonDecode(response.body);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          setState(() {
            loading = false;
          });
        });

        _scaffoldMessenger?.showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text("${mes['message']}"),
            duration: const Duration(seconds: 2),
          ),
        );
        // Get.back(); // Navigate back after success
      }
    } catch (e) {
      log('Exception: $e');
      _scaffoldMessenger?.showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text("${e}"),
          duration: const Duration(seconds: 2),
        ),
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() {
          loading = false;
        });
      });
      // Get.back(); // Navigate back after success
    }
  }

// Format the date as yyyy-MM-dd (for start_date)
  String _formatFullDate(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

// Format the date as day only (for details)
  String _formatDayOnly(DateTime date) {
    return "${date.day.toString().padLeft(2, '0')}"; // Only return day in "DD" format
  }

  var quant = 1;
  void locationchecksss(var lat, var long) async {
    try {
      log("the %%%%%%% ${lat} and ${long}");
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

      log("%%%%%%% the answers ${e}");
      setState(() {});
    }
  }

  AddressModel? selectedAddressModel;
  List<AddressModel>? addressdrop;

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
          'https://qa.shigmo.com/shigmo-backend/api/v1/customer/subscriptions-slots?store_id=${widget.storeid}');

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      fetchAddressList();
      fetchTimeSlots();
    }); // Example of initializing a value or calling an API
    log("Store id: ${widget.storeid}, Item id: ${widget.itemid}, Quantity: ${widget.quantity}");

    _selectedDay = _today;
    _focusedDay = _today;
    fetchLatLng();
  }

  @override
  Widget build(BuildContext context) {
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
                  "Monthly",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                ),
              ),
        body: ResponsiveHelper.isDesktop(context)
            ? SingleChildScrollView(
                child: FooterView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: MediaQuery.of(context).size.height - 560,
                    ),
                    child: SizedBox(
                      width: Dimensions.webMaxWidth,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          // Left side - Image
                          Expanded(
                            flex: 1,
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: CustomImage(
                                image: widget.image ?? '',
                                height: ResponsiveHelper.isDesktop(context)
                                    ? 500
                                    : 200,
                                width: MediaQuery.of(context).size.width / 2,
                              ),
                            ),
                          ),
                          // Right side - Content
                          Expanded(
                            flex: 2,
                            child: Padding(
                              padding: const EdgeInsets.all(5.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.name ?? '',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 18,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 8.0),
                                    child: Text(
                                      "Amount: ${widget.price ?? ''}",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.only(bottom: 8.0),
                                    child: Text(
                                      "*Price of products on subscription may change as per market changes",
                                      style: TextStyle(
                                        fontWeight: FontWeight.normal,
                                        color: Colors.orange,
                                        fontSize: 16,
                                      ),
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
                                              color: Colors.black,
                                              fontSize: 14),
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
                                                      style: TextStyle(
                                                          fontSize: 13),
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
                                                5, 5, 5, 5),
                                            decoration: BoxDecoration(
                                              border: Border.all(
                                                  color: Colors.grey,
                                                  width: 0.5),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              color: Colors.white,
                                            ),
                                            child: DropdownButtonHideUnderline(
                                              child: DropdownButton2<int>(
                                                underline: Container(
                                                    color: Colors.red),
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
                                                            addresses
                                                                .firstWhere(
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
                                                        var address =
                                                            entry.value;
                                                        return DropdownMenuItem<
                                                            int>(
                                                          value: address["id"],
                                                          child: Text(
                                                            "house no-${address["house"]}, street-${address["road"]}, "
                                                            "${address["floor"] != null ? "Floor-${address["floor"]}, " : ""}"
                                                            "${address["address"]}",
                                                            maxLines: 3,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style: const TextStyle(
                                                                fontSize: 13.5,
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
                                  const Text(
                                    "Select monthly date",
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: InkWell(
                                          onTap: () {
                                            int totalSum = _quantities
                                                .reduce((a, b) => a + b);

                                            var totalprice = totalSum *
                                                int.parse(widget.price
                                                        ?.replaceAll(
                                                            RegExp(r'[^0-9]'),
                                                            '') ??
                                                    "0");
                                            log("the qautnt ${_quantities} sum==${totalSum} totalprice=${totalprice}");
                                            apifunction(totalprice, totalSum);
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
                                            int totalSum = _quantities
                                                .reduce((a, b) => a + b);

                                            var totalprice = totalSum *
                                                int.parse(widget.price
                                                        ?.replaceAll(
                                                            RegExp(r'[^0-9]'),
                                                            '') ??
                                                    "0");
                                            log("the qautnt ${_quantities} sum==${totalSum} totalprice=${totalprice}");

                                            checkcoupon(
                                                totatslamountss: totalprice,
                                                storeid: widget.storeid,
                                                code: couponcode);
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
                                  TableCalendar(
                                    firstDay: DateTime.utc(2020, 1,
                                        1), // First day of calendar range
                                    lastDay: DateTime.now().add(const Duration(
                                        days:
                                            365)), // Last day is 1 year from now
                                    focusedDay:
                                        _focusedDay, // Focused day to open the calendar
                                    selectedDayPredicate: (day) {
                                      // setState(() {});
                                      return _selectedDates.contains(
                                          day); // Highlight selected days
                                    },
                                    onDaySelected: (selectedDay, focusedDay) {
                                      setState(() {
                                        if (_selectedDates
                                            .contains(selectedDay)) {
                                          _selectedDates.remove(
                                              selectedDay); // Deselect the date
                                        } else {
                                          _selectedDates.add(
                                              selectedDay); // Select the date
                                        }
                                        _selectedDay = selectedDay;
                                        _focusedDay = focusedDay;

                                        // Sort the dates after every selection
                                        _selectedDates
                                            .sort((a, b) => a.compareTo(b));
                                      });
                                    },
                                    onPageChanged: (focusedDay) {
                                      setState(() {
                                        _focusedDay = focusedDay;
                                      });
                                    },
                                    enabledDayPredicate: (day) {
                                      return day.isAfter(_today.subtract(
                                          const Duration(
                                              days:
                                                  1))); // Allow only future dates including today
                                    },
                                    calendarBuilders: CalendarBuilders(
                                      selectedBuilder: (context, date, _) {
                                        return Container(
                                          margin: const EdgeInsets.all(5.0),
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
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  _selectedDates.isNotEmpty
                                      ? ListView.builder(
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          itemCount: _selectedDates.length,
                                          shrinkWrap: true,
                                          itemBuilder: (context, index) {
                                            // Initialize the quantity list to match the selected dates
                                            if (_quantities.length <
                                                _selectedDates.length) {
                                              _quantities.add(
                                                  1); // Default quantity is 1 for each selected date
                                            }

                                            return Padding(
                                              padding:
                                                  const EdgeInsets.all(4.0),
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text(
                                                    "${_formatDate(_selectedDates[index])}",
                                                    style: const TextStyle(
                                                        fontSize: 16),
                                                  ),
                                                  Row(
                                                    children: [
                                                      InkWell(
                                                        onTap: () {
                                                          setState(() {
                                                            if (_quantities[
                                                                    index] >
                                                                1) {
                                                              _quantities[
                                                                  index]--;
                                                            }
                                                          });
                                                        },
                                                        child: Container(
                                                          decoration:
                                                              BoxDecoration(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        10),
                                                            border: Border.all(
                                                                width: 0.5,
                                                                color: Colors
                                                                    .grey),
                                                          ),
                                                          child: const Padding(
                                                            padding: EdgeInsets
                                                                .fromLTRB(
                                                                    3, 0, 3, 8),
                                                            child: Center(
                                                              child: Icon(Icons
                                                                  .minimize_rounded),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      const SizedBox(width: 5),
                                                      Text(
                                                          "${_quantities[index]}"), // Display quantity for the current index
                                                      const SizedBox(width: 5),
                                                      InkWell(
                                                        onTap: () {
                                                          setState(() {
                                                            _quantities[
                                                                index]++;
                                                          });
                                                        },
                                                        child: Container(
                                                          decoration:
                                                              BoxDecoration(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        10),
                                                            border: Border.all(
                                                                width: 0.5,
                                                                color: Colors
                                                                    .grey),
                                                          ),
                                                          child: const Padding(
                                                            padding: EdgeInsets
                                                                .fromLTRB(
                                                                    3, 3, 3, 3),
                                                            child: Center(
                                                              child: Icon(
                                                                  Icons.add),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                        )
                                      : const SizedBox(),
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

                                                content: Text(
                                                    'Choose address please'),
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
                                          } else if (_streetNumberController
                                              .text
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
                                          } else if (_selectedDates.length <
                                              1) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              const SnackBar(
                                                backgroundColor: Colors.red,
                                                content:
                                                    Text("Please choose date"),
                                                duration: Duration(
                                                    seconds:
                                                        1), // How long the SnackBar will be visible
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
                                            var dates =
                                                _formatDate(_selectedDates[0]);
                                            log("the dates ${_selectedDates}");
                                            dailysubscription(
                                                itemid: widget.itemid,
                                                quantity: widget.quantity,
                                                storeid: widget.storeid,
                                                couponid: couponidss,
                                                timeduration:
                                                    selectedTimeSlotText
                                                        .toString(),
                                                pincode: pincodecontroller.text
                                                    .toString(),
                                                address:
                                                    "flat/house number ${_houseController.text.toString()} Floor number ${_floorController.text.toString()} street number ${_streetNumberController.text.toString()} ${ctcontroller.text.toString()}",
                                                selectedDates: _selectedDates);
                                          }
                                        },
                                        child: Container(
                                          width:
                                              200, // Full width of the device
                                          height: 50, // Height of the button
                                          child: Container(
                                            color: Colors.green,
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.all(8.0),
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
                                                            fontSize: 16,
                                                            color:
                                                                Colors.white),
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
                              maxHeight: 0,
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
                      child: const Padding(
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
                              padding: const EdgeInsets.fromLTRB(5, 5, 5, 5),
                              decoration: BoxDecoration(
                                border:
                                    Border.all(color: Colors.grey, width: 0.5),
                                borderRadius: BorderRadius.circular(8),
                                color: Colors.white,
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton2<int>(
                                  underline: Container(color: Colors.red),
                                  isExpanded: true,
                                  dropdownStyleData: DropdownStyleData(
                                    maxHeight: 300, // Dropdown ki max height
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
                                  menuItemStyleData: const MenuItemStyleData(
                                    height: 60, // 👈 text cut issue solve
                                  ),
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
                                            enabled: true, // safe side
                                            child: Text(
                                              "house no-${address["house"]}, street-${address["road"]}, "
                                              "${address["floor"] != null ? "Floor-${address["floor"]}, " : ""}"
                                              "${address["address"]}",
                                              maxLines: 3,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                  fontSize: 13.5,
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
                    _selectedDates.isNotEmpty
                        ? ListView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _selectedDates.length,
                            shrinkWrap: true,
                            itemBuilder: (context, index) {
                              // Initialize the quantity list to match the selected dates
                              if (_quantities.length < _selectedDates.length) {
                                _quantities.add(
                                    1); // Default quantity is 1 for each selected date
                              }

                              return Padding(
                                padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "${_formatDate(_selectedDates[index])}",
                                      style: const TextStyle(fontSize: 16),
                                    ),
                                    Row(
                                      children: [
                                        InkWell(
                                          onTap: () {
                                            setState(() {
                                              if (_quantities[index] > 1) {
                                                _quantities[index]--;
                                              }
                                            });
                                          },
                                          child: Container(
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              border: Border.all(
                                                  width: 0.5,
                                                  color: Colors.grey),
                                            ),
                                            child: const Padding(
                                              padding: EdgeInsets.fromLTRB(
                                                  3, 0, 3, 8),
                                              child: Center(
                                                child: Icon(
                                                    Icons.minimize_rounded),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                            "${_quantities[index]}"), // Display quantity for the current index
                                        const SizedBox(width: 5),
                                        InkWell(
                                          onTap: () {
                                            setState(() {
                                              _quantities[index]++;
                                            });
                                          },
                                          child: Container(
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              border: Border.all(
                                                  width: 0.5,
                                                  color: Colors.grey),
                                            ),
                                            child: const Padding(
                                              padding: EdgeInsets.fromLTRB(
                                                  3, 3, 3, 3),
                                              child: Center(
                                                child: Icon(Icons.add),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          )
                        : const SizedBox(),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              int totalSum =
                                  _quantities.reduce((a, b) => a + b);

                              var totalprice = totalSum *
                                  int.parse(widget.price
                                          ?.replaceAll(RegExp(r'[^0-9]'), '') ??
                                      "0");
                              log("the qautnt ${_quantities} sum==${totalSum} totalprice=${totalprice}");
                              apifunction(totalprice, totalSum);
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
                              int totalSum =
                                  _quantities.reduce((a, b) => a + b);

                              var totalprice = totalSum *
                                  int.parse(widget.price
                                          ?.replaceAll(RegExp(r'[^0-9]'), '') ??
                                      "0");
                              log("the qautnt ${_quantities} sum==${totalSum} totalprice=${totalprice}");

                              checkcoupon(
                                  totatslamountss: totalprice,
                                  storeid: widget.storeid,
                                  code: couponcode);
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
                    const Padding(
                      padding: EdgeInsets.fromLTRB(8.0, 0, 8, 0),
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Text(
                          "Select monthly date",
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold, // Bold text
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    TableCalendar(
                      firstDay: DateTime.utc(
                          2020, 1, 1), // First day of calendar range
                      lastDay: DateTime.now().add(const Duration(
                          days: 365)), // Last day is 1 year from now
                      focusedDay:
                          _focusedDay, // Focused day to open the calendar
                      selectedDayPredicate: (day) {
                        // setState(() {});
                        return _selectedDates
                            .contains(day); // Highlight selected days
                      },
                      onDaySelected: (selectedDay, focusedDay) {
                        setState(() {
                          if (_selectedDates.contains(selectedDay)) {
                            _selectedDates
                                .remove(selectedDay); // Deselect the date
                          } else {
                            _selectedDates.add(selectedDay); // Select the date
                          }
                          _selectedDay = selectedDay;
                          _focusedDay = focusedDay;

                          // Sort the dates after every selection
                          _selectedDates.sort((a, b) => a.compareTo(b));
                        });
                      },
                      onPageChanged: (focusedDay) {
                        setState(() {
                          _focusedDay = focusedDay;
                        });
                      },
                      enabledDayPredicate: (day) {
                        return day.isAfter(_today.subtract(const Duration(
                            days:
                                1))); // Allow only future dates including today
                      },
                      headerStyle: const HeaderStyle(
                        formatButtonVisible: false, // Hide format button
                        // Background transparent
                      ),
                      calendarBuilders: CalendarBuilders(
                        selectedBuilder: (context, date, _) {
                          return Container(
                            margin: const EdgeInsets.all(5.0),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.blue.shade100,
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: Text(
                              '${date.day}',
                              style: const TextStyle(color: Colors.white),
                            ),
                          );
                        },
                      ),
                    ),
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
                    } else if (_selectedDates.length < 1) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          backgroundColor: Colors.red,
                          content: Text("Please choose date"),
                          duration: Duration(
                              seconds:
                                  1), // How long the SnackBar will be visible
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
                      var dates = _formatDate(_selectedDates[0]);
                      log("the dates ${_selectedDates}");
                      dailysubscription(
                          itemid: widget.itemid,
                          quantity: widget.quantity,
                          storeid: widget.storeid,
                          couponid: couponidss,
                          timeduration: selectedTimeSlotText.toString(),
                          pincode: pincodecontroller.text.toString(),
                          address:
                              "flat/house number ${_houseController.text.toString()} Floor number ${_floorController.text.toString()} street number ${_streetNumberController.text.toString()} ${ctcontroller.text.toString()}",
                          selectedDates: _selectedDates);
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

  List<int> _quantities = [];
}
