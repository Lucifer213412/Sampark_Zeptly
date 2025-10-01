import 'dart:convert';
import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:zapitly_store_at_door/common/controllers/theme_controller.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_button.dart';
import 'package:zapitly_store_at_door/features/home/screens/upcoming_subscribe_model.dart';
import 'package:zapitly_store_at_door/features/home/screens/user_subscription.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:http/http.dart' as http;
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/util/styles.dart';

class Updatequanityitemui extends StatefulWidget {
  final String? image;
  final String? name;
  final String? price;
  final String? itemid;
  final String? quantity;
  final String? latitude;
  final String? longitude;
  final String? Zoneid;
  final String? token;
  const Updatequanityitemui(
      {super.key,
      this.image,
      this.price,
      this.name,
      this.itemid,
      this.quantity,
      this.longitude,
      this.latitude,
      this.Zoneid,
      this.token});

  @override
  State<Updatequanityitemui> createState() => _UpdatequanityitemuiState();
}

class _UpdatequanityitemuiState extends State<Updatequanityitemui> {
  var quan;
  var loadingss = false;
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
                Text("Congratulations your Quanity has been Updated"),
                SizedBox(
                  height: 20,
                ),
                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pop(context);

                    Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (context) => UserSubscriptions(
                                  // itemid: widget.itemid.toString(),
                                  // Zoneid: widget.Zoneid.toString(),
                                  latitude: widget.latitude.toString(),
                                  longitude: widget.longitude.toString(),
                                  token: widget.token.toString(),
                                  initialTabIndex: 1,
                                  zoneid: widget.Zoneid,
                                  // image: widget.image ?? "",
                                  // name: widget.name.toString(),
                                  // price: widget.price.toString(),
                                  // quantity: quan.toString(),
                                )));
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
      log("the headers ${headers}  ${AppConstants.subscriptioncart}");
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

  void updatequanity({
    var latitude,
    var longitude,
    var zoneid,
    var token,
    var subscriptionid,
    var quantity,
  }) async {
    try {
      setState(() {
        loadingss = true;
      });

      var body = jsonEncode({
        "cart_id": subscriptionid.toString(),
        "quantity": quantity.toString()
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

      var response = await http.post(
        Uri.parse(
            "${AppConstants.baseUrl}${AppConstants.subscriptioneditquantity}"),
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
        showCustomDialog(context);
        upcomingsubscriptionlist(
            latitude: widget.latitude,
            longitude: widget.latitude,
            token: widget.token,
            zoneid: widget.Zoneid);
        // Navigator.pop(context);
        setState(() {
          loadingss = false;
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

  @override
  void initState() {
    super.initState();
    // Initialize data or state here
    quan = int.parse(widget.quantity ?? '0'); // For debugging purposes
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: true,
        title: const Text("Subscription"),
      ),
      body: SafeArea(
          child: Column(
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(4.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CachedNetworkImage(
                    imageUrl: widget.image ?? "",
                    height: 100,
                    width: 120,
                    fit: BoxFit.fill,
                    placeholder: (context, url) =>
                        const Center(child: CircularProgressIndicator()),
                    errorWidget: (context, url, error) =>
                        const Icon(Icons.error),
                  ),
                  SizedBox(
                    width: 10,
                  ),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${widget.name}",
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          "Quanity : ${widget.quantity}",
                          style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.normal,
                              color: Colors.orange),
                        ),
                        Text(
                          "Price : ${widget.price}",
                          style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.normal,
                              color: Colors.black),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Align(
              alignment: Alignment.topLeft,
              child: Text(
                "Edit Your Quantity",
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: Align(
              alignment: Alignment.topLeft,
              child: Row(
                children: [
                  InkWell(
                    onTap: () {
                      setState(() {
                        quan = quan + 1;
                      });
                    },
                    child: Container(
                      decoration: BoxDecoration(
                          border: Border.all(width: 1),
                          borderRadius: BorderRadius.circular(300)),
                      child: const Padding(
                        padding: EdgeInsets.fromLTRB(12, 3, 12, 3),
                        child: Text(
                          "+",
                          style: TextStyle(fontSize: 20),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 10,
                  ),
                  Text(
                    "${quan}",
                    style: TextStyle(fontSize: 20),
                  ),
                  SizedBox(
                    width: 10,
                  ),
                  InkWell(
                    onTap: () {
                      if (quan > 1) {
                        setState(() {
                          quan = quan - 1;
                        });
                      }
                    },
                    child: Container(
                      decoration: BoxDecoration(
                          border: Border.all(width: 1),
                          borderRadius: BorderRadius.circular(300)),
                      child: const Padding(
                        padding: EdgeInsets.fromLTRB(15, 0, 15, 8),
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: Text(
                            "_",
                            style: TextStyle(fontSize: 20),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Spacer(),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: InkWell(
              onTap: () {
                updatequanity(
                  latitude: widget.latitude,
                  longitude: widget.longitude,
                  subscriptionid: widget.itemid,
                  token: widget.token,
                  zoneid: widget.Zoneid,
                  quantity: "${quan}",
                );
              },
              child: Container(
                color: Colors.green,
                width: double.infinity,
                height: 50,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: loadingss
                        ? Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            "Update Quantity",
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w500),
                          ),
                  ),
                ),
              ),
            ),
          )
        ],
      )),
    );
  }
}
