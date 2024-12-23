import 'dart:convert';
import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:http/http.dart' as http;
import 'package:zapitly_store_at_door/features/home/screens/modules/scoiety_stores_model.dart';
import 'package:zapitly_store_at_door/features/store/screens/store_screen.dart';
import 'package:zapitly_store_at_door/helper/route_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';

class AllMaketstoresui extends StatefulWidget {
  var id;
  var moduleid;
  var type;
  AllMaketstoresui({super.key, this.id, this.moduleid});

  @override
  State<AllMaketstoresui> createState() => _AllMaketstoresuiState();
}

class _AllMaketstoresuiState extends State<AllMaketstoresui> {
  @override
  Scoietystores? scoietystores;
  var store = false;
  var a = 1;
  void scoietystoresapi() async {
    try {
      // widget.id = 1;
      // widget.moduleid = 1;
      var response = await http.get(Uri.parse(
          "${AppConstants.baseUrl}${AppConstants.societystore}?place_id=${widget.id}&module_id=${widget.moduleid}"));
      log("verrrr ${AppConstants.baseUrl}${AppConstants.societystore}?place_id=${widget.id}&module_id=${widget.moduleid}");
      if (response.statusCode == 200) {
        a = 1;
        store = true;

        var jsondecodes = jsonDecode(response.body);
        log("---verr ${widget.id}  ${widget.moduleid}");
        if (jsondecodes['stores'][0]['name'] != null) {
          a = 1;
          log("---verr 33333333store ${store} ${a} ${widget.id}  ${widget.moduleid}");

          log("verr ${jsondecodes['stores'][0]['name']}");
          scoietystores =
              scoietystoresFromJson(jsonDecode(jsonEncode(response.body)));
          log("verr ${scoietystores}");

          store = true;
          setState(() {});
        } else {
          a = 2;
          store = false;
          log("---verr store ${store} ${a} ${widget.id}  ${widget.moduleid}");

          log("---verr the data is not found ");
          setState(() {});
        }
        log("---verr check society response $jsondecodes");
      } else {
        store = false;

        log("---verr check society response ${response.statusCode}");
        log("---verr check society response ${response.body}");

        setState(() {});
      }
    } catch (e) {
      store = false;
      a = 2;

      log("---verr the answers ${e}");
      setState(() {});
    }
  }

  @override
  void initState() {
    super.initState();
    scoietystoresapi();
  }

  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text("Market Stores"),
      ),
      body: SafeArea(
          child: Column(
        children: [
          Padding(
              padding: const EdgeInsets.all(8.0),
              child: scoietystores == null && store == true
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : SizedBox()),
          store == true || a == 1
              ? Expanded(
                  child: ListView.builder(
                      itemCount: scoietystores?.stores?.length ?? 0,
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
                              // height: 80,
                              // width: 80,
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
                )
              : SizedBox(
                  child: Align(
                      alignment: Alignment.center,
                      child: Text("No store in this scoiety")),
                ),
        ],
      )),
    );
  }
}
