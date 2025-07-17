import 'dart:convert';
import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:zapitly_store_at_door/features/home/screens/modules/scoiety_stores_model.dart';
import 'package:zapitly_store_at_door/features/home/widgets/brands_view_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/highlight_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/views/top_offers_near_me.dart';
import 'package:zapitly_store_at_door/features/store/screens/store_screen.dart';
import 'package:zapitly_store_at_door/helper/auth_helper.dart';
import 'package:zapitly_store_at_door/helper/route_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/features/flash_sale/widgets/flash_sale_view_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/bad_weather_widget.dart';
import 'package:zapitly_store_at_door/features/home/widgets/views/product_with_categories_view.dart';
import 'package:zapitly_store_at_door/features/home/widgets/views/featured_categories_view.dart';
import 'package:zapitly_store_at_door/features/home/widgets/views/popular_store_view.dart';
import 'package:zapitly_store_at_door/features/home/widgets/views/item_that_you_love_view.dart';
import 'package:zapitly_store_at_door/features/home/widgets/views/just_for_you_view.dart';
import 'package:zapitly_store_at_door/features/home/widgets/views/most_popular_item_view.dart';
import 'package:zapitly_store_at_door/features/home/widgets/views/new_on_mart_view.dart';
import 'package:zapitly_store_at_door/features/home/widgets/views/middle_section_banner_view.dart';
import 'package:zapitly_store_at_door/features/home/widgets/views/special_offer_view.dart';
import 'package:zapitly_store_at_door/features/home/widgets/views/promotional_banner_view.dart';
import 'package:zapitly_store_at_door/features/home/widgets/views/visit_again_view.dart';
import 'package:zapitly_store_at_door/features/home/widgets/banner_view.dart';
import 'package:zapitly_store_at_door/features/home/widgets/views/category_view.dart';
import 'package:http/http.dart' as http;

class ShopHomeScreen extends StatefulWidget {
  var id;
  var moduleid;
  ShopHomeScreen({super.key, this.id, this.moduleid});

  @override
  State<ShopHomeScreen> createState() => _ShopHomeScreenState();
}

class _ShopHomeScreenState extends State<ShopHomeScreen> {
  @override
  var store = false;
  Scoietystores? scoietystores;
  void scoietystoresapi() async {
    try {
      var response = await http.get(Uri.parse(
          "${AppConstants.baseUrl}${AppConstants.societystore}?place_id=${widget.id}&module_id=${widget.moduleid}"));
      if (response.statusCode == 200) {
        var jsondecodes = jsonDecode(response.body);
        log("---sssssss ${widget.id}  ${widget.moduleid}");
        if (jsondecodes['stores'][0]['name'] != null) {
          log("ahiri ${jsondecodes['stores'][0]['name']}");
          scoietystores =
              scoietystoresFromJson(jsonDecode(jsonEncode(response.body)));
          log("ahiri ${scoietystores}");

          store = true;
          setState(() {});
        } else {
          store = false;
          log("---sssssss ${widget.id}  ${widget.moduleid}");

          log("---sssssss the data is not found ");
          setState(() {});
        }
        log("---sssssss check society response $jsondecodes");
      } else {
        store = false;

        log("---sssssss check society response ${response.statusCode}");
        setState(() {});
      }
    } catch (e) {
      store = false;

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
  }

  Widget build(BuildContext context) {
    bool isLoggedIn = AuthHelper.isLoggedIn();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        width: MediaQuery.of(context).size.width,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage(Images.shopModuleBannerBg),
            fit: BoxFit.cover,
          ),
        ),
        child: const Column(
          children: [
            BadWeatherWidget(),
            BannerView(isFeatured: false),
            SizedBox(height: 12),
          ],
        ),
      ),

      const CategoryView(),
      Padding(
          padding: const EdgeInsets.all(8.0),
          child: scoietystores == null && store == true
              ? const Center(
                  child: CircularProgressIndicator(),
                )
              : SizedBox()),
      store == true
          ? Column(
              children: [
                const Text(
                  "Society Stores",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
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

      // isLoggedIn ? const VisitAgainView() : const SizedBox(),
      const MostPopularItemView(isFood: false, isShop: true),
      const FlashSaleViewWidget(),
      const MiddleSectionBannerView(),
      const HighlightWidget(),
      const PopularStoreView(),
      const BrandsViewWidget(),
      const SpecialOfferView(isFood: false, isShop: true),
      const ProductWithCategoriesView(fromShop: true),
      const JustForYouView(),
      // const TopOffersNearMe(),
      const FeaturedCategoriesView(),
      // const StoreWiseBannerView(),
      const ItemThatYouLoveView(
        forShop: true,
      ),
      const NewOnMartView(isShop: true, isPharmacy: false),
      const PromotionalBannerView(),
    ]);
  }
}
