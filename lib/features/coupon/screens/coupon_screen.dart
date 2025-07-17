import 'dart:convert';
import 'dart:developer';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/features/cart/controllers/cart_controller.dart';
import 'package:zapitly_store_at_door/features/checkout/widgets/coupon_models.dart';
import 'package:zapitly_store_at_door/features/coupon/controllers/coupon_controller.dart';
import 'package:zapitly_store_at_door/features/profile/controllers/profile_controller.dart';
import 'package:zapitly_store_at_door/helper/auth_helper.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_app_bar.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_snackbar.dart';
import 'package:zapitly_store_at_door/common/widgets/footer_view.dart';
import 'package:zapitly_store_at_door/common/widgets/menu_drawer.dart';
import 'package:zapitly_store_at_door/common/widgets/no_data_screen.dart';
import 'package:zapitly_store_at_door/common/widgets/not_logged_in_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import 'package:zapitly_store_at_door/common/widgets/web_page_title_widget.dart';
import 'package:zapitly_store_at_door/features/coupon/widgets/coupon_card_widget.dart';
import 'package:zapitly_store_at_door/util/images.dart';

class CouponScreen extends StatefulWidget {
  const CouponScreen({super.key});

  @override
  State<CouponScreen> createState() => _CouponScreenState();
}

class _CouponScreenState extends State<CouponScreen> {
  ScrollController scrollController = ScrollController();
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
      // Get.find<CouponController>().getCouponList();
      apifunction();
    }
  }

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

  var emp = 0;

  Future<void> apifunction() async {
    String apiUrl = "${AppConstants.baseUrl}/api/v1/coupon/list/new";
    log("the body of this is the -----------");
    Map<String, String> headers = {
      "Content-Type": "application/json",
      "Accept": "application/json",
      "latitude": "${latitude}",
      "longitude": "${longitude}",
      "moduleid": "1",
      "x-localization": "en",
      "zoneid": "[1]",
    };

    var cartController = Get.find<CartController>();
    var cartList = cartController.cartList;
    emp = 0;
    setState(() {});
    // Ensure cartList is not empty
    if (cartList.isEmpty) {
      emp = 10;
      setState(() {});
      print("Error: cartList is empty. Cannot proceed with API call.");
      return;
    }

    // Convert `cartList` to API-compatible format
    List<Map<String, dynamic>> details = cartList.map((cartItem) {
      return {
        "item_name": cartItem.item?.name ?? "",
        "item_id": cartItem.item?.id?.toString() ?? "",
        "category_id": cartItem.item?.categoryId?.toString() ?? "",
        "quantity": cartItem.quantity?.toString() ?? "0",
        "price": cartItem.price?.toString() ?? "0",
        "total_price":
            ((cartItem.quantity ?? 0) * (cartItem.price ?? 0)).toString(),
      };
    }).toList();

    log("rao sabh the body of this is the ########### ${details}");

    Map<String, dynamic> body = {
      "user_id": "${Get.find<ProfileController>().userInfoModel?.id}",
      "module_id": "${cartList[0].item?.moduleId ?? "N/A"}",
      "store_id": "${cartList[0].item?.storeId ?? "N/A"}",
      "details": details,
    };
    emp = 0;
    setState(() {});
    log("the body of this is the rao sabh rrrrrrr ${body}");

    try {
      var response = await http.post(
        Uri.parse(apiUrl),
        headers: headers,
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        allcouponlist =
            listCouponModelFromJson(jsonDecode(jsonEncode(response.body)));
        emp = 2;
        setState(() {});
        log("API Response: rao sabh 111 ${response.body}");
        setState(() {});
      } else {
        emp = 1;
        print(
            "Error: rao sabh 33333333333 ${response.statusCode} - ${response.body}");
        setState(() {});
      }
    } catch (e) {
      emp = 1;
      print("API Error: rao sabh 44444444 $e");
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isLoggedIn = AuthHelper.isLoggedIn();
    return Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        // backgroundColor: Colors.red,
        appBar: CustomAppBar(
            lang: longitude,
            lat: latitude,
            address: prefs?.getString('name') ?? 'your_location',
            title: 'coupon'.tr),
        endDrawer: const MenuDrawer(),
        endDrawerEnableOpenDragGesture: false,
        body: AuthHelper.isLoggedIn()
            ? GetBuilder<CouponController>(builder: (couponController) {
                if (emp == 0) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (emp == 10) {
                  return NoDataScreen(
                      text: 'no_coupon_found'.tr, showFooter: true);
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    await apifunction();
                  },
                  child: allcouponlist != null && allcouponlist!.isNotEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: ListView.builder(
                            itemCount: allcouponlist?.length ?? 0,
                            shrinkWrap: true,
                            itemBuilder: (context, index) {
                              final coupon = allcouponlist![
                                  index]; // Avoid repetitive null checks

                              return InkWell(
                                onTap: () {
                                  Clipboard.setData(ClipboardData(
                                      text: coupon.code.toString()));
                                  if (!ResponsiveHelper.isDesktop(context)) {
                                    showCustomSnackBar('coupon_code_copied'.tr,
                                        isError: false);
                                  }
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

                                        const SizedBox(width: 10), // Spacing

                                        /// **Vertical Divider**
                                        Container(
                                            height: 80,
                                            width: 2,
                                            color: Colors.grey),

                                        const SizedBox(width: 10), // Spacing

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
                        )
                      : NoDataScreen(
                          text: 'no_coupon_found'.tr, showFooter: true),
                );
              })
            : NotLoggedInScreen(callBack: (value) {
                initCall();
                setState(() {});
              }));
  }
}
