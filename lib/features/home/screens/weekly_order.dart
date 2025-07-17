// ignore_for_file: unnecessary_brace_in_string_interps

import 'dart:convert';
import 'dart:developer';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/common/controllers/theme_controller.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_image.dart';
import 'package:table_calendar/table_calendar.dart';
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

class Weeklyorderui extends StatefulWidget {
  final String? name;
  final String? image;
  final String? price;

  final String? quantity;
  final String? itemid;
  final String? storeid;
  final String? categoryid;
  final String? moduleid;
  Weeklyorderui(
      {super.key,
      this.price,
      this.name,
      this.image,
      this.moduleid,
      this.categoryid,
      this.quantity,
      this.itemid,
      this.storeid});

  @override
  State<Weeklyorderui> createState() => _WeeklyorderuiState();
}

class _WeeklyorderuiState extends State<Weeklyorderui> {
  // List of full day names
  List<String> dayNames = [
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday'
  ];

  Map<String, bool> selectedDays = {}; // To track selection of each day
  Map<String, int> dayQuantities = {}; // To track quantity for each day

  var click = 0; // 0 for no selection, 1 for weekdays, 2 for weekends
  DateTime focusedDate = DateTime.now(); // Currently focused month/day

  late DateTime selectedDate;
  late List<DateTime> markedDates;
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

  var couponcode = " Add Voucher";
  var couponidss;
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
    zoness = prefs?.getString('zoneid');

    // Fetch the saved latitude and longitude
    latitude = prefs.getString('latitude');
    longitude = prefs.getString('longitude');
    zoness = prefs?.getString('zoneid');

    log("tttttttttttttttttttttttttt $latitude");
    log("tttttttttttttttttttttttttt $longitude");

    if (latitude != null && longitude != null) {
      locationchecksss(latitude, longitude);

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
        prefs.getString('longitude') == null) {
      // getUserCurrentLocation();
    }
    setState(() {});
  }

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      fetchTimeSlots();
      fetchAddressList();
    });
    selectedDate = DateTime.now();
    markedDates = [];
    fetchLatLng();
    fetchLonglat();

    // Initially, all days are unselected and quantity is 1
    selectedDays = {
      'Sunday': false,
      'Monday': false,
      'Tuesday': false,
      'Wednesday': false,
      'Thursday': false,
      'Friday': false,
      'Saturday': false,
    };
    dayQuantities = {
      'Sunday': 1,
      'Monday': 1,
      'Tuesday': 1,
      'Wednesday': 1,
      'Thursday': 1,
      'Friday': 1,
      'Saturday': 1,
    };
  }

  var c = 0;

  List<Map<String, String>> addressesWithId =
      []; // List to store the addresses and ids
  Map<String, String>? selectedAddressWithId;
  var ctcontroller = TextEditingController();
  var pincodecontroller = TextEditingController();
  var _houseController = TextEditingController();

  var _streetNumberController = TextEditingController();
  var _floorController = TextEditingController();

  var addressid;
  String formatDate(String date) {
    DateTime parsedDate = DateTime.parse(date);
    return "${parsedDate.day} ${_getMonthName(parsedDate.month)} ${parsedDate.year}";
  }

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

  // Function to toggle day selection

  void toggleDay(String day) {
    setState(() {
      // Toggle the selection instead of resetting
      selectedDays[day] = !(selectedDays[day] ?? false);

      // If selected, set quantity to 1; otherwise, remove it
      if (selectedDays[day] == true) {
        dayQuantities[day] = 1;
      } else {
        dayQuantities.remove(day);
      }

      // Update the marked dates based on new selections
      _updateMarkedDates();
    });
  }

  void _updateMarkedDates() {
    markedDates.clear();
    DateTime now = DateTime.now();

    if (selectedDays.containsValue(true)) {
      // Iterate through all days of the current month
      for (var i = 1; i <= 31; i++) {
        DateTime dayOfMonth = DateTime(focusedDate.year, focusedDate.month, i);
        String weekday = dayNames[dayOfMonth.weekday % 7];

        // If the day is selected and the date is in the future, mark it
        if (selectedDays[weekday] == true && dayOfMonth.isAfter(now)) {
          markedDates.add(dayOfMonth);
        }
      }
    }
    log("Marked Dates: $markedDates");
  }

