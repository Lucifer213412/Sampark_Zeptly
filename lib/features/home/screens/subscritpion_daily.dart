import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_image.dart';
import 'package:zapitly_store_at_door/common/widgets/footer_view.dart';
import 'package:zapitly_store_at_door/common/widgets/web_menu_bar.dart';
import 'package:zapitly_store_at_door/features/address/controllers/address_controller.dart';
import 'package:zapitly_store_at_door/features/address/domain/models/address_model.dart';
import 'package:zapitly_store_at_door/features/home/screens/daily_order.dart';
import 'package:zapitly_store_at_door/features/home/screens/monthly_order.dart';
import 'package:zapitly_store_at_door/features/home/screens/weekly_order.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';

class Subscriptiondailyui extends StatefulWidget {
  final String? name;
  final String? image;
  final String? price;
  final String? storeid;
  final String? itemid;
  final String? quantity;
  final String? categoryid;
  final String? moduleid;
  final String? onlyprice;
  final String? singleprice;
  final String? storename;
  const Subscriptiondailyui(
      {super.key,
      this.name,
      this.moduleid,
      this.singleprice,
      this.storename,
      this.image,
      this.onlyprice,
      this.categoryid,
      this.price,
      this.storeid,
      this.itemid,
      this.quantity});

  @override
  State<Subscriptiondailyui> createState() => _SubscriptiondailyuiState();
}

class _SubscriptiondailyuiState extends State<Subscriptiondailyui> {
  // List types = ['Daily', 'Weekly', 'Monthly', 'Alternate Days'];
  List types = ['Daily', 'Weekly', 'Monthly'];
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

  var zoness;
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

  // ignore: prefer_typing_uninitialized_variables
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

