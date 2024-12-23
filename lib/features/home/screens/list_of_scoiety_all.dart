import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/common/widgets/menu_drawer.dart';
import 'package:zapitly_store_at_door/features/home/screens/home_screen.dart';
import 'package:zapitly_store_at_door/features/home/screens/location_model.dart';
import 'package:zapitly_store_at_door/features/search/widgets/search_field_widget.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/styles.dart';

class Listofthesociety extends StatefulWidget {
  var lat;
  var long;
  Listofthesociety({super.key, this.lat, this.long});

  @override
  State<Listofthesociety> createState() => _ListofthesocietyState();
}

class _ListofthesocietyState extends State<Listofthesociety> {
  List<Locationmodel>? locationdart;
  List<Locationmodel>?
      filteredLocations; // This will store the filtered results
  var notres = false;
  var store;
  TextEditingController _searchController = TextEditingController();

  // Method to filter societies by name
  void filterLocations(String query) {
    if (query.isEmpty) {
      // If the search query is empty, show all locations
      setState(() {
        filteredLocations = locationdart;
      });
    } else {
      // Otherwise, filter based on the name
      setState(() {
        filteredLocations = locationdart
            ?.where((location) =>
                location.name.toLowerCase().contains(query.toLowerCase()))
            .toList();
      });
    }
  }

  void storeapi() async {
    try {
      var response = await http.post(
        Uri.parse(
            "${AppConstants.baseUrl}${AppConstants.storeUri}/all?store_type=all&offset=1&limit=12"),
        headers: {
          "Content-Type": "application/json",
          'zone_id': '1',
          'module_id': '1',
          'latitude': '28.4360704',
          'longitude': '77.0441216',
        },
      );

      if (response.statusCode == 200) {
        log("the store api reponse ${jsonDecode(response.body)}");
      } else {
        log("the store response Error: ${response.statusCode}");
      }
    } catch (e) {
      log("the store response  Error: ${e}");
    }
  }

  void location() async {
    try {
      log("the %%%%%%% ${widget.lat} and ${widget.long}");
      var response = await http.get(Uri.parse(
          "${AppConstants.baseUrl}${AppConstants.listOfApartments}?lat=${widget.lat.toString()}&lng=${widget.long.toString()}&radius=500"));
      if (response.statusCode == 200) {
        var jsondecodes = jsonDecode(response.body);
        notres = false;
        if (jsondecodes[0]['name'] != null) {
          locationdart =
              locationmodelFromJson(jsonDecode(jsonEncode(response.body)));
          filteredLocations =
              locationdart; // Initialize filtered locations with all data
          store = true;
          setState(() {});
        } else {
          store = false;
          log("the data is not found ");
          setState(() {});
        }
        log("check society response $jsondecodes");
      } else {
        notres = true;
        log("check society response ${response.statusCode}");
        setState(() {});
      }
    } catch (e) {
      notres = true;
      log("the answers ${e}");
      setState(() {});
    }
  }

  Future<void> savefulllocation(
      {var id,
      var name,
      var latitude,
      var longitude,
      var zoneid,
      var country,
      var state,
      var city,
      var pincode,
      var address,
      var createdat,
      var updatedAt,
      var distance}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('id', id.toString());
    await prefs.setString('name', name.toString());
    await prefs.setString('latitude', latitude.toString());
    await prefs.setString('zoneid', zoneid.toString());
    await prefs.setString('country', country.toString());
    await prefs.setString('state', state.toString());
    await prefs.setString('city', city.toString());
    await prefs.setString('pincode', pincode.toString());
    await prefs.setString('address', address.toString());
    await prefs.setString('createdat', createdat.toString());
    await prefs.setString('updatedAt', updatedAt.toString());
    await prefs.setString('distance', distance.toString());
  }