// Usage in UI:

  // Function to select weekdays (Mon-Fri)
  void selectWeekdays() {
    setState(() {
      selectedDays = {
        'Sunday': false,
        'Monday': true,
        'Tuesday': true,
        'Wednesday': true,
        'Thursday': true,
        'Friday': true,
        'Saturday': false,
      };
      dayQuantities = {
        'Sunday': 1,
        'Monday': 1,
        'Tuesday': 1,
        'Wednesday': 1,
        'Thursday': 1,
        'Friday': 1,
        'Saturday': 1,
      };
      click = 1; // Set click to 1 for weekdays selection
    });
    _updateMarkedDates();
  }

  // Function to select weekends (Sat-Sun)
  void selectWeekends() {
    setState(() {
      selectedDays = {
        'Sunday': true,
        'Monday': false,
        'Tuesday': false,
        'Wednesday': false,
        'Thursday': false,
        'Friday': false,
        'Saturday': true,
      };
      dayQuantities = {
        'Sunday': 1,
        'Monday': 1,
        'Tuesday': 1,
        'Wednesday': 1,
        'Thursday': 1,
        'Friday': 1,
        'Saturday': 1,
      };
      click = 2; // Set click to 2 for weekends selection
    });
    _updateMarkedDates();
  }

  var zoness;

  // Function to update quantity for a day
  void updateQuantity(String day, int change) {
    setState(() {
      // Prevent quantity from going below 1
      dayQuantities[day] = (dayQuantities[day]! + change).clamp(1, 10);
    });
  }

  // Function to display "Every <day>" for selected days with quantity control
  Widget buildSelectedDayMessage(String day) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Text(
            'Every $day',
            style: const TextStyle(
                fontWeight: FontWeight.normal,
                color: Colors.grey,
                fontSize: 16),
          ),
          const Text(
            '  of every week',
            style: TextStyle(
                fontWeight: FontWeight.normal,
                color: Colors.grey,
                fontStyle: FontStyle.italic,
                fontSize: 14),
          ),
          Spacer(),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.remove),
                onPressed:
                    selectedDays[day]! ? () => updateQuantity(day, -1) : null,
              ),
              Text(
                '${dayQuantities[day]}',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.add),
                onPressed:
                    selectedDays[day]! ? () => updateQuantity(day, 1) : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  bool loading = false;

  void sendDataToAPI({
    var storeid,
    var itemid,
    var quantity,
    var address,
    var pincode,
    var timeduration,
    var couponid,
  }) async {
    List<Map<String, dynamic>> details = [];
    DateTime? startDate;

    // Loop through the selected days and prepare the details list for the API
    selectedDays.forEach((day, isSelected) {
      if (isSelected) {
        // Get the corresponding quantity for the selected day
        int quantity = dayQuantities[day] ?? 1;

        // Determine the day index (Sunday = 0, Monday = 1, ..., Saturday = 6)
        int dayIndex = dayNames.indexOf(day);

        // Get the first selected date as the start date from markedDates
        if (startDate == null && markedDates.isNotEmpty) {
          startDate = markedDates
              .first; // Assuming first date in markedDates is the start date
        }

        // Add the details to the API list
        details.add({
          "quantity": quantity,
          "date": null, // If you want to add specific dates, update this part
          "day": dayIndex
        });
      }
    });
    // Check if startDate is null (shouldn't be null if any day is selected)

    if (details.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          duration: Duration(seconds: 1),
          content: Text("Please select at least one day."),
        ),
      );
      return;
    }
    if (markedDates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          duration: Duration(seconds: 1),
          content: Text(
              "Please select next month day.this day is not available in this month"),
        ),
      );
      return;
    }

    // Safely pass the startDate to _formatFullDate
    var formattedStartDate =
        _formatFullDate(startDate!); // Use `!` to assert non-null value

    // Prepare the request body
    var body = jsonEncode({
      "module_id": '1', // Assuming module_id is static
      "store_id": storeid.toString(), // Assuming store_id is static
      "start_date": formattedStartDate, // Pass the start date from marked dates

      "address": address,
      'time_duration': '$timeduration',
      'coupon_id': '$couponid',
      "pincode": pincode,
      "frequency":
          "weekly", // Frequency can be adjusted dynamically (e.g., "monthly")
      "item_id": itemid.toString(), // Assuming item_id is static
      "details": details, // Pass the details array
    });

    // Log the body to check the request format
    log("Request Body: $body");

    // Define the headers for the API request
    var headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization':
          'Bearer ${prefs?.getString(AppConstants.token)}', // Your token here
    };

    var url = Uri.parse(
        "${AppConstants.baseUrl}${AppConstants.subscriptions}"); // API URL
    log("the answer is the  api name -$url");
    try {
      // Sending the request to the server
      var response = await http.post(url, headers: headers, body: body);

      if (response.statusCode == 200) {
        var responseBody = jsonDecode(response.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            duration: Duration(seconds: 1),
            content: Text("Success: ${responseBody['message']}"),
          ),
        );
        showCustomDialog(context);

        // Get.back(); // Navigate back after success

        // Handle success logic here (e.g., navigation, resetting UI)
      } else {
        var errorBody = jsonDecode(response.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            duration: Duration(seconds: 2),
            content: Text("Failed: ${errorBody['message']}"),
          ),
        );
        // Get.back(); // Navigate back after success
      }
    } catch (e) {
      // Handle network errors or other exceptions
      log("Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: Duration(seconds: 1),
          content: Text("An error occurred. Please try again."),
        ),
      );
    }
  }

  List<Subscouponmodel>? allcouponlist;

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
          "quantity": "$totalquanity",
          "price": "${widget.price}",
          "total_price": "$totalprice",
          "subscription": "Weekly"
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
                  coupon.cKey == "Subscription" && coupon.cValue == "Weekly")
              .toList();
          log("the filter length ${filteredCoupons.length}");
          if (filteredCoupons.isEmpty) {
            showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  title: Text('Error'),
                  content: Text('Coupon not found!'),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop(); // Close the dialog
                      },
                      child: Text('OK'),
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
                            icon: Icon(Icons.close),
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
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                "${formatDate(coupon.startDate.toString() ?? "")} to ${formatDate(coupon.expireDate.toString() ?? "")} ",
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                "*Min Purchase of ${coupon.discount}",
                                                style: TextStyle(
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
                              child: Text("Close"),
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
                  coupon.cKey == "Subscription" && coupon.cValue == "Weekly")
              .toList();
          log("the filter length ${filteredCoupons.length}");
          if (filteredCoupons.length == 0) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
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
              shape: RoundedRectangleBorder(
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
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                "${formatDate(coupon.startDate.toString())} to ${formatDate(coupon.expireDate.toString())}",
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                "*Min Purchase of ${coupon.minPurchase}",
                                                style: TextStyle(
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

  void showCustomDialog(BuildContext context) {
    showDialog(
      context: context,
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
                Text("Congratulations your subscribtion has been done"),
                SizedBox(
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
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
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

// Helper function to format the date as a string (for example "2025-12-23")

// Helper function to format the date as a string (for example "2025-12-23")
  String _formatFullDate(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  // Function to get events for specific day (to mark dates)
  List<DateTime> _getEventsForDay(DateTime day) {
    return markedDates
        .where((date) => date.day == day.day && date.month == day.month)
        .toList();
  }

  List<AddressModel>? addressdrop;
  AddressModel? selectedAddressModel;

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

  void checkcoupon({var code, var storeid, var totatslamountss}) async {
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
        double totalAmount = (totatslamountss is int)
            ? totatslamountss.toDouble()
            : double.tryParse(totatslamountss.toString()) ?? 0.0;
        double minPurchase = (applycoupons?.minPurchase ?? 0).toDouble();
        String discountType = applycoupons?.discountType ?? "";
        double discountPercent = (applycoupons?.discount ?? 0).toDouble();
        double discountAmount = (applycoupons?.discount ?? 0).toDouble();
        double maxDiscount = (applycoupons?.maxDiscount ?? 0).toDouble();
        log("the discoutn type $discountType");
        if (totalAmount < minPurchase) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.red,
              duration: Duration(seconds: 1), // Snackbar duration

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
            duration: Duration(seconds: 1), // Snackbar duration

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: ResponsiveHelper.isDesktop(context)
            ? WebMenuBar(
                num: "1",
                token: '${prefs?.getString(AppConstants.token)}',
                zones: zoness,
                lang: longitude,
                lat: latitude,
                address: prefs?.getString('name') ?? '',
              )
            : AppBar(
                automaticallyImplyLeading: true,
                centerTitle: true,
                title: const Text(
                  "Weekly",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                ),
              ),
        body: ResponsiveHelper.isDesktop(context)
            ? SingleChildScrollView(
                child: FooterView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                        minHeight: MediaQuery.of(context).size.height - 560),
                    child: Center(
                      child: SizedBox(
                        width: Dimensions.webMaxWidth,
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Left side - Image
                              Expanded(
                                flex: 1,
                                child: Column(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(0.0),
                                      child: CustomImage(
                                        image: '${widget.image}',
                                        height:
                                            ResponsiveHelper.isDesktop(context)
                                                ? 600
                                                : 200,
                                        width:
                                            MediaQuery.of(context).size.width,
                                      ),
                                    ),
                                  ],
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
                                      padding:
                                          const EdgeInsets.fromLTRB(8, 0, 8, 8),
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
                                            // 🔽 Popup ki styling
                                            dropdownStyleData:
                                                DropdownStyleData(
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
                                                    return DropdownMenuItem<
                                                        int>(
                                                      value: slot["id"],
                                                      child: Text(
                                                        slot["time_duration"],
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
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
                                              padding:
                                                  const EdgeInsets.fromLTRB(
                                                      0, 5, 5, 0),
                                              decoration: BoxDecoration(
                                                border: Border.all(
                                                    color: Colors.grey,
                                                    width: 0.5),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                color: Colors.white,
                                              ),
                                              child:
                                                  DropdownButtonHideUnderline(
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
                                                  style: TextStyle(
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
                                                            addresses
                                                                .firstWhere(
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

                                                          pincodecontroller
                                                                  .text =
                                                              extractPincode(
                                                                  addressString);
                                                          log("hihihi ${extractPincode(addressString)}");

                                                          _floorController
                                                                  .text =
                                                              selectedAddress[
                                                                      "floor"] ??
                                                                  "";
                                                          _houseController
                                                                  .text =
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
                                                          DropdownMenuItem<int>(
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
                                                            value:
                                                                address["id"],
                                                            child: Text(
                                                              "house no-${address["house"]}, street-${address["road"]}, "
                                                              "${address["floor"] != null ? "Floor-${address["floor"]}, " : ""}"
                                                              "${address["address"]}",
                                                              maxLines: 3,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              style: TextStyle(
                                                                  fontSize:
                                                                      13.5,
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
                                    const SizedBox(height: 10),
                                    const Text(
                                      "Select day(s) for Delivery",
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18),
                                    ),
                                    SizedBox(
                                      height: 50,
                                      child: ListView.builder(
                                        scrollDirection: Axis.horizontal,
                                        itemCount: dayNames.length,
                                        itemBuilder: (context, index) {
                                          return Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: GestureDetector(
                                              onTap: () =>
                                                  toggleDay(dayNames[index]),
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  color: selectedDays[
                                                          dayNames[index]]!
                                                      ? Colors.blue.shade200
                                                      : Colors.blue.shade50,
                                                ),
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.all(8.0),
                                                  child: Text(
                                                    dayNames[index],
                                                    style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Row(
                                        children: [
                                          InkWell(
                                            onTap: selectWeekdays,
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: click == 1
                                                    ? const Color.fromARGB(
                                                        255, 102, 166, 218)
                                                    : Colors.blue.shade50,
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: Center(
                                                child: Padding(
                                                  padding: const EdgeInsets.all(
                                                      12.0),
                                                  child: Text(
                                                    "Weekdays",
                                                    style: TextStyle(
                                                        color: click == 1
                                                            ? Colors.white
                                                            : Colors.black,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 18),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 50),
                                          InkWell(
                                            onTap: selectWeekends,
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: click == 2
                                                    ? const Color.fromARGB(
                                                        255, 102, 166, 218)
                                                    : Colors.blue.shade50,
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: Center(
                                                child: Padding(
                                                  padding: const EdgeInsets.all(
                                                      12.0),
                                                  child: Text(
                                                    "Weekends",
                                                    style: TextStyle(
                                                        color: click == 2
                                                            ? Colors.white
                                                            : Colors.black,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 18),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    const Padding(
                                      padding: EdgeInsets.all(8.0),
                                      child: Align(
                                        alignment: Alignment.topLeft,
                                        child: Text(
                                          "Selected Days",
                                          style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Column(
                                        children: selectedDays.entries
                                            .where((entry) => entry.value)
                                            .map((entry) =>
                                                buildSelectedDayMessage(
                                                    entry.key))
                                            .toList(),
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: InkWell(
                                            onTap: () {
                                              // apifunction();
                                              int quantity = 0;
                                              var sum = 0;
                                              selectedDays
                                                  .forEach((day, isSelected) {
                                                if (isSelected) {
                                                  // Get the corresponding quantity for the selected day
                                                  quantity =
                                                      dayQuantities[day] ?? 1;

                                                  // Determine the day index (Sunday = 0, Monday = 1, ..., Saturday = 6)
                                                  int dayIndex =
                                                      dayNames.indexOf(day);
                                                  sum = sum + quantity;
                                                }
                                              });
                                              var totalprice = sum *
                                                  int.parse(widget.price
                                                          ?.replaceAll(
                                                              RegExp(r'[^0-9]'),
                                                              '') ??
                                                      "0");

                                              if (sum != 0) {
                                                apifunction(totalprice, sum);
                                              } else {
                                                SnackBar(
                                                  content: Text(
                                                    'Choose days',
                                                    style: TextStyle(
                                                        color: Colors.white),
                                                  ),
                                                  backgroundColor: Colors.red,
                                                  duration:
                                                      Duration(seconds: 3),
                                                );
                                              }
                                              log("the quanityof the item is the $sum $totalprice");
                                            },
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.all(8.0),
                                              child: Container(
                                                decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10),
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
                                                        style:
                                                            const TextStyle(),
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
                                                                color:
                                                                    Colors.red,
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
                                              if (couponcode !=
                                                  ' Add Voucher') {
                                                int quantity = 0;
                                                var sum = 0;
                                                selectedDays
                                                    .forEach((day, isSelected) {
                                                  if (isSelected) {
                                                    // Get the corresponding quantity for the selected day
                                                    quantity =
                                                        dayQuantities[day] ?? 1;

                                                    // Determine the day index (Sunday = 0, Monday = 1, ..., Saturday = 6)
                                                    int dayIndex =
                                                        dayNames.indexOf(day);
                                                    sum = sum + quantity;
                                                  }
                                                });
                                                var totalprice = sum *
                                                    int.parse(widget.price
                                                            ?.replaceAll(
                                                                RegExp(
                                                                    r'[^0-9]'),
                                                                '') ??
                                                        "0");
                                                checkcoupon(
                                                    totatslamountss: totalprice,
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
                                                    duration:
                                                        Duration(seconds: 2),
                                                  ),
                                                );
                                              }
                                            },
                                            child: Container(
                                              decoration: BoxDecoration(
                                                  color: Colors.green,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          10)),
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
                                      focusedDay: selectedDate,
                                      firstDay: DateTime.utc(2020, 1, 1),
                                      lastDay: DateTime.utc(2030, 12, 31),
                                      selectedDayPredicate: (day) {
                                        return selectedDays[
                                            dayNames[day.weekday % 7]]!;
                                      },
                                      onDaySelected: (selectedDay, focusedDay) {
                                        if (selectedDay
                                            .isAfter(DateTime.now())) {
                                          setState(() {
                                            selectedDate = selectedDay;
                                          });
                                        }
                                      },
                                      calendarStyle: CalendarStyle(
                                        todayDecoration: BoxDecoration(
                                          color: Colors.blue,
                                          shape: BoxShape.circle,
                                        ),
                                        selectedDecoration: BoxDecoration(
                                          color: Colors.blue.shade50,
                                          shape: BoxShape.circle,
                                        ),
                                        defaultDecoration: BoxDecoration(
                                          color: Colors
                                              .transparent, // No color for default past dates
                                          shape: BoxShape.circle,
                                        ),
                                        selectedTextStyle:
                                            TextStyle(color: Colors.red),
                                        outsideDaysVisible: false,
                                      ),
                                      eventLoader: _getEventsForDay,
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
                                                  backgroundColor: Colors.red,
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

                                                  content: Text(
                                                      'Please fill pincode'),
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
                                              sendDataToAPI(
                                                  itemid: widget.itemid,
                                                  quantity: widget.quantity,
                                                  couponid: couponidss,
                                                  timeduration:
                                                      selectedTimeSlotText
                                                          .toString(),
                                                  pincode:
                                                      pincodecontroller
                                                          .text
                                                          .toString(),
                                                  address:
                                                      "flat/house number ${_houseController.text.toString()} Floor number ${_floorController.text.toString()} street number ${_streetNumberController.text.toString()} ${ctcontroller.text.toString()}",
                                                  storeid: widget.storeid);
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
                                                              fontSize: 14,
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
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              )
            : SafeArea(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(0.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(0.0),
                                child: CustomImage(
                                  image: '${widget.image}',
                                  height: 200,
                                  width: 315,
                                ),
                              ),
                              SizedBox(
                                height: 30,
                              ),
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
                              border:
                                  Border.all(color: Colors.grey, width: 0.5),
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
                                    border: Border.all(
                                        color: Colors.black, width: 0.5),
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
                                            style: TextStyle(fontSize: 13),
                                          ),
                                        )
                                      ]
                                    : timeSlots
                                        .map<DropdownMenuItem<int>>((slot) {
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
                                  padding:
                                      const EdgeInsets.fromLTRB(0, 5, 5, 0),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                        color: Colors.grey, width: 0.5),
                                    borderRadius: BorderRadius.circular(8),
                                    color: Colors.white,
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton2<int>(
                                      underline: Container(color: Colors.red),
                                      isExpanded: true,
                                      dropdownStyleData: DropdownStyleData(
                                        maxHeight:
                                            250, // Dropdown ki max height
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
                                                  selectedAddress['address'] ??
                                                      "";

                                              pincodecontroller.text =
                                                  extractPincode(addressString);
                                              log("hihihi ${extractPincode(addressString)}");

                                              _floorController.text =
                                                  selectedAddress["floor"] ??
                                                      "";
                                              _houseController.text =
                                                  selectedAddress["house"] ??
                                                      "";
                                              ctcontroller.text =
                                                  selectedAddress?['address'] ??
                                                      '';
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
                                              .map<DropdownMenuItem<int>>(
                                                  (entry) {
                                              int index = entry.key;
                                              var address = entry.value;
                                              return DropdownMenuItem<int>(
                                                value: address["id"],
                                                child: Text(
                                                  "house no-${address["house"]}, street-${address["road"]}, "
                                                  "${address["floor"] != null ? "Floor-${address["floor"]}, " : ""}"
                                                  "${address["address"]}",
                                                  maxLines: 3,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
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

                        // Align(
                        //   alignment: Alignment.topLeft,
                        //   child: Padding(
                        //     padding: EdgeInsets.only(left: 8.0),
                        //     child: Row(
                        //       children: [
                        //         const Text(
                        //           "Choose Start Date for Subscription",
                        //           style: TextStyle(
                        //               fontWeight: FontWeight.bold,
                        //               color: Colors.black,
                        //               fontSize: 16),
                        //         ),
                        //         const SizedBox(
                        //           width: 10,
                        //         ),
                        //         Container(
                        //           height: 22,
                        //           width: 22,
                        //           decoration: BoxDecoration(
                        //               color: const Color.fromARGB(
                        //                   255, 205, 176, 225),
                        //               borderRadius: BorderRadius.circular(10)),
                        //         ),
                        //       ],
                        //     ),
                        //   ),
                        // ),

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

                        // const SizedBox(height: 100),
                        const Text(
                          "Select day(s) for Delivery",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                        // Day selection UI
                        SizedBox(
                          height: 50,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: dayNames.length,
                            itemBuilder: (context, index) {
                              return Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: GestureDetector(
                                  onTap: () => toggleDay(dayNames[index]),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      color: selectedDays[dayNames[index]]!
                                          ? Colors.blue.shade200
                                          : Colors.blue.shade50,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                        dayNames[index],
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

                        // Quick selection (remains unchanged)
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            children: [
                              InkWell(
                                onTap: selectWeekdays,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: click == 1
                                        ? const Color.fromARGB(
                                            255, 102, 166, 218)
                                        : Colors.blue.shade50,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Center(
                                    child: Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Text(
                                        "Weekdays",
                                        style: TextStyle(
                                            color: click == 1
                                                ? Colors.white
                                                : Colors.black,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 50),
                              InkWell(
                                onTap: selectWeekends,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: click == 2
                                        ? const Color.fromARGB(
                                            255, 102, 166, 218)
                                        : Colors.blue.shade50,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Center(
                                    child: Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Text(
                                        "Weekends",
                                        style: TextStyle(
                                            color: click == 2
                                                ? Colors.white
                                                : Colors.black,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 40),
                              selectedDays.containsValue(true)
                                  ? InkWell(
                                      onTap: () {
                                        setState(() {
                                          click = 5;
                                          selectedDays.updateAll((key, value) =>
                                              false); // Sabko false kar raha hai
                                        });
                                      },
                                      child: Icon(
                                        Icons.cancel_outlined,
                                        color: Colors.red,
                                      ),
                                    )
                                  : SizedBox() // Agar koi din select nahi hai toh kuch bhi show na ho
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: Text(
                              "Selected Days",
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        // Display selected days with quantity control
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            children: selectedDays.entries
                                .where((entry) =>
                                    entry.value) // Filter selected days
                                .map((entry) =>
                                    buildSelectedDayMessage(entry.key))
                                .toList(),
                          ),
                        ),
                        // const SizedBox(height: 20),
                        // Calendar with date selection
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  // apifunction();
                                  int quantity = 0;
                                  var sum = 0;
                                  selectedDays.forEach((day, isSelected) {
                                    if (isSelected) {
                                      // Get the corresponding quantity for the selected day
                                      quantity = dayQuantities[day] ?? 1;

                                      // Determine the day index (Sunday = 0, Monday = 1, ..., Saturday = 6)
                                      int dayIndex = dayNames.indexOf(day);
                                      sum = sum + quantity;
                                    }
                                  });
                                  var totalprice = sum *
                                      int.parse(widget.price?.replaceAll(
                                              RegExp(r'[^0-9]'), '') ??
                                          "0");

                                  if (totalprice != 0) {
                                    apifunction(totalprice, sum);
                                  } else {
                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(const SnackBar(
                                      content: Text(
                                        'Choose atleast one day',
                                        style: TextStyle(color: Colors.white),
                                      ),
                                      backgroundColor: Colors.red,
                                      duration: Duration(seconds: 1),
                                    ));
                                  }
                                  log("the quanityof the item is the $sum $totalprice");
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Container(
                                    decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                            color: Colors.grey, width: 0.5)),
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                          8.0, 12, 8, 12),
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
                                    int quantity = 0;
                                    var sum = 0;
                                    selectedDays.forEach((day, isSelected) {
                                      if (isSelected) {
                                        // Get the corresponding quantity for the selected day
                                        quantity = dayQuantities[day] ?? 1;

                                        // Determine the day index (Sunday = 0, Monday = 1, ..., Saturday = 6)
                                        int dayIndex = dayNames.indexOf(day);
                                        sum = sum + quantity;
                                      }
                                    });
                                    var totalprice = sum *
                                        int.parse(widget.price?.replaceAll(
                                                RegExp(r'[^0-9]'), '') ??
                                            "0");
                                    checkcoupon(
                                        totatslamountss: totalprice,
                                        storeid: widget.storeid,
                                        code: couponcode);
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
                                    padding:
                                        EdgeInsets.fromLTRB(8.0, 12, 8, 12),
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

                        TableCalendar(
                          focusedDay: focusedDate,
                          firstDay: DateTime.utc(2020, 1, 1),
                          lastDay: DateTime.utc(2030, 12, 31),
                          selectedDayPredicate: (day) {
                            return selectedDays[dayNames[day.weekday % 7]]!;
                          },
                          onDaySelected: (selectedDay, focusedDay) {
                            if (selectedDays[
                                dayNames[selectedDay.weekday % 7]]!) {
                              setState(() {
                                selectedDate = selectedDay;
                                focusedDate = focusedDay; // Focused month/day
                              });
                            }
                          },
                          onPageChanged: (newFocusedDay) {
                            // Update focused month when swiped
                            setState(() {
                              focusedDate = newFocusedDay;
                            });
                          },
                          headerStyle: const HeaderStyle(
                            formatButtonVisible: false, // Hide format button
                            // Background transparent
                          ),
                          calendarStyle: CalendarStyle(
                            todayDecoration: BoxDecoration(
                              color: Colors.blue,
                              shape: BoxShape.circle,
                            ),
                            selectedDecoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              shape: BoxShape.circle,
                            ),
                            selectedTextStyle: TextStyle(
                                color: Colors
                                    .red), // Red color for selected day text
                          ),
                          eventLoader: _getEventsForDay,
                        ),

                        // Display the selected date
                        // Padding(
                        //   padding: const EdgeInsets.all(8.0),
                        //   child: Text(
                        //     'Selected Date: ${selectedDate.toLocal()}',
                        //     style: TextStyle(
                        //         fontSize: 18, fontWeight: FontWeight.bold),
                        //   ),
                        // ),
                      ],
                    ),
                  ),
                ),
              ),
        bottomNavigationBar: ResponsiveHelper.isDesktop(context)
            ? SizedBox()
            : Padding(
                padding: const EdgeInsets.all(8.0),
                child: InkWell(
                  onTap: () {
                    if (ctcontroller.text.toString().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          duration: Duration(seconds: 1), // Snackbar duration
                          backgroundColor: Colors.red,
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
                      sendDataToAPI(
                          itemid: widget.itemid,
                          quantity: widget.quantity,
                          pincode: pincodecontroller.text.toString(),
                          couponid: couponidss.toString(),
                          timeduration: selectedTimeSlotText.toString(),
                          address:
                              "flat/house number ${_houseController.text.toString()} Floor number ${_floorController.text.toString()} street number ${_streetNumberController.text.toString()} ${ctcontroller.text.toString()}",
                          storeid: widget.storeid);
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