  @override
  void initState() {
    super.initState();
    // Example of initializing a value or calling an API
    fetchLatLng();
    log("the ahirs store id ${widget.storeid}  itemid ${widget.itemid}   quantity ${widget.quantity}");
    fetchLonglat();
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
              store: widget.storename,
              lat: latitude,
              address: prefs?.getString('name') ?? '',
            )
          : AppBar(
              centerTitle: true,
              title: Text("Subscription"),
              automaticallyImplyLeading:
                  true, // Back button remove karne ke liye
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
                        padding: const EdgeInsets.all(
                            Dimensions.paddingSizeExtraLarge),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment
                              .start, // Align items at the top
                          children: [
                            Expanded(
                              flex: 1,
                              child: Column(
                                children: [
                                  Padding(
                                    padding: ResponsiveHelper.isDesktop(context)
                                        ? const EdgeInsets.fromLTRB(
                                            Dimensions.paddingSizetoLarge,
                                            Dimensions.paddingSizeSmall,
                                            Dimensions.paddingSizetoLarge,
                                            Dimensions.paddingSizeSmall,
                                          )
                                        : const EdgeInsets.fromLTRB(
                                            12, 0, 12, 0),
                                    child: CustomImage(
                                      image: '${widget.image}',
                                      height:
                                          ResponsiveHelper.isDesktop(context)
                                              ? 500
                                              : 200,
                                      width: MediaQuery.of(context).size.width,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              flex: 1,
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
                                    child: Text(
                                      "Amount : ${widget.price}",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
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
                                  const Padding(
                                    padding: EdgeInsets.fromLTRB(8.0, 0, 0, 8),
                                    child: Text(
                                      "Select your plan type",
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: ListView.builder(
                                      shrinkWrap: true,
                                      physics: NeverScrollableScrollPhysics(),
                                      itemCount: types.length ?? 0,
                                      itemBuilder: (context, item) {
                                        return InkWell(
                                          onTap: () {
                                            AddressController
                                                addressController =
                                                Get.find<AddressController>();

                                            // Await the getAddressList() function to fetch the addresses
                                            addressController.getAddressList();

                                            // Access the updated address list
                                            List<AddressModel>? v =
                                                addressController.addressList;

                                            // Use the address list as needed
                                            if (v != null) {
                                              print(
                                                  'the adress----->>>> ${v.length} addresses found.');
                                            } else {
                                              print(
                                                  ' the adress----->>>> No addresses found.');
                                            }
                                            for (int i = 0;
                                                i < (v?.length ?? 0);
                                                i++) {
                                              log("the ahirs ahirs are the the adress----->>>> ${v?[i].streetNumber}");
                                            }
                                            if (item == 0) {
                                              log("item name rao rao new new  ${widget.moduleid} cat ${widget.categoryid}");

                                              Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                      builder: (context) =>
                                                          Dailyorderui(
                                                            categoryid: widget
                                                                .categoryid,
                                                            moduleid:
                                                                widget.moduleid,
                                                            itemid:
                                                                widget.itemid,
                                                            quantity:
                                                                widget.quantity,
                                                            storeid:
                                                                widget.storeid,
                                                            image: widget.image,
                                                            name: widget.name,
                                                            price: widget.price,
                                                          )));
                                            } else if (item == 1) {
                                              Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                      builder: (context) =>
                                                          Weeklyorderui(
                                                            categoryid: widget
                                                                .categoryid,
                                                            moduleid:
                                                                widget.moduleid,
                                                            itemid:
                                                                widget.itemid,
                                                            quantity:
                                                                widget.quantity,
                                                            storeid:
                                                                widget.storeid,
                                                            image: widget.image,
                                                            name: widget.name,
                                                            price: widget
                                                                .singleprice,
                                                          )));
                                            } else if (item == 2) {
                                              Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                      builder: (context) =>
                                                          Monthlyui(
                                                            categoryid: widget
                                                                .categoryid,
                                                            moduleid:
                                                                widget.moduleid,
                                                            itemid:
                                                                widget.itemid,
                                                            quantity:
                                                                widget.quantity,
                                                            storeid:
                                                                widget.storeid,
                                                            image: widget.image,
                                                            name: widget.name,
                                                            price: widget
                                                                .singleprice,
                                                          )));
                                            }
                                          },
                                          child: Padding(
                                            padding: const EdgeInsets.fromLTRB(
                                                0, 8, 0, 8),
                                            child: Container(
                                              height: 50,
                                              alignment: Alignment.center,
                                              decoration: BoxDecoration(
                                                color: Colors.blue.shade100,
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                                border: Border.all(
                                                  color: Colors.grey,
                                                  width: 0.5,
                                                ),
                                              ),
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.all(8.0),
                                                child: Text(
                                                  '${types[item]}',
                                                  style: TextStyle(
                                                      color: Colors.black,
                                                      fontWeight:
                                                          FontWeight.bold),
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
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            )
          : SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(0.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Padding(
                          padding: ResponsiveHelper.isDesktop(context)
                              ? const EdgeInsets.fromLTRB(
                                  Dimensions.paddingSizetoLarge,
                                  Dimensions.paddingSizetoLarge,
                                  Dimensions.paddingSizetoLarge,
                                  Dimensions.paddingSizetoLarge)
                              : const EdgeInsets.fromLTRB(12, 0, 12, 0),
                          child: CustomImage(
                            image: '${widget.image}',
                            height: 200,
                            width: MediaQuery.of(context).size.width,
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
                                fontWeight: FontWeight.w600, fontSize: 18),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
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
                  const Padding(
                    padding: EdgeInsets.fromLTRB(8.0, 0, 0, 8),
                    child: Text(
                      "Select your plan type",
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: ListView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: types.length ?? 0,
                        itemBuilder: (context, item) {
                          return InkWell(
                            onTap: () {
                              // AddressController addressController =
                              //     Get.find<AddressController>();

                              // // Await the getAddressList() function to fetch the addresses
                              // addressController.getAddressList();

                              // // Access the updated address list
                              // List<AddressModel>? v =
                              //     addressController.addressList;

                              // // Use the address list as needed
                              // if (v != null) {
                              //   print(
                              //       'the adress----->>>> ${v.length} addresses found.');
                              // } else {
                              //   print(
                              //       ' the adress----->>>> No addresses found.');
                              // }
                              // for (int i = 0; i < (v?.length ?? 0); i++) {
                              //   log("the adress----->>>> ${v?[i].streetNumber}");
                              // }
                              if (item == 0) {
                                log("item name rao rao module ${widget.moduleid} cat ${widget.categoryid}");

                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => Dailyorderui(
                                              categoryid: widget.categoryid,
                                              moduleid: widget.moduleid,
                                              itemid: widget.itemid,
                                              quantity: widget.quantity,
                                              storeid: widget.storeid,
                                              image: widget.image,
                                              name: widget.name,
                                              price: widget.price,
                                            )));
                              } else if (item == 1) {
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => Weeklyorderui(
                                              categoryid: widget.categoryid,
                                              moduleid: widget.moduleid,
                                              itemid: widget.itemid,
                                              quantity: widget.quantity,
                                              storeid: widget.storeid,
                                              image: widget.image,
                                              name: widget.name,
                                              price: widget.singleprice,
                                            )));
                              } else if (item == 2) {
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => Monthlyui(
                                              categoryid: widget.categoryid,
                                              moduleid: widget.moduleid,
                                              itemid: widget.itemid,
                                              quantity: widget.quantity,
                                              storeid: widget.storeid,
                                              image: widget.image,
                                              name: widget.name,
                                              price: widget.singleprice,
                                            )));
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(0, 8, 0, 8),
                              child: Container(
                                height: 50,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                    color: Colors.blue.shade100,
                                    borderRadius: BorderRadius.circular(
                                        20), // Applying border radius

                                    border: Border.all(
                                      color: Colors.grey,
                                      width: 0.5, // Applying border radius
                                    )),
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(
                                    '${types[item]}',
                                    style: TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                  )
                ],
              ),
            ),
    );
  }
}