  @override
  void initState() {
    super.initState();
    storeapi();
    location();
    _searchController.addListener(() {
      filterLocations(
          _searchController.text); // Call the filter function on text change
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: ResponsiveHelper.isDesktop(context)
            ? Colors.transparent
            : Colors.white,
        endDrawer: const MenuDrawer(),
        appBar: AppBar(
          centerTitle: true,
          automaticallyImplyLeading: false,
          title: const Text(
            "Choose Location",
          ),
        ),
        endDrawerEnableOpenDragGesture: false,
        body: locationdart == null && notres == false
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : notres == true
                ? const Center(
                    child: Text(
                      "Service is not available in this area",
                    ),
                  )
                : SafeArea(
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          color: Theme.of(context).primaryColor,
                          child: SizedBox(
                            width: Dimensions.webMaxWidth,
                            child: SearchFieldWidget(
                              controller: _searchController,
                              radius: 0,
                              hint: 'Search for your apartment',
                              suffixIcon: _searchController.text.isNotEmpty
                                  ? Icons.cancel
                                  : Icons.arrow_forward,
                              prefixIcon: Icons.location_on_outlined,
                              iconColor: Theme.of(context).disabledColor,
                              filledColor:
                                  Theme.of(context).colorScheme.surface,
                              onChanged: (text) {
                                // Filter based on the input text
                                filterLocations(text);
                              },
                              iconPressed: () {
                                _searchController.clear();
                                filterLocations(
                                    ''); // Reset filter on clearing text
                              },
                            ),
                          ),
                        ),
                        Center(
                          child: Text('Nearby Societies',
                              style: robotoBold.copyWith(fontSize: 16)),
                        ),
                        Expanded(
                          child: ListView.builder(
                            itemCount: filteredLocations?.length ?? 0,
                            itemBuilder: (context, index) {
                              return InkWell(
                                onTap: () async {
                                  await savefulllocation(
                                    id: filteredLocations?[index].id,
                                    address: filteredLocations?[index].address,
                                    city: filteredLocations?[index].city,
                                    country: filteredLocations?[index].country,
                                    createdat:
                                        filteredLocations?[index].createdAt,
                                    distance:
                                        filteredLocations?[index].distance,
                                    latitude:
                                        filteredLocations?[index].latitude,
                                    longitude:
                                        filteredLocations?[index].longitude,
                                    pincode: filteredLocations?[index].pinCode,
                                    state: filteredLocations?[index].state,
                                    updatedAt:
                                        filteredLocations?[index].updatedAt,
                                    zoneid: filteredLocations?[index].zoneId,
                                    name: filteredLocations?[index].name,
                                  );
                                  log("the name of the location is ${filteredLocations?[index].name}");
                                  Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) => HomeScreen()));
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).cardColor,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Column(children: [
                                        Row(
                                          children: [
                                            ClipRRect(
                                              child: Image.network(
                                                'https://prateekgroup.com/Views/lp_grandcity/images/about_img1.jpg',
                                                height: 70,
                                                width: 100,
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                            SizedBox(width: 16),
                                            Text(
                                              filteredLocations?[index].name ??
                                                  "",
                                              style: robotoMedium.copyWith(
                                                  fontSize: 16,
                                                  letterSpacing: 0.5),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                        SizedBox(
                                          child: Text(
                                            filteredLocations?[index].address ??
                                                "",
                                            maxLines: 2,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w300,
                                                wordSpacing: 1),
                                          ),
                                        ),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            InkWell(
                                              onTap: () {},
                                              child: Container(
                                                padding: EdgeInsets.fromLTRB(
                                                    8, 4, 8, 4),
                                                decoration: BoxDecoration(
                                                    border: Border.all(
                                                        color: Colors.black45)),
                                                child: Row(
                                                  children: [
                                                    Icon(
                                                      Icons.explore_outlined,
                                                      color: Theme.of(context)
                                                          .primaryColor,
                                                      size: 14,
                                                    ),
                                                    Text(
                                                      " Direction",
                                                      style:
                                                          robotoMedium.copyWith(
                                                              color: Theme.of(
                                                                      context)
                                                                  .primaryColor,
                                                              fontSize: 12),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            InkWell(
                                              onTap: () async {
                                                await savefulllocation(
                                                    id: filteredLocations?[index]
                                                        .id,
                                                    address:
                                                        filteredLocations?[index]
                                                            .address,
                                                    city: filteredLocations?[index]
                                                        .city,
                                                    country:
                                                        filteredLocations?[index]
                                                            .country,
                                                    createdat:
                                                        filteredLocations?[index]
                                                            .createdAt,
                                                    distance:
                                                        filteredLocations?[index]
                                                            .distance,
                                                    latitude:
                                                        filteredLocations?[index]
                                                            .latitude,
                                                    longitude:
                                                        filteredLocations?[index]
                                                            .longitude,
                                                    pincode: filteredLocations?[
                                                            index]
                                                        .pinCode,
                                                    state:
                                                        filteredLocations?[index]
                                                            .state,
                                                    updatedAt:
                                                        filteredLocations?[index]
                                                            .updatedAt,
                                                    zoneid: filteredLocations?[
                                                            index]
                                                        .zoneId,
                                                    name:
                                                        filteredLocations?[index]
                                                            .name);
                                                log("the name of the location is ${filteredLocations?[index].name}");
                                                Navigator.pushReplacement(
                                                    context,
                                                    MaterialPageRoute(
                                                        builder: (context) =>
                                                            HomeScreen()));
                                              },
                                              child: Container(
                                                  padding: EdgeInsets.fromLTRB(
                                                      8, 4, 8, 4),
                                                  decoration: BoxDecoration(
                                                      border: Border.all(
                                                          color: Theme.of(
                                                                  context)
                                                              .primaryColor)),
                                                  child: Row(children: [
                                                    Icon(
                                                      Icons
                                                          .check_circle_outline,
                                                      color: Theme.of(context)
                                                          .primaryColor,
                                                      size: 14,
                                                    ),
                                                    Text(" Select",
                                                        style: robotoMedium
                                                            .copyWith(
                                                                color: Theme.of(
                                                                        context)
                                                                    .primaryColor,
                                                                fontSize: 12))
                                                  ])),
                                            ),
                                          ],
                                        ),
                                      ]),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        )
                      ],
                    ),
                  ));
  }
}
