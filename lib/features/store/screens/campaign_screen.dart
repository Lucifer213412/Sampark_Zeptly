import 'dart:developer';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/features/item/controllers/campaign_controller.dart';
import 'package:zapitly_store_at_door/features/item/domain/models/basic_campaign_model.dart';
import 'package:zapitly_store_at_door/helper/date_converter.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/util/styles.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_image.dart';
import 'package:zapitly_store_at_door/common/widgets/footer_view.dart';
import 'package:zapitly_store_at_door/common/widgets/item_view.dart';
import 'package:zapitly_store_at_door/common/widgets/menu_drawer.dart';
import 'package:zapitly_store_at_door/common/widgets/web_menu_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CampaignScreen extends StatefulWidget {
  final BasicCampaignModel campaign;
  const CampaignScreen({super.key, required this.campaign});

  @override
  State<CampaignScreen> createState() => _CampaignScreenState();
}

class _CampaignScreenState extends State<CampaignScreen> {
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

  void fetchlatlong() async {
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

  var zoness;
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
    zoness = prefs?.getString('zoneid');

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
  @override
  void initState() {
    super.initState();
    fetchLatLng();
    fetchlatlong();

    Get.find<CampaignController>().getBasicCampaignDetails(widget.campaign.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ResponsiveHelper.isDesktop(context)
          ? WebMenuBar(
              lang: longitude,
              lat: latitude,
              num: "1",
              token: '${prefs?.getString(AppConstants.token)}',
              zones: zoness,
              address: prefs?.getString('name') ?? '',
            )
          : null,
      endDrawer: const MenuDrawer(),
      endDrawerEnableOpenDragGesture: false,
      backgroundColor: Theme.of(context).cardColor,
      body: GetBuilder<CampaignController>(builder: (campaignController) {
        return CustomScrollView(
          slivers: [
            ResponsiveHelper.isDesktop(context)
                ? SliverToBoxAdapter(
                    child: Container(
                      color: const Color(0xFF171A29),
                      padding: const EdgeInsets.symmetric(
                          horizontal: Dimensions.paddingSizeLarge,
                          vertical: Dimensions.paddingSizeExtraLarge),
                      alignment: Alignment.center,
                      child: Center(
                        child: SizedBox(
                          width: 1150,
                          child: Row(children: [
                            Expanded(
                              flex: 3,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(
                                    Dimensions.radiusSmall),
                                child: CustomImage(
                                  fit: BoxFit.cover,
                                  height: 200,
                                  width: 1150,
                                  image: '${widget.campaign.imageFullUrl}',
                                ),
                              ),
                            ),
                            Expanded(
                                flex: 2,
                                child: Container(
                                  // color: Colors.green,
                                  padding: const EdgeInsets.only(
                                      left: Dimensions.paddingSizeExtraLarge),
                                  child: campaignController.basicCampaign !=
                                          null
                                      ? Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              campaignController
                                                  .basicCampaign!.title!,
                                              style: robotoMedium.copyWith(
                                                  fontSize: Dimensions
                                                      .fontSizeOverLarge,
                                                  color: Colors.white),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(
                                                height: Dimensions
                                                    .paddingSizeDefault),
                                            Text(
                                              campaignController.basicCampaign!
                                                      .description ??
                                                  '',
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: robotoRegular.copyWith(
                                                  fontSize:
                                                      Dimensions.fontSizeLarge,
                                                  color: Theme.of(context)
                                                      .disabledColor),
                                            ),
                                            const SizedBox(
                                                height: Dimensions
                                                    .paddingSizeExtraLarge),
                                            campaignController.basicCampaign!
                                                        .startTime !=
                                                    null
                                                ? Row(children: [
                                                    Image.asset(
                                                        Images.announcement,
                                                        height: 15,
                                                        width: 15,
                                                        color: Colors.white),
                                                    const SizedBox(
                                                        width: Dimensions
                                                            .paddingSizeExtraSmall),
                                                    Text(
                                                        '${'campaign_schedule'.tr}:',
                                                        style: robotoRegular
                                                            .copyWith(
                                                          fontSize: Dimensions
                                                              .fontSizeExtraSmall,
                                                          color: Colors.white,
                                                        )),
                                                    const SizedBox(
                                                        width: Dimensions
                                                            .paddingSizeExtraSmall),
                                                    Text(
                                                      '${DateConverter.stringToLocalDateOnly(campaignController.basicCampaign!.availableDateStarts!)}'
                                                      ' - ${DateConverter.stringToLocalDateOnly(campaignController.basicCampaign!.availableDateEnds!)}',
                                                      style: robotoMedium.copyWith(
                                                          fontSize: Dimensions
                                                              .fontSizeExtraSmall,
                                                          color: Theme.of(
                                                                  context)
                                                              .primaryColor),
                                                    ),
                                                  ])
                                                : const SizedBox(),
                                            const SizedBox(
                                                height: Dimensions
                                                    .paddingSizeDefault),
                                            campaignController.basicCampaign!
                                                        .startTime !=
                                                    null
                                                ? Row(children: [
                                                    const Icon(
                                                        Icons
                                                            .access_time_filled,
                                                        size: 16,
                                                        color: Colors.white),
                                                    const SizedBox(
                                                        width: Dimensions
                                                            .paddingSizeExtraSmall),
                                                    Text('${'daily_time'.tr}:',
                                                        style: robotoRegular
                                                            .copyWith(
                                                          fontSize: Dimensions
                                                              .fontSizeExtraSmall,
                                                          color: Colors.white,
                                                        )),
                                                    const SizedBox(
                                                        width: Dimensions
                                                            .paddingSizeExtraSmall),
                                                    Text(
                                                      '${DateConverter.convertTimeToTime(campaignController.basicCampaign!.startTime!)}'
                                                      ' - ${DateConverter.convertTimeToTime(campaignController.basicCampaign!.endTime!)}',
                                                      style: robotoMedium.copyWith(
                                                          fontSize: Dimensions
                                                              .fontSizeExtraSmall,
                                                          color: Theme.of(
                                                                  context)
                                                              .primaryColor),
                                                    ),
                                                  ])
                                                : const SizedBox(),
                                            const SizedBox(
                                                height: Dimensions
                                                    .paddingSizeExtraSmall),
                                          ],
                                        )
                                      : const SizedBox(),
                                ))
                          ]),
                        ),
                      ),
                    ),
                  )
                : SliverAppBar(
                    expandedHeight: 140,
                    toolbarHeight: 50,
                    pinned: true,
                    floating: false,
                    backgroundColor: Colors.white,
                    leading: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Theme.of(context).primaryColor,
                      ),
                      child: IconButton(
                          icon: const Icon(Icons.chevron_left,
                              color: Colors.white),
                          onPressed: () => Get.back()),
                    ),
                    flexibleSpace: FlexibleSpaceBar(
                      // title: Text(
                      //   widget.campaign.title!,
                      //   style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge, color: Colors.black),
                      // ),
                      background: CustomImage(
                        fit: BoxFit.cover,
                        image: '${widget.campaign.imageFullUrl}',
                      ),
                    ),
                    actions: const [
                      SizedBox(),
                    ],
                  ),
            SliverToBoxAdapter(
                child: FooterView(
                    child: Container(
              width: Dimensions.webMaxWidth,
              padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(Dimensions.radiusExtraLarge)),
              ),
              child: Column(children: [
                campaignController.basicCampaign != null &&
                        !ResponsiveHelper.isDesktop(context)
                    ? Column(
                        children: [
                          Row(children: [
                            ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(Dimensions.radiusSmall),
                              child: CustomImage(
                                image:
                                    '${campaignController.basicCampaign!.imageFullUrl}',
                                height: 40,
                                width: 50,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: Dimensions.paddingSizeSmall),
                            Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  Text(
                                    campaignController.basicCampaign!.title!,
                                    style: robotoMedium.copyWith(
                                        fontSize: Dimensions.fontSizeLarge),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    campaignController
                                            .basicCampaign!.description ??
                                        '',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: robotoRegular.copyWith(
                                        fontSize: Dimensions.fontSizeSmall,
                                        color: Theme.of(context).disabledColor),
                                  ),
                                ])),
                          ]),
                          const SizedBox(
                              height: Dimensions.paddingSizeExtraSmall),
                          campaignController.basicCampaign!.startTime != null
                              ? Row(children: [
                                  Text('campaign_schedule'.tr,
                                      style: robotoRegular.copyWith(
                                        fontSize: Dimensions.fontSizeExtraSmall,
                                        color: Theme.of(context).disabledColor,
                                      )),
                                  const SizedBox(
                                      width: Dimensions.paddingSizeExtraSmall),
                                  Text(
                                    '${DateConverter.stringToLocalDateOnly(campaignController.basicCampaign!.availableDateStarts!)}'
                                    ' - ${DateConverter.stringToLocalDateOnly(campaignController.basicCampaign!.availableDateEnds!)}',
                                    style: robotoMedium.copyWith(
                                        fontSize: Dimensions.fontSizeExtraSmall,
                                        color: Theme.of(context).primaryColor),
                                  ),
                                ])
                              : const SizedBox(),
                          const SizedBox(
                              height: Dimensions.paddingSizeExtraSmall),
                          campaignController.basicCampaign!.startTime != null
                              ? Row(children: [
                                  Text('daily_time'.tr,
                                      style: robotoRegular.copyWith(
                                        fontSize: Dimensions.fontSizeExtraSmall,
                                        color: Theme.of(context).disabledColor,
                                      )),
                                  const SizedBox(
                                      width: Dimensions.paddingSizeExtraSmall),
                                  Text(
                                    '${DateConverter.convertTimeToTime(campaignController.basicCampaign!.startTime!)}'
                                    ' - ${DateConverter.convertTimeToTime(campaignController.basicCampaign!.endTime!)}',
                                    style: robotoMedium.copyWith(
                                        fontSize: Dimensions.fontSizeExtraSmall,
                                        color: Theme.of(context).primaryColor),
                                  ),
                                ])
                              : const SizedBox(),
                          const SizedBox(height: Dimensions.paddingSizeDefault),
                        ],
                      )
                    : ResponsiveHelper.isDesktop(context)
                        ? SizedBox(
                            width: 1150,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: Dimensions.paddingSizeSmall),
                              child: Text('store_list'.tr,
                                  style: robotoBold.copyWith(
                                    fontSize: Dimensions.fontSizeSmall,
                                  )),
                            ),
                          )
                        : const SizedBox(),
                ItemsView(
                  isStore: true,
                  items: null,
                  padding: EdgeInsets.zero,
                  stores: campaignController.basicCampaign?.store,
                ),
              ]),
            ))),
          ],
        );
      }),
    );
  }
}
