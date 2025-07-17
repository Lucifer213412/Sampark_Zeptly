import 'dart:convert';
import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:zapitly_store_at_door/features/flash_sale/widgets/flash_sale_view_widget.dart';
import 'package:zapitly_store_at_door/features/home/screens/location_model.dart';
import 'package:zapitly_store_at_door/features/home/screens/modules/all_market_Stores.dart';
import 'package:zapitly_store_at_door/features/home/screens/modules/scoiety_stores_model.dart';
import 'package:zapitly_store_at_door/features/home/widgets/bad_weather_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/highlight_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/views/banner_view.dart';
import 'package:zapitly_store_at_door/features/home/widgets/views/best_reviewed_item_view.dart';
import 'package:zapitly_store_at_door/features/home/widgets/views/best_store_nearby_view.dart';
import 'package:zapitly_store_at_door/features/home/widgets/views/category_view.dart';
import 'package:zapitly_store_at_door/features/home/widgets/views/promo_code_banner_view.dart';
import 'package:zapitly_store_at_door/features/home/widgets/views/item_that_you_love_view.dart';
import 'package:zapitly_store_at_door/features/home/widgets/views/just_for_you_view.dart';
import 'package:zapitly_store_at_door/features/home/widgets/views/most_popular_item_view.dart';
import 'package:zapitly_store_at_door/features/home/widgets/views/new_on_mart_view.dart';
import 'package:zapitly_store_at_door/features/home/widgets/views/middle_section_banner_view.dart';
import 'package:zapitly_store_at_door/features/home/widgets/views/special_offer_view.dart';
import 'package:zapitly_store_at_door/features/home/widgets/views/promotional_banner_view.dart';
import 'package:zapitly_store_at_door/features/home/widgets/views/top_offers_near_me.dart';
import 'package:zapitly_store_at_door/features/home/widgets/views/visit_again_view.dart';
import 'package:zapitly_store_at_door/features/home/widgets/web/web_visit_again_view_widget.dart';
import 'package:zapitly_store_at_door/features/store/screens/store_screen.dart';
import 'package:zapitly_store_at_door/helper/auth_helper.dart';
import 'package:http/http.dart' as http;
import 'package:zapitly_store_at_door/helper/route_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/styles.dart';

class GroceryHomeScreen extends StatefulWidget {
  var lat;
  var long;
  var id;
  var moduleid;
  GroceryHomeScreen({super.key, this.id, this.moduleid, this.lat, this.long});

  @override
  State<GroceryHomeScreen> createState() => _GroceryHomeScreenState();
}

