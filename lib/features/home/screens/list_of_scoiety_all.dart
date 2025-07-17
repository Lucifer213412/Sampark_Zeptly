import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/api/api_client.dart';
import 'package:zapitly_store_at_door/common/widgets/menu_drawer.dart';
import 'package:zapitly_store_at_door/features/address/domain/models/address_model.dart';
import 'package:zapitly_store_at_door/features/dashboard/screens/dashboard_screen.dart';
import 'package:zapitly_store_at_door/features/home/screens/home_screen.dart';
import 'package:zapitly_store_at_door/features/home/screens/location_model.dart';
import 'package:zapitly_store_at_door/features/search/widgets/search_field_widget.dart';
import 'package:zapitly_store_at_door/features/splash/controllers/splash_controller.dart';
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

  void location() async {
    try {
      log("the %%%%%%% ${widget.lat} and ${widget.long}");
      var response = await http.get(Uri.parse(
          "${AppConstants.baseUrl}${AppConstants.listOfApartments}?lat=${widget.lat.toString()}&lng=${widget.long.toString()}&radius=1000"));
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

  static Future<void> updateLatLong(
      String newLatitude, String newLongitude) async {
    SharedPreferences sharedPreferences = Get.find<SharedPreferences>();
    try {
      String? addressJson =
          sharedPreferences.getString(AppConstants.userAddress);
      if (addressJson != null) {
        // Existing address ko decode karo
        AddressModel addressModel =
            AddressModel.fromJson(jsonDecode(addressJson));

        // Sirf latitude aur longitude update karo
        addressModel.latitude = newLatitude;
        addressModel.longitude = newLongitude;

        // Updated model ko dobara JSON me convert karke save karo
        String updatedJson = jsonEncode(addressModel.toJson());
        await sharedPreferences.setString(
            AppConstants.userAddress, updatedJson);

        // API client ke headers update karo, taaki poore app me nayi location use ho
        Get.find<ApiClient>().updateHeader(
          sharedPreferences.getString(AppConstants.token),
          addressModel.zoneIds,
          [],
          sharedPreferences.getString(AppConstants.languageCode),
          Get.find<SplashController>().module?.id,
          addressModel.latitude,
          addressModel.longitude,
        );

        debugPrint(
            "✅ Latitude and Longitude updated: $newLatitude, $newLongitude");
      } else {
        debugPrint("⚠️ No saved address found to update.");
      }
    } catch (e) {
      debugPrint("❌ Error updating latitude and longitude: $e");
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
    await prefs.setString('longitude', longitude.toString());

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
        // endDrawer: const MenuDrawer(),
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
                              showfocus: false,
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
                                filterLocations('');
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
                                  log("the name of the location is dusra hai ${filteredLocations?[index].name} ---- ${filteredLocations?[index].latitude.toString()}----${filteredLocations?[index].longitude.toString()}");
                                  updateLatLong(
                                      "${filteredLocations?[index].latitude.toString()}",
                                      "${filteredLocations?[index].longitude}");

                                  Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) => DashboardScreen(
                                                pageIndex: 0,
                                              )));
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
                                              child: ClipRRect(
                                                child: filteredLocations?[index]
                                                            .name ==
                                                        'Avenue 71'
                                                    ? Image.asset(
                                                        'assets/image/Avenue 71.png',
                                                        height: 70,
                                                        width: 100,
                                                        fit: BoxFit.cover,
                                                      )
                                                    : filteredLocations?[index]
                                                                .name ==
                                                            'Andour Heights'
                                                        ? Image.asset(
                                                            'assets/image/Whiteland-Blissville-76.png',
                                                            height: 70,
                                                            width: 100,
                                                            fit: BoxFit.cover,
                                                          )
                                                        : filteredLocations?[
                                                                        index]
                                                                    .name ==
                                                                'DLF ALAMEDA'
                                                            ? Image.asset(
                                                                'assets/image/Almaeda 73.png',
                                                                height: 70,
                                                                width: 100,
                                                                fit: BoxFit
                                                                    .cover,
                                                              )
                                                            : filteredLocations?[
                                                                            index]
                                                                        .name ==
                                                                    'Corona Gracieux Sector 76'
                                                                ? Image.asset(
                                                                    'assets/image/Corona-Gracieux-76.png',
                                                                    height: 70,
                                                                    width: 100,
                                                                    fit: BoxFit
                                                                        .cover,
                                                                  )
                                                                : filteredLocations?[index]
                                                                            .name ==
                                                                        'Suncity avenue Sector 76'
                                                                    ? Image
                                                                        .asset(
                                                                        'assets/image/Suncity Avenue 76.png',
                                                                        height:
                                                                            70,
                                                                        width:
                                                                            100,
                                                                        fit: BoxFit
                                                                            .cover,
                                                                      )
                                                                    : filteredLocations?[index].name ==
                                                                            'Whiteland Blissville Sector 76'
                                                                        ? Image
                                                                            .asset(
                                                                            'assets/image/Whiteland-Blissville-76.png',
                                                                            height:
                                                                                70,
                                                                            width:
                                                                                100,
                                                                            fit:
                                                                                BoxFit.cover,
                                                                          )
                                                                        : filteredLocations?[index].name ==
                                                                                'Ninex City Sector 76'
                                                                            ? Image.asset(
                                                                                'assets/image/Ninex Sec 76.png',
                                                                                height: 70,
                                                                                width: 100,
                                                                                fit: BoxFit.cover,
                                                                              )
                                                                            : Image.asset(
                                                                                'assets/image/Pyramid Sec-76.png',
                                                                                height: 70,
                                                                                width: 100,
                                                                                fit: BoxFit.cover,
                                                                              ),
                                              ),
                                            ),
                                            SizedBox(width: 16),
                                            Expanded(
                                              child: Text(
                                                filteredLocations?[index]
                                                        .name ??
                                                    "",
                                                style: robotoMedium.copyWith(
                                                    fontSize: 16,
                                                    letterSpacing: 0.5),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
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
                                                log("the name of the location is konsa hai ${filteredLocations?[index].name}");
                                                updateLatLong(
                                                    "${filteredLocations?[index].latitude.toString()}",
                                                    "${filteredLocations?[index].longitude.toString()}");

                                                Navigator.pushReplacement(
                                                    context,
                                                    MaterialPageRoute(
                                                        builder: (context) =>
                                                            DashboardScreen(
                                                              pageIndex: 0,
                                                            )));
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
