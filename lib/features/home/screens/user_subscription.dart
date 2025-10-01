import 'dart:convert';
import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:shared_preferences/shared_preferences.dart';
// import 'package:zapitly_store_at_door/features/home/screens/model';
import 'package:zapitly_store_at_door/features/home/screens/subscribe_item_detail_model.dart';
import 'package:zapitly_store_at_door/features/home/screens/subscribe_item_details.dart';
import 'package:zapitly_store_at_door/features/home/screens/subscribtion_quantity_edit.dart';
import 'package:zapitly_store_at_door/features/home/screens/upcoming_subscribe_model.dart';
import 'package:zapitly_store_at_door/features/home/screens/user_all_subscrition_models.dart';
import 'package:zapitly_store_at_door/helper/auth_helper.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:http/http.dart' as http;

class UserSubscriptions extends StatefulWidget {
  final String? latitude;
  final String? longitude;
  final String? zoneid;
  final String? token;
  final int? initialTabIndex;

  UserSubscriptions({
    super.key,
    this.longitude,
    this.latitude,
    this.zoneid,
    this.token,
    this.initialTabIndex,
  });

  @override
  State<UserSubscriptions> createState() => _UserSubscriptionsState();
}

class _UserSubscriptionsState extends State<UserSubscriptions>
    with SingleTickerProviderStateMixin {
  var _tabController;
  SharedPreferences? sharedPreferences;
  List<Userallsubscription>? subslist;

  void subscriptionlist(
      {var latitude, var longitude, var zoneid, var token}) async {
    try {
      var headers = {
        'Accept': 'application/json',
        'Content-Type':
            'application/json', // Ensure the server interprets the body as JSON
        'Authorization': 'Bearer ${token}',

        "zoneId": "[${zoneid}]",
        "latitude": latitude.toString(),
        "longitude": longitude.toString(),
      };
      log("the headers ${headers}");
      var response = await http.get(
          Uri.parse("${AppConstants.baseUrl}${AppConstants.subscriptions}"),
          headers: headers);
      if (response.statusCode == 200) {
        log("the response ${jsonDecode(response.body)}");

        subslist =
            userallsubscriptionFromJson(jsonDecode(jsonEncode(response.body)));
        setState(() {});
      } else {
        log("the response ${jsonDecode(response.body)}");
        setState(() {});
      }
    } catch (e) {
      log("the error ${e}");
      setState(() {});
    }
  }

  void itemallsubscribtiondelete(
      {var subscriptionid, var index, var token}) async {
    try {
      setState(() {
        loadingss = true;
      });

      // var body = jsonEncode({
      //   "cart_id": subscriptionid.toString(),
      // });

      var headers = {
        'Accept': 'application/json',
        'Content-Type':
            'application/json', // Ensure the server interprets the body as JSON
        'Authorization': 'Bearer $token',
        // 'zoneId': '[$zoneid]',
        // 'latitude': latitude.toString(),
        // 'longitude': longitude.toString(),
      };

      // log("Headers for request $body: $headers  ->>>>>>>${{
      //   AppConstants.baseUrl
      // }}>>${AppConstants.subscriptioneditquantity}");

      var response = await http.delete(
          Uri.parse(
            "${AppConstants.baseUrl}/api/v1/customer/subscriptions/${subscriptionid}",
          ),
          headers: headers);
      log("->>>>>>>>>>>>>>>>>>>>>>>${response.statusCode}  ${subscriptionid} ");
      if (response.statusCode == 200) {
        log("Response: ${jsonDecode(response.body)}");
        var message = jsonDecode(response.body);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${message['message']}'),
            duration: Duration(seconds: 1),
            backgroundColor: Colors.green,
            action: SnackBarAction(
              label: '',
              onPressed: () {
                // Some code to undo the change.
              },
            ),
          ),
        );
        subscriptionlist(
            latitude: widget.latitude,
            longitude: widget.latitude,
            token: tokenss,
            zoneid: widget.zoneid);
        // Navigator.pop(context);
        setState(() {
          loadingss = false;
          upcomingsubscription?.removeAt(index);
        });
      } else {
        var message = jsonDecode(response.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${message['errors'][0]['message']}'),
            duration: Duration(seconds: 1),
            backgroundColor: Colors.red,
            action: SnackBarAction(
              label: '',
              onPressed: () {
                // Some code to undo the change.
              },
            ),
          ),
        );
        log("Error response: ${jsonDecode(response.body)}");
        setState(() {
          loadingss = false;
        });
      }
    } catch (e) {
      // var message = jsonDecode(response.body);
      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(
      //     content: Text('$e'),
      //     duration: Duration(seconds: 1),
      //     action: SnackBarAction(
      //       label: '',
      //       onPressed: () {
      //         // Some code to undo the change.
      //       },
      //     ),
      //   ),
      // );
      log("Error: $e");
      setState(() {
        loadingss = false;
      });
    }
  }

  void itemdeletequanity({
    var latitude,
    var longitude,
    var zoneid,
    var token,
    var index,
    var subscriptionid,
  }) async {
    try {
      setState(() {
        loadingss = true;
      });

      var body = jsonEncode({
        "cart_id": subscriptionid.toString(),
      });

      var headers = {
        'Accept': 'application/json',
        'Content-Type':
            'application/json', // Ensure the server interprets the body as JSON
        'Authorization': 'Bearer $token',
        'zoneId': '[$zoneid]',
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
      };

      log("Headers for request $body: $headers  ->>>>>>>${{
        AppConstants.baseUrl
      }}>>${AppConstants.subscriptioneditquantity}");

      var response = await http.delete(
        Uri.parse("${AppConstants.baseUrl}${AppConstants.deleteitemtommorrow}"),
        headers: headers,
        body: body,
      );

      if (response.statusCode == 200) {
        log("Response: ${jsonDecode(response.body)}");
        var message = jsonDecode(response.body);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${message['message']}'),
            duration: Duration(seconds: 1),
            backgroundColor: Colors.green,
            action: SnackBarAction(
              label: '',
              onPressed: () {
                // Some code to undo the change.
              },
            ),
          ),
        );
        // Navigator.pop(context);
        setState(() {
          loadingss = false;
          upcomingsubscription?.removeAt(index);
        });
      } else {
        var message = jsonDecode(response.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${message['errors'][0]['message']}'),
            duration: Duration(seconds: 1),
            backgroundColor: Colors.red,
            action: SnackBarAction(
              label: '',
              onPressed: () {
                // Some code to undo the change.
              },
            ),
          ),
        );
        log("Error response: ${jsonDecode(response.body)}");
        setState(() {
          loadingss = false;
        });
      }
    } catch (e) {
      // var message = jsonDecode(response.body);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$e'),
          duration: Duration(seconds: 1),
          action: SnackBarAction(
            label: '',
            onPressed: () {
              // Some code to undo the change.
            },
          ),
        ),
      );
      log("Error: $e");
      setState(() {
        loadingss = false;
      });
    }
  }

  SharedPreferences? prefs;
  SharedPreferences? pre;

  var zoness;
  Future<Map<String, String?>> fetchFullLocation() async {
    // Get the SharedPreferences instance
    prefs = await SharedPreferences.getInstance();

    // Retrieve the values stored in SharedPreferences
    String? id = prefs?.getString('id');
    String? name = prefs?.getString('name');
    String? latitude = prefs?.getString('latitude');
    String? zoneid = prefs?.getString('zoneid');
    String? token = prefs?.getString('token');
    zoness = prefs?.getString('zoneid');
    String? country = prefs?.getString('country');
    String? state = prefs?.getString('state');
    String? city = prefs?.getString('city');
    String? pincode = prefs?.getString('pincode');
    String? address = prefs?.getString('address');
    String? createdat = prefs?.getString('createdat');
    String? updatedAt = prefs?.getString('updatedAt');
    String? distance = prefs?.getString('distance');
    log(" %%%%% iddddddddddd ${id} ${name} ${latitude} ${zoneid}");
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
      'token': token
    };
  }

  var token;
  var idz;
  var namez;
  var latitude;
  var longitude;
  var notres = false;
  var store;
  var origzones;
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
    origzones = prefs.getString("zoneid");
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

  List<UpcomingsubsciptionModel>? upcomingsubscription;
  void upcomingsubscriptionlist(
      {var latitude, var longitude, var zoneid, var token}) async {
    try {
      var headers = {
        'Accept': 'application/json',
        'Content-Type':
            'application/json', // Ensure the server interprets the body as JSON
        'Authorization': 'Bearer ${token}',

        "zoneId": "[${zoneid}]",
        "latitude": latitude.toString(),
        "longitude": longitude.toString(),
      };
      log("the headers ${headers}");
      var response = await http.get(
          Uri.parse("${AppConstants.baseUrl}${AppConstants.subscriptioncart}"),
          headers: headers);
      if (response.statusCode == 200) {
        log("the response ${jsonDecode(response.body)}");

        upcomingsubscription = upcomingsubsciptionModelFromJson(
            jsonDecode(jsonEncode(response.body)));
        setState(() {});
      } else {
        log("the response ${jsonDecode(response.body)}");
        setState(() {});
      }
    } catch (e) {
      log("the error ${e}");
      setState(() {});
    }
  }

  String capitalize(String input) {
    if (input.isEmpty) return input;
    return input[0].toUpperCase() + input.substring(1);
  }

  var tokenss;
  void system() async {
    SharedPreferences sharedPreferences = await Get.find<SharedPreferences>();

    tokenss = await sharedPreferences.getString(AppConstants.token);
    subscriptionlist(
        latitude: widget.latitude,
        longitude: widget.latitude,
        token: tokenss,
        zoneid: widget.zoneid);
    upcomingsubscriptionlist(
        latitude: widget.latitude,
        longitude: widget.latitude,
        token: tokenss,
        zoneid: widget.zoneid);
  }

  @override
  void initState() {
    super.initState();
    system();
    log("Rao sabh  ${tokenss}");
    _tabController = TabController(length: 2, vsync: this);
  }

  Userallsubscriptiondetails? subslistdetails;
  var loadingss = false;
  void changestatus({
    var latitude,
    var longitude,
    var zoneid,
    var id,
    var token,
    var subscriptionid,
    var status,
  }) async {
    try {
      setState(() {
        loadingss = true;
      });

      var body = jsonEncode({
        "subscription_id": subscriptionid.toString(),
        "status": status.toString()
      });

      var headers = {
        'Accept': 'application/json',
        'Content-Type':
            'application/json', // Ensure the server interprets the body as JSON
        'Authorization': 'Bearer $token',
        'zoneId': '[$zoneid]',
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
      };

      log("Headers for request $body: $headers  ->>>>>>>${{
        AppConstants.baseUrl
      }}>>${AppConstants.subscriptionupdatetstatus}");

      var response = await http.post(
        Uri.parse(
            "${AppConstants.baseUrl}${AppConstants.subscriptionupdatetstatus}"),
        headers: headers,
        body: body,
      );

      if (response.statusCode == 200) {
        log("Response: ${jsonDecode(response.body)}");
        var message = jsonDecode(response.body);
        subscriptionlist(
            latitude: widget.latitude,
            longitude: widget.latitude,
            token: tokenss,
            zoneid: widget.zoneid);
        subscriptionlistdetails(
            latitude: widget.latitude,
            longitude: widget.longitude,
            token: tokenss,
            zoneid: widget.zoneid,
            id: id);

        setState(() {
          loadingss = false;
        });
      } else {
        var message = jsonDecode(response.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${message['message']}'),
            duration: Duration(seconds: 1),
            backgroundColor: Colors.red,
            action: SnackBarAction(
              label: '',
              onPressed: () {
                // Some code to undo the change.
              },
            ),
          ),
        );
        log("Error response: ${jsonDecode(response.body)}");
        setState(() {
          loadingss = false;
        });
      }
    } catch (e) {
      // var message = jsonDecode(response.body);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$e'),
          duration: Duration(seconds: 1),
          action: SnackBarAction(
            label: '',
            onPressed: () {
              // Some code to undo the change.
            },
          ),
        ),
      );
      log("Error: $e");
      setState(() {
        loadingss = false;
      });
    }
  }

  void subscriptionlistdetails(
      {var latitude,
      var longitude,
      var zoneid,
      var token,
      var id,
      var slottime}) async {
    try {
      setState(() {
        loadingss = true;
      });
      var headers = {
        'Accept': 'application/json',
        'Content-Type':
            'application/json', // Ensure the server interprets the body as JSON
        'Authorization': 'Bearer ${tokenss}',

        "zoneId": "[${zoneid}]",
        "latitude": latitude.toString(),
        "longitude": longitude.toString(),
      };
      log("the headers wwww $id ${headers} ${{AppConstants.subscriptions}}");
      var response = await http.get(
          Uri.parse(
              "${AppConstants.baseUrl}${AppConstants.subscriptions}/${id}"),
          headers: headers);
      if (response.statusCode == 200) {
        log("the response ${jsonDecode(response.body)}");

        subslistdetails = userallsubscriptiondetailsFromJson(
            jsonDecode(jsonEncode(response.body)));
        ResponsiveHelper.isDesktop(context)
            ? _showDialogBox(context, slottime)
            : _showBottomSheet(context, slottime);

        setState(() {
          loadingss = false;
        });
      } else {
        setState(() {
          loadingss = false;
        });
        log("the response ${jsonDecode(response.body)}");
        setState(() {});
      }
    } catch (e) {
      log("the error ${e}");
      setState(() {
        setState(() {
          loadingss = true;
        });
      });
    }
  }

  String formatDate(String inputDate) {
    DateTime dateTime = DateTime.parse(inputDate);
    String day = dateTime.day.toString().padLeft(2, '0');
    String month = dateTime.month.toString().padLeft(2, '0');
    String year = dateTime.year.toString().substring(0); // last 2 digits

    return "$day/$month/$year";
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showBottomSheet(BuildContext context, var slottime) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          height: 315,
          padding: const EdgeInsets.all(0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    CachedNetworkImage(
                      imageUrl: subslistdetails?.item?.imageFullUrl ?? "",
                      height: 100,
                      width: 120,
                      fit: BoxFit.fill,
                      placeholder: (context, url) =>
                          const Center(child: CircularProgressIndicator()),
                      errorWidget: (context, url, error) =>
                          const Icon(Icons.error),
                    ),
                    const SizedBox(
                      width: 20,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            subslistdetails?.item?.name ?? "",
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w500),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            subslistdetails?.frequency.toString() == 'daily'
                                ? "Daily"
                                : subslistdetails?.frequency.toString() ==
                                        'weekly'
                                    ? "Weekly"
                                    : "Monthly",
                            style: const TextStyle(
                              color: Colors.orange,
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Row(
                            children: [
                              Container(
                                height: 20,
                                width: 20,
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: subslistdetails?.status == 'active'
                                        ? Colors.green
                                        : Colors.red),
                              ),
                              const SizedBox(
                                width: 10,
                              ),
                              Text(
                                subslistdetails?.status.toString() == 'active'
                                    ? 'Active'
                                    : subslistdetails?.status.toString() ==
                                            'canceled'
                                        ? 'Canceled'
                                        : 'Paused',
                                style: const TextStyle(
                                    color: Colors.black, fontSize: 18),
                              ),
                            ],
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),
              // const SizedBox(height: 20),
              Container(
                color: Colors.grey.shade200,
                width: double.infinity,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Plan Type",
                                style: TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black),
                              ),
                              Text(
                                subslistdetails?.frequency.toString() == 'daily'
                                    ? "Daily"
                                    : subslistdetails?.frequency.toString() ==
                                            'weekly'
                                        ? "Weekly"
                                        : "Monthly",
                                style: const TextStyle(
                                  color: Colors.orange,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Start Date & Time",
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black),
                              ),
                              Text(
                                "${formatDate(subslistdetails?.startDate.toString().split(" ")[0] ?? "")} ${slottime}",
                                style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 18,
                                    fontWeight: FontWeight.normal),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Row(
                        children: [
                          const Align(
                            alignment: Alignment.topLeft,
                            child: Text(
                              "Day(s)",
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 18,
                              ),
                            ),
                          ),
                          const SizedBox(
                            width: 10,
                          ),
                          subslistdetails?.frequency.toString() == 'daily'
                              ? Container(
                                  width: 40,
                                  color: Colors.white,
                                  child: const Padding(
                                    padding: EdgeInsets.all(4.0),
                                    child: Text(
                                      "All",
                                      style: TextStyle(fontSize: 18),
                                    ),
                                  ),
                                )
                              : SizedBox(
                                  height: 30,
                                  child: ListView.builder(
                                    physics: BouncingScrollPhysics(),
                                    shrinkWrap: true,
                                    scrollDirection: Axis.horizontal,
                                    itemCount:
                                        subslistdetails?.details?.length ?? 0,
                                    itemBuilder: (context, index) {
                                      var alldaysday = "";
                                      if (subslistdetails
                                              ?.details?[index].day ==
                                          "0") {
                                        alldaysday = "Sun";
                                      } else if (subslistdetails
                                              ?.details?[index].day ==
                                          "1") {
                                        alldaysday = "Mon";
                                      } else if (subslistdetails
                                              ?.details?[index].day ==
                                          "2") {
                                        alldaysday = "Tue";
                                      } else if (subslistdetails
                                              ?.details?[index].day ==
                                          "3") {
                                        alldaysday = "Wed";
                                      } else if (subslistdetails
                                              ?.details?[index].day ==
                                          "4") {
                                        alldaysday = "Thu";
                                      } else if (subslistdetails
                                              ?.details?[index].day ==
                                          "5") {
                                        alldaysday = "Fri";
                                      } else if (subslistdetails
                                              ?.details?[index].day ==
                                          "6") {
                                        alldaysday = "Sat";
                                      } else if (subslistdetails?.frequency
                                              .toString() ==
                                          'monthly') {
                                        alldaysday = subslistdetails
                                            ?.details?[index].date;
                                      }
                                      log("the alldaysday is the ${alldaysday}");

                                      return Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 2.0),
                                        child: Container(
                                          width: 38,
                                          decoration: const BoxDecoration(
                                            color: Colors.white,
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.all(4.0),
                                            child: Center(
                                              child: Text(
                                                alldaysday,
                                                style: const TextStyle(
                                                    fontSize: 16,
                                                    color: Colors.black),
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                )
                        ],
                      ),
                      Align(
                        alignment: Alignment.topLeft,
                        child: Container(
                          color: Colors.grey,
                          height: 2,
                          width: 50,
                        ),
                      ),
                      Row(
                        children: [
                          const Align(
                            alignment: Alignment.topLeft,
                            child: Text(
                              "Qty.",
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 18,
                              ),
                            ),
                          ),
                          const SizedBox(
                            width: 30,
                          ),
                          subslistdetails?.frequency == 'daily'
                              ? Container(
                                  width: 40,
                                  color: Colors.white,
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Text(
                                      subslistdetails?.details?[0].quantity
                                              .toString() ??
                                          "",
                                      style: const TextStyle(fontSize: 18),
                                    ),
                                  ),
                                )
                              : SizedBox(
                                  height: 30,
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children: List.generate(
                                        subslistdetails?.details?.length ?? 0,
                                        (index) {
                                          var alldaysday = "";
                                          switch (subslistdetails
                                              ?.details?[index].day) {
                                            case "0":
                                              alldaysday = "Sun";
                                              break;
                                            case "1":
                                              alldaysday = "Mon";
                                              break;
                                            case "2":
                                              alldaysday = "Tue";
                                              break;
                                            case "3":
                                              alldaysday = "Wed";
                                              break;
                                            case "4":
                                              alldaysday = "Thu";
                                              break;
                                            case "5":
                                              alldaysday = "Fri";
                                              break;
                                            case "6":
                                              alldaysday = "Sat";
                                              break;
                                            default:
                                              alldaysday = "All";
                                          }

                                          log("the alldaysday is the $alldaysday");

                                          return Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 2.0),
                                            child: Container(
                                              width: 38,
                                              decoration: const BoxDecoration(
                                                color: Colors.white,
                                              ),
                                              child: Center(
                                                child: Text(
                                                  subslistdetails
                                                          ?.details?[index]
                                                          .quantity
                                                          .toString() ??
                                                      "",
                                                  style: const TextStyle(
                                                    fontSize: 16,
                                                    color: Colors.black,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                )
                        ],
                      ),
                    ],
                  ),
                ),
              )
            ],
          ),
        );
      },
    );
  }

  void _showDialogBox(BuildContext context, var slottime) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          contentPadding: EdgeInsets.zero, // Extra spacing hataane ke liye
          content: Container(
            width: MediaQuery.of(context).size.width * 0.5, // Responsive width
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      CachedNetworkImage(
                        imageUrl: subslistdetails?.item?.imageFullUrl ?? "",
                        height: 100,
                        width: 120,
                        fit: BoxFit.fill,
                        placeholder: (context, url) =>
                            const Center(child: CircularProgressIndicator()),
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.error),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              subslistdetails?.item?.name ?? "",
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w500),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              subslistdetails?.frequency.toString() == 'daily'
                                  ? "Daily"
                                  : subslistdetails?.frequency.toString() ==
                                          'weekly'
                                      ? "Weekly"
                                      : "Monthly",
                              style: const TextStyle(
                                color: Colors.orange,
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Row(
                              children: [
                                Container(
                                  height: 20,
                                  width: 20,
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      color: subslistdetails?.status == 'active'
                                          ? Colors.green
                                          : Colors.red),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  subslistdetails?.status.toString() == 'active'
                                      ? 'Active'
                                      : subslistdetails?.status.toString() ==
                                              'canceled'
                                          ? 'Canceled'
                                          : 'Paused',
                                  style: const TextStyle(
                                      color: Colors.black, fontSize: 18),
                                ),
                              ],
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
                Container(
                  color: Colors.grey.shade200,
                  width: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16.0, vertical: 8),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Plan Type",
                                  style: TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black),
                                ),
                                Text(
                                  subslistdetails?.frequency.toString() ==
                                          'daily'
                                      ? "Daily"
                                      : subslistdetails?.frequency.toString() ==
                                              'weekly'
                                          ? "Weekly"
                                          : "Monthly",
                                  style: const TextStyle(
                                    color: Colors.orange,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Start Date & Time",
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black),
                                ),
                                Text(
                                  "${formatDate(subslistdetails?.startDate.toString().split(" ")[0] ?? "")} ${slottime}",
                                  style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 18,
                                      fontWeight: FontWeight.normal),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Text("Day(s)",
                                style: TextStyle(
                                    color: Colors.grey, fontSize: 18)),
                            const SizedBox(width: 10),
                            subslistdetails?.frequency.toString() == 'daily'
                                ? Container(
                                    width: 40,
                                    color: Colors.white,
                                    child: const Padding(
                                      padding: EdgeInsets.all(4.0),
                                      child: Text("All",
                                          style: TextStyle(fontSize: 18)),
                                    ),
                                  )
                                : SizedBox(
                                    height: 30,
                                    child: ListView.builder(
                                      physics: BouncingScrollPhysics(),
                                      shrinkWrap: true,
                                      scrollDirection: Axis.horizontal,
                                      itemCount:
                                          subslistdetails?.details?.length ?? 0,
                                      itemBuilder: (context, index) {
                                        var alldaysday = [
                                          "Sun",
                                          "Mon",
                                          "Tue",
                                          "Wed",
                                          "Thu",
                                          "Fri",
                                          "Sat"
                                        ];
                                        String day = subslistdetails
                                                ?.details?[index].day ??
                                            "";
                                        String displayDay =
                                            alldaysday[int.tryParse(day) ?? 0];
                                        return Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 2.0),
                                          child: Container(
                                            width: 38,
                                            color: Colors.white,
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.all(4.0),
                                              child: Center(
                                                child: Text(
                                                  displayDay,
                                                  style: const TextStyle(
                                                      fontSize: 16,
                                                      color: Colors.black),
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  )
                          ],
                        ),
                        Align(
                          alignment: Alignment.topLeft,
                          child: Container(
                            color: Colors.grey,
                            height: 2,
                            width: 50,
                          ),
                        ),
                        Row(
                          children: [
                            const Text("Qty.",
                                style: TextStyle(
                                    color: Colors.grey, fontSize: 18)),
                            const SizedBox(width: 30),
                            subslistdetails?.frequency == 'daily'
                                ? Container(
                                    width: 40,
                                    color: Colors.white,
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                        subslistdetails?.details?[0].quantity
                                                .toString() ??
                                            "",
                                        style: const TextStyle(fontSize: 18),
                                      ),
                                    ),
                                  )
                                : Row(
                                    children: List.generate(
                                      subslistdetails?.details?.length ?? 0,
                                      (index) {
                                        return Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 2.0),
                                          child: Container(
                                            width: 38,
                                            color: Colors.white,
                                            child: Center(
                                              child: Text(
                                                subslistdetails?.details?[index]
                                                        .quantity
                                                        .toString() ??
                                                    "",
                                                style: const TextStyle(
                                                    fontSize: 16,
                                                    color: Colors.black),
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  )
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Close", style: TextStyle(fontSize: 18)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: widget.initialTabIndex ?? 1, // Set initial tab index here

      child: Scaffold(
        appBar: AppBar(
          title: const Text("Subscription"),
          automaticallyImplyLeading: true,
          bottom: const TabBar(
            tabs: [
              Tab(text: 'All Subscription'),
              Tab(text: 'Tomorrow'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            subslist == null
                ? const Center(child: CircularProgressIndicator())
                : subslist?.length == 0
                    ? const SizedBox(
                        child: Center(
                            child: Text(
                          "No subscription taken by you",
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w500),
                        )),
                      )
                    : SafeArea(
                        child: Stack(
                          children: [
                            ListView.builder(
                              itemCount: subslist?.length ?? 0,
                              itemBuilder: (context, index) {
                                return InkWell(
                                  onTap: () {
                                    subscriptionlistdetails(
                                        latitude: widget.latitude,
                                        longitude: widget.longitude,
                                        token: tokenss,
                                        zoneid: widget.zoneid,
                                        id: subslist?[index].id.toString(),
                                        slottime:
                                            subslist?[index].slottime ?? "");
                                  },
                                  child: Card(
                                    child: Column(
                                      children: [
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Padding(
                                              padding:
                                                  const EdgeInsets.all(4.0),
                                              child: CachedNetworkImage(
                                                imageUrl: subslist?[index]
                                                        .item
                                                        ?.imageFullUrl ??
                                                    "",
                                                height: 90,
                                                width: 100,
                                                placeholder: (context, url) =>
                                                    const Center(
                                                  child:
                                                      CircularProgressIndicator(),
                                                ),
                                                errorWidget:
                                                    (context, url, error) =>
                                                        const Icon(Icons.error),
                                              ),
                                            ),
                                            const SizedBox(width: 15),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    "${subslist?[index].item?.name}",
                                                    style: const TextStyle(
                                                      fontSize: 18,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                    maxLines: 3,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                  Text(
                                                    subslist?[index]
                                                                .frequency
                                                                .toString() ==
                                                            'daily'
                                                        ? "Daily"
                                                        : subslist?[index]
                                                                    .frequency
                                                                    .toString() ==
                                                                'weekly'
                                                            ? "Weekly"
                                                            : "Monthly",
                                                    style: const TextStyle(
                                                      color: Colors.orange,
                                                      fontSize: 18,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                  Text(
                                                    "Price : ${subslist?[index].item?.price}",
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.normal,
                                                      color: Colors.black,
                                                      fontSize: 17,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.fromLTRB(
                                                      8.0, 0, 8, 8),
                                              child: InkWell(
                                                onTap: () {},
                                                child: Column(
                                                  children: [
                                                    InkWell(
                                                      onTap: () {
                                                        if (subslist?[index]
                                                                .status ==
                                                            'canceled') {
                                                          ScaffoldMessenger.of(
                                                                  context)
                                                              .showSnackBar(
                                                            SnackBar(
                                                              content: const Text(
                                                                  'You Cannot Update the cancel status'),
                                                              duration:
                                                                  const Duration(
                                                                      seconds:
                                                                          1),
                                                              backgroundColor:
                                                                  Colors.red,
                                                              action:
                                                                  SnackBarAction(
                                                                label: '',
                                                                onPressed: () {
                                                                  // Some code to undo the change.
                                                                },
                                                              ),
                                                            ),
                                                          );
                                                        } else {
                                                          changestatus(
                                                            subscriptionid:
                                                                subslist?[index]
                                                                    .id,
                                                            status: subslist?[
                                                                            index]
                                                                        .status ==
                                                                    'active'
                                                                ? 'paused'
                                                                : 'active',
                                                            id: subslist?[index]
                                                                .id,
                                                            latitude:
                                                                widget.latitude,
                                                            longitude: widget
                                                                .longitude,
                                                            token: tokenss,
                                                            zoneid:
                                                                widget.zoneid,
                                                          );
                                                        }
                                                      },
                                                      child: Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .only(top: 8.0),
                                                        child: subslist?[index]
                                                                    .status ==
                                                                'active'
                                                            ? Column(
                                                                children: [
                                                                  Container(
                                                                    decoration:
                                                                        BoxDecoration(
                                                                      color: Colors
                                                                          .green,
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              10),
                                                                    ),
                                                                    height: 20,
                                                                    width: 20,
                                                                  ),
                                                                  const Text(
                                                                      "Active"),
                                                                ],
                                                              )
                                                            : subslist?[index]
                                                                        .status ==
                                                                    'canceled'
                                                                ? Column(
                                                                    children: [
                                                                      Container(
                                                                        decoration:
                                                                            BoxDecoration(
                                                                          color:
                                                                              Colors.red,
                                                                          borderRadius:
                                                                              BorderRadius.circular(10),
                                                                        ),
                                                                        height:
                                                                            20,
                                                                        width:
                                                                            20,
                                                                      ),
                                                                      const Text(
                                                                          "Canceled"),
                                                                    ],
                                                                  )
                                                                : Column(
                                                                    children: [
                                                                      Container(
                                                                        decoration:
                                                                            BoxDecoration(
                                                                          color:
                                                                              Colors.red,
                                                                          borderRadius:
                                                                              BorderRadius.circular(10),
                                                                        ),
                                                                        height:
                                                                            20,
                                                                        width:
                                                                            20,
                                                                      ),
                                                                      const Text(
                                                                          "Pause"),
                                                                    ],
                                                                  ),
                                                      ),
                                                    ),
                                                    ResponsiveHelper.isDesktop(
                                                            context)
                                                        ? const SizedBox(
                                                            height: 40)
                                                        : const SizedBox(
                                                            height: 20),
                                                    InkWell(
                                                      onTap: () {
                                                        itemallsubscribtiondelete(
                                                          index: index,
                                                          token: tokenss,
                                                          subscriptionid:
                                                              subslist?[index]
                                                                  .id,
                                                        );
                                                      },
                                                      child: const Icon(
                                                        Icons.delete,
                                                        color: Colors.red,
                                                        size: 30,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        // Container(
                                        //   height: 0.5,
                                        //   width: double.infinity,
                                        //   color: Colors.grey,
                                        // ),
                                        subslist?[index].status == 'canceled'
                                            ? SizedBox()
                                            : Padding(
                                                padding: EdgeInsets.all(8.0),
                                                child: InkWell(
                                                  onTap: () {
                                                    changestatus(
                                                      subscriptionid:
                                                          subslist?[index].id,
                                                      status: 'canceled',
                                                      id: subslist?[index].id,
                                                      latitude: widget.latitude,
                                                      longitude:
                                                          widget.longitude,
                                                      token: tokenss,
                                                      zoneid: widget.zoneid,
                                                    );
                                                  },
                                                  child: const Row(
                                                    children: [
                                                      Text(
                                                        "Click here For",
                                                        style: TextStyle(
                                                            color:
                                                                Colors.black),
                                                      ),
                                                      Text(
                                                        "  Cancel ",
                                                        style: TextStyle(
                                                            color: Colors.red,
                                                            fontSize: 15,
                                                            fontWeight:
                                                                FontWeight
                                                                    .w500),
                                                      ),
                                                      Text(
                                                        "the item",
                                                        style: TextStyle(
                                                            color:
                                                                Colors.black),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              )
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                            loadingss == true
                                ? Container(
                                    color:
                                        Colors.grey.shade300.withOpacity(0.5),
                                    child: Center(
                                      child: Container(
                                        color: Colors.white,
                                        height: 60,
                                        width: 60,
                                        child: const Padding(
                                          padding: EdgeInsets.all(8.0),
                                          child: Center(
                                            child: CircularProgressIndicator(),
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                : const SizedBox(),
                          ],
                        ),
                      ),
            SafeArea(
              child: subslist == null
                  ? const Center(child: CircularProgressIndicator())
                  : upcomingsubscription?.length == 0
                      ? const SizedBox(
                          child: Center(
                              child: Text(
                            "No Upcoming Orders for you",
                            style: TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w500),
                          )),
                        )
                      : SafeArea(
                          child: Stack(
                          children: [
                            ListView.builder(
                                // reverse: true,
                                itemCount: upcomingsubscription?.length ?? 0,
                                itemBuilder: (context, index) {
                                  return InkWell(
                                    onTap: () {},
                                    child: Card(
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.all(4.0),
                                            child: CachedNetworkImage(
                                              imageUrl:
                                                  upcomingsubscription?[index]
                                                          .item
                                                          ?.imageFullUrl ??
                                                      "",
                                              height: 90,
                                              width: 100,
                                              placeholder: (context, url) =>
                                                  const Center(
                                                child:
                                                    CircularProgressIndicator(),
                                              ),
                                              errorWidget:
                                                  (context, url, error) =>
                                                      const Icon(Icons.error),
                                            ),
                                          ),
                                          const SizedBox(
                                              width:
                                                  15), // Add some spacing between image and text
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              children: [
                                                Text(
                                                  "${upcomingsubscription?[index].item?.name}",
                                                  style: const TextStyle(
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                  maxLines:
                                                      3, // Allows wrapping to next line if needed
                                                  overflow: TextOverflow
                                                      .ellipsis, // Adds an ellipsis if text overflows
                                                ),
                                                Text(
                                                  "Quantity : ${upcomingsubscription?[index].quantity}",
                                                  style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.normal,
                                                    color: Colors.orange,
                                                    fontSize: 17,
                                                  ),
                                                ),
                                                Text(
                                                  "Price : ${upcomingsubscription?[index].item?.price}",
                                                  style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.normal,
                                                    color: Colors.black,
                                                    fontSize: 17,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.fromLTRB(
                                                0, 0, 8, 0),
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                InkWell(
                                                    onTap: () {
                                                      Navigator.push(
                                                          context,
                                                          MaterialPageRoute(
                                                              builder: (context) =>
                                                                  Updatequanityitemui(
                                                                    itemid: upcomingsubscription?[
                                                                            index]
                                                                        .id
                                                                        .toString(),
                                                                    Zoneid: widget
                                                                        .zoneid
                                                                        .toString(),
                                                                    latitude: widget
                                                                        .latitude
                                                                        .toString(),
                                                                    longitude:
                                                                        widget
                                                                            .longitude,
                                                                    token:
                                                                        tokenss,
                                                                    image: upcomingsubscription?[index]
                                                                            .item
                                                                            ?.imageFullUrl ??
                                                                        "",
                                                                    name: upcomingsubscription?[
                                                                            index]
                                                                        .item
                                                                        ?.name,
                                                                    price: upcomingsubscription?[
                                                                            index]
                                                                        .item
                                                                        ?.price
                                                                        .toString(),
                                                                    quantity: upcomingsubscription?[
                                                                            index]
                                                                        .quantity
                                                                        .toString(),
                                                                  )));
                                                    },
                                                    child: const Column(
                                                      children: [
                                                        Icon(
                                                          Icons.edit,
                                                          color: Colors.blue,
                                                        ),
                                                        Text(
                                                          "Edit",
                                                          style: TextStyle(
                                                              color:
                                                                  Colors.blue),
                                                        )
                                                      ],
                                                    )),
                                                const SizedBox(
                                                  height: 10,
                                                ),
                                                InkWell(
                                                  onTap: () {
                                                    itemdeletequanity(
                                                        latitude: widget
                                                            .latitude
                                                            .toString(),
                                                        longitude: widget
                                                            .longitude
                                                            .toString(),
                                                        token:
                                                            tokenss.toString(),
                                                        zoneid: widget.zoneid,
                                                        index: index,
                                                        subscriptionid:
                                                            upcomingsubscription?[
                                                                    index]
                                                                .id
                                                                .toString());
                                                  },
                                                  child: const Column(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Icon(
                                                        Icons.delete,
                                                        color: Colors.red,
                                                      ),
                                                      Text(
                                                        "Delete",
                                                        style: TextStyle(
                                                            color: Colors.red),
                                                      )
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                            loadingss == true
                                ? Container(
                                    color:
                                        Colors.grey.shade300.withOpacity(0.5),
                                    child: Center(
                                      child: Container(
                                        color: Colors.white,
                                        height: 60,
                                        width: 60,
                                        child: const Padding(
                                          padding: EdgeInsets.all(8.0),
                                          child: Center(
                                            child: CircularProgressIndicator(),
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                : const SizedBox()
                          ],
                        )),
            )
          ],
        ),
      ),
    );
  }
}