class _GroceryHomeScreenState extends State<GroceryHomeScreen> {
  @override
  var notres = false;
  List<Locationmodel>? locationdart;
  var store = false;
  Scoietystores? scoietystores;
  void location() async {
    try {
      log("the %%%%%%% ${widget.lat} and ${widget.long}");
      var response = await http.get(Uri.parse(
          "${AppConstants.baseUrl}${AppConstants.listOfApartments}?lat=${widget.lat.toString()}&lng=${widget.long.toString()}&type_of_place=2"));
      log("the %%%%%%% ${response.statusCode} and ${widget.long}");

      if (response.statusCode == 200) {
        log("the %%%%%%% ${response.body}");

        var jsondecodes = jsonDecode(response.body);
        notres = false;
        log("---------------${jsondecodes['name']}");
        log("---------------${jsondecodes}");

        if (jsondecodes[0]['name'] != null) {
          locationdart =
              locationmodelFromJson(jsonDecode(jsonEncode(response.body)));
          log("ahiri ${locationdart}");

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
      log("the answers ${e}");
      setState(() {});
    }
  }

  var c = 0;
  void scoietystoresapi() async {
    try {
      var response = await http.get(Uri.parse(
          "${AppConstants.baseUrl}${AppConstants.societystore}?place_id=${widget.id}&module_id=${widget.moduleid}"));
      log("sssss ${AppConstants.baseUrl}${AppConstants.societystore}?place_id=${widget.id}&module_id=${widget.moduleid}");
      if (response.statusCode == 200) {
        c = 1;
        var jsondecodes = jsonDecode(response.body);
        log("---sssssss ${widget.id}  ${widget.moduleid}");
        if (jsondecodes['stores'][0]['name'] != null) {
          log("ahiri ${jsondecodes['stores'][0]['name']}");
          scoietystores =
              scoietystoresFromJson(jsonDecode(jsonEncode(response.body)));
          log("ahirisssssss ${scoietystores?.stores?[1].name}");
          c = 3;
          store = true;
          setState(() {});
        } else {
          c = 2;
          store = false;
          log("---sssssss ${widget.id}  ${widget.moduleid}");

          log("---sssssss the data is not found ");
          setState(() {});
        }
        log("---sssssss check society response $jsondecodes");
      } else {
        store = false;
        c = 2;
        log("---sssssss check society response ${response.statusCode}");
        log("---sssssss check society response ${response.body}");

        setState(() {});
      }
    } catch (e) {
      store = false;
      c = 2;
      log("---sssssss the answers ${e}");
      setState(() {});
    }
  }

  var rating; // Rating from 0 to 5

  @override
  void initState() {
    super.initState();
    // Initialization or setup work goes here.
    print("initState called!");

    // For example, you could fetch data or perform some task here
    scoietystoresapi();
    location();
  }

  Widget build(BuildContext context) {
    bool isLoggedIn = AuthHelper.isLoggedIn();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        width: MediaQuery.of(context).size.width,
        color: Theme.of(context).disabledColor.withOpacity(0.1),
        child: const Column(
          children: [
            BadWeatherWidget(),
            BannerView(isFeatured: false),
            SizedBox(height: 12),
          ],
        ),
      ),
      // InkWell(
      //   onTap: () {
      //     Navigator.push(
      //         context,
      //         MaterialPageRoute(
      //             builder: (context) => WebVisitAgainView(
      //                   fromFood: true,
      //                 )));
      //   },
      //   child: Container(
      //       color: Colors.red, height: 100, width: 200, child: Text("hello")),
      // ),
      const CategoryView(),
      Padding(
          padding: const EdgeInsets.all(8.0),
          child: scoietystores == null && store == false && c == 1
              ? const Center(
                  child: CircularProgressIndicator(),
                )
              : SizedBox()),
      store == true && c == 3
          ? Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Text(
                      "Society Stores",
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                  ),
                ),
                SizedBox(
                  height: 200,
                  child: ListView.builder(
                      itemCount: scoietystores?.stores?.length ?? 0,
                      scrollDirection: Axis.horizontal,
                      itemBuilder: (context, item) {
                        double avgRating =
                            scoietystores?.stores?[item].avgRating ?? 0.0;

                        return InkWell(
                          onTap: () {
                            var sabdata = scoietystores?.stores?[item];
                            Get.toNamed(
                              RouteHelper.getStoreRoute(
                                  id: scoietystores?.stores?[item].id,
                                  page: 'store'),
                              arguments:
                                  StoreScreen(store: sabdata, fromModule: true),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Container(
                              width: 200,
                              // height: 10,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                    20), // Circular border radius

                                border: Border.all(
                                  width: 0.5,
                                  color: Colors.grey,
                                ),
                                //   image: DecorationImage(
                                //     image: (scoietystores?.stores?.isNotEmpty ?? false)
                                //         ? NetworkImage(
                                //             scoietystores!.stores![item].logoFullUrl ?? "")
                                //         : AssetImage('${Images.placeholder}')
                                //             as ImageProvider,
                                //     fit: BoxFit.cover, // Cover the container fully
                                //   ),
                              ),
                              child: Column(
                                children: [
                                  Padding(
                                    padding:
                                        const EdgeInsets.fromLTRB(0, 8, 0, 0),
                                    child: CachedNetworkImage(
                                      imageUrl: scoietystores!.stores![item]
                                              .coverPhotoFullUrl ??
                                          "",
                                      placeholder: (context, url) =>
                                          const Center(
                                              child:
                                                  CircularProgressIndicator()),
                                      errorWidget: (context, url, error) =>
                                          const Icon(Icons.error),
                                      // fit: BoxFit
                                      //     .cover, // Optional: You can set how the image should be scaled
                                      width:
                                          200, // Optional: Set the width of the image
                                      height:
                                          100, // Optional: Set the height of the image
                                    ),
                                  ),
                                  Center(
                                    child: Column(
                                      children: [
                                        Text(
                                          scoietystores?.stores?[item].name ??
                                              "",
                                          maxLines:
                                              1, // Set maximum number of lines to 2
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.black,
                                            fontSize: 14,
                                            // fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          scoietystores
                                                  ?.stores?[item].address ??
                                              "",
                                          maxLines:
                                              2, // Set maximum number of lines to 2
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.grey,
                                            fontSize: 12,
                                            // fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: List.generate(5, (index) {
                                            // Checking for full stars, half stars, and empty stars
                                            if (index < avgRating.toInt()) {
                                              return const Icon(
                                                Icons.star,
                                                color: Colors.green,
                                                size: 20,
                                              ); // Filled Star
                                            } else if (index ==
                                                    avgRating.toInt() &&
                                                avgRating - avgRating.toInt() >=
                                                    0.5) {
                                              return const Icon(
                                                Icons.star_half,
                                                color: Colors.green,
                                                size: 20,
                                              ); // Half Star
                                            } else {
                                              return const Icon(
                                                Icons.star_border,
                                                color: Colors.grey,
                                                size: 20,
                                              ); // Empty Star
                                            }
                                          }),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                ),
              ],
            )
          : SizedBox(),
      locationdart == null && notres == false
          ? const Center(
              child: SizedBox(),
            )
          : notres == true
              ? const Center(
                  child: Text(
                    "Not Available !!",
                  ),
                )
              : Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Text(
                          "Society Markets",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                      ),
                    ),
                    SizedBox(
                        height: 200,
                        child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: locationdart?.length ?? 0,
                            itemBuilder: (context, index) {
                              return InkWell(
                                onTap: () async {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              AllMaketstoresui(
                                                id: widget.id,
                                                moduleid: widget.moduleid,
                                              )));
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Container(
                                      width: 200,
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                            color: Colors.grey, width: 0.5),
                                        color: Theme.of(context).cardColor,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Padding(
                                          padding: const EdgeInsets.all(12.0),
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              ClipRRect(
                                                child: Image.network(
                                                  'https://prateekgroup.com/Views/lp_grandcity/images/about_img1.jpg',
                                                  height: 70,
                                                  width: 100,
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                              Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    locationdart?[index].name ??
                                                        "",
                                                    style:
                                                        robotoMedium.copyWith(
                                                            fontSize: 16,
                                                            letterSpacing: 0.5),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                  Text(
                                                    // apartment.address ??
                                                    locationdart?[index]
                                                            .address ??
                                                        "",
                                                    maxLines: 2,
                                                    style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.w300,
                                                        wordSpacing: 1),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ))),
                                ),
                              );
                            })),
                  ],
                ),
      // isLoggedIn ? const VisitAgainView() : const SizedBox(),
      const SpecialOfferView(isFood: false, isShop: false),
      const HighlightWidget(),
      const FlashSaleViewWidget(),
      const BestStoreNearbyView(),
      const MostPopularItemView(isFood: false, isShop: false),
      const MiddleSectionBannerView(),
      const BestReviewItemView(),
      const JustForYouView(),
      // const TopOffersNearMe(),
      const SizedBox(
        height: 10,
      ),
      Container(
          color: Colors.grey.shade200,
          child: const ItemThatYouLoveView(forShop: false)),
      // isLoggedIn ? const PromoCodeBannerView() : const SizedBox(),
      // const NewOnMartView(isPharmacy: false, isShop: false),
      // const PromotionalBannerView(),
    ]);
  }
}
