import 'dart:convert';
import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:zapitly_store_at_door/features/home/screens/subscribe_item_detail_model.dart';
import 'package:zapitly_store_at_door/features/home/screens/user_all_subscrition_models.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';

class Subscriptionitemdetailsui extends StatefulWidget {
  final String? latitude;
  final String? name;
  final String? longitude;
  final String? zoneid;
  final String? id;
  final String? token;
  const Subscriptionitemdetailsui(
      {super.key,
      this.longitude,
      this.latitude,
      this.zoneid,
      this.token,
      this.name,
      this.id});

  @override
  State<Subscriptionitemdetailsui> createState() =>
      _SubscriptionitemdetailsuiState();
}

class _SubscriptionitemdetailsuiState extends State<Subscriptionitemdetailsui> {
  Userallsubscriptiondetails? subslist;
  void subscriptionlist(
      {var latitude, var longitude, var zoneid, var token, var id}) async {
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
      log("the headers ${{AppConstants.subscriptions}} $id ${headers}");
      var response = await http.get(
          Uri.parse(
              "${AppConstants.baseUrl}${AppConstants.subscriptions}/${id}"),
          headers: headers);
      if (response.statusCode == 200) {
        log("the response ${jsonDecode(response.body)}");

        subslist = userallsubscriptiondetailsFromJson(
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

  @override
  void initState() {
    super.initState();

    log("Rao sabh  ${widget.id}");
    // _tabController = TabController(length: 2, vsync: this);
    subscriptionlist(
        latitude: widget.latitude,
        id: widget.id,
        longitude: widget.latitude,
        token: widget.token,
        zoneid: widget.zoneid);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          centerTitle: true,
          automaticallyImplyLeading: true,
          title: const Text("Details"),
        ),
        body: SafeArea(
            child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 8, 10),
                child: Column(
                  children: [
                    Center(
                      child: CachedNetworkImage(
                        imageUrl: subslist?.item?.imageFullUrl ?? "",
                        height: 300,
                        width: 300,
                        placeholder: (context, url) =>
                            const CircularProgressIndicator(),
                        errorWidget: (context, url, error) => Icon(Icons.error),
                      ),
                    ),
                    SizedBox(
                      height: 20,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Align(
                          alignment: Alignment.topLeft,
                          child: Text(
                            subslist?.item?.name ?? "",
                            style: const TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w400),
                          ),
                        ),
                        Row(
                          children: [
                            const Align(
                              alignment: Alignment.topLeft,
                              child: Text(
                                "Status: ",
                                style: const TextStyle(
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            Align(
                              alignment: Alignment.topLeft,
                              child: Text(
                                subslist?.status.toString() ?? "",
                                style: const TextStyle(
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: Container(
                                height: 20,
                                decoration: BoxDecoration(
                                    color:
                                        subslist?.status.toString() == "active"
                                            ? Colors.green
                                            : Colors.red,
                                    borderRadius: BorderRadius.circular(20)),
                                width: 20,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Align(
                      alignment: Alignment.topLeft,
                      child: Text(
                        subslist?.item?.name ?? "",
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w400),
                      ),
                    ),
                  ],
                ))));
  }
}
