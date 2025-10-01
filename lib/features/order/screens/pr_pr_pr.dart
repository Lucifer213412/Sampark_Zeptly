// import 'dart:convert';
// import 'dart:developer';

// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';

// import 'package:zapitly_store_at_door/common/widgets/custom_app_bar.dart';
// import 'package:zapitly_store_at_door/common/widgets/custom_image.dart';
// import 'package:zapitly_store_at_door/common/widgets/menu_drawer.dart';
// import 'package:zapitly_store_at_door/features/order/controllers/order_controller.dart';
// import 'package:zapitly_store_at_door/features/order/screens/subsmodel_ui.dart';
// import 'package:zapitly_store_at_door/features/order/widgets/guest_track_order_input_view_widget.dart';
// import 'package:zapitly_store_at_door/features/order/widgets/order_view_widget.dart';
// import 'package:zapitly_store_at_door/helper/auth_helper.dart';
// import 'package:zapitly_store_at_door/helper/date_converter.dart';
// import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
// import 'package:zapitly_store_at_door/util/app_constants.dart';
// import 'package:zapitly_store_at_door/util/dimensions.dart';
// import 'package:zapitly_store_at_door/util/styles.dart';

// class OrderScreen extends StatefulWidget {
//   const OrderScreen({super.key});

//   @override
//   OrderScreenState createState() => OrderScreenState();
// }

// class OrderScreenState extends State<OrderScreen>
//     with TickerProviderStateMixin {
//   TabController? _tabController;
//   bool _isLoggedIn = AuthHelper.isLoggedIn();
//   SharedPreferences? prefs;

//   var idz, namez, latitude, longitude;
//   Subsmodels? subsmodels = Subsmodels(orders: []);
//   int _offset = 0;
//   final int _limit = 10;
//   bool _isLoadingMore = false;
//   bool _hasMoreData = true;
//   final ScrollController _scrollController = ScrollController();

//   @override
//   void initState() {
//     super.initState();
//     fetchLatLng();

//     _scrollController.addListener(_onScroll);

//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       // if (_hasMoreData && !_isLoadingMore) {
//       fetchsubscription(isLoadMore: false);
//       // }
//     });

//     _tabController = TabController(length: 3, initialIndex: 0, vsync: this);
//     initCall();
//   }

//   void _onScroll() {
//     if (_scrollController.position.pixels >=
//             _scrollController.position.maxScrollExtent - 100 &&
//         !_isLoadingMore &&
//         _hasMoreData) {
//       fetchsubscription(isLoadMore: true);
//     }
//   }

//   void initCall() {
//     if (_isLoggedIn) {
//       Get.find<OrderController>().getRunningOrders(1);
//       Get.find<OrderController>().getHistoryOrders(1);
//     }
//   }

//   Future<Map<String, String?>> fetchFullLocation() async {
//     prefs = await SharedPreferences.getInstance();
//     return {
//       'id': prefs?.getString('id'),
//       'name': prefs?.getString('name'),
//       'latitude': prefs?.getString('latitude'),
//       'zoneid': prefs?.getString('zoneid'),
//       'country': prefs?.getString('country'),
//       'state': prefs?.getString('state'),
//       'city': prefs?.getString('city'),
//       'pincode': prefs?.getString('pincode'),
//       'address': prefs?.getString('address'),
//       'createdat': prefs?.getString('createdat'),
//       'updatedAt': prefs?.getString('updatedAt'),
//       'distance': prefs?.getString('distance'),
//     };
//   }

//   void fetchLatLng() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     Map<String, String?> locationData = await fetchFullLocation();

//     namez = locationData['name'];
//     idz = locationData['id'];
//     latitude = prefs.getString('latitude');
//     longitude = prefs.getString('longitude');

//     setState(() {});
//   }

//   Future<void> fetchsubscription({bool isLoadMore = false}) async {
//     if (_isLoadingMore || (!_hasMoreData && isLoadMore)) return;

//     setState(() => _isLoadingMore = true);

//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final token = prefs.getString(AppConstants.token);

//       final uri = Uri.parse(
//         'https://qa.shigmo.com/shigmo-backend/api/v1/customer/order/subscription-orders?offset=$_offset&limit=$_limit',
//       );

//       print(
//           'the api of pagination response Fetching: offset=$_offset, limit=$_limit');

//       final response = await http.get(
//         uri,
//         headers: {
//           'Content-Type': 'application/json',
//           'latitude': latitude ?? '28.4455414',
//           'longitude': longitude ?? '77.0430913',
//           'zoneId': '[1]',
//           'X-localization': 'en',
//           'moduleId': '1',
//           'Accept': 'application/json',
//           'Authorization': 'Bearer $token',
//         },
//       );
//       log("the api of pagination response ${response.body}");

//       if (response.statusCode == 200) {
//         final Map<String, dynamic> responseData = json.decode(response.body);
//         final totalSize =
//             int.tryParse(responseData['total_size'].toString()) ?? 0;

//         final newData = subsmodelsFromJson(response.body);
//         final newOrders = newData.orders ?? [];

//         setState(() {
//           if (isLoadMore) {
//             subsmodels?.orders?.addAll(newOrders);
//           } else {
//             subsmodels = newData;
//           }

//           // 👇🏽 Update offset by _limit instead of newOrders.length
//           _offset += _limit;

//           final currentLength = subsmodels?.orders?.length ?? 0;
//           _hasMoreData = currentLength < totalSize;
//         });
//       } else {
//         debugPrint('❌ Failed to fetch: ${response.statusCode}');
//       }
//     } catch (e, s) {
//       debugPrint('❌ Exception: $e\n$s');
//     } finally {
//       setState(() => _isLoadingMore = false);
//     }
//   }

//   void dispose() {
//     _scrollController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     _isLoggedIn = AuthHelper.isLoggedIn();
//     return Scaffold(
//       backgroundColor: Theme.of(context).colorScheme.surface,
//       appBar: CustomAppBar(
//         lang: longitude,
//         lat: latitude,
//         address: prefs?.getString('name') ?? 'your_location',
//         title: 'my_orders'.tr,
//         backButton: ResponsiveHelper.isDesktop(context),
//       ),
//       endDrawer: const MenuDrawer(),
//       endDrawerEnableOpenDragGesture: false,
//       body: GetBuilder<OrderController>(
//         builder: (orderController) {
//           return _isLoggedIn
//               ? Column(
//                   children: [
//                     Container(
//                       color: ResponsiveHelper.isDesktop(context)
//                           ? Theme.of(context).primaryColor.withOpacity(0.1)
//                           : Colors.transparent,
//                       child: Column(
//                         children: [
//                           if (ResponsiveHelper.isDesktop(context))
//                             Center(
//                               child: Padding(
//                                 padding: const EdgeInsets.only(
//                                     top: Dimensions.paddingSizeSmall),
//                                 child:
//                                     Text('my_orders'.tr, style: robotoMedium),
//                               ),
//                             ),
//                           Center(
//                             child: SizedBox(
//                               width: Dimensions.webMaxWidth,
//                               child: Align(
//                                 alignment: ResponsiveHelper.isDesktop(context)
//                                     ? Alignment.centerLeft
//                                     : Alignment.center,
//                                 child: Container(
//                                   width: ResponsiveHelper.isDesktop(context)
//                                       ? 300
//                                       : Dimensions.webMaxWidth,
//                                   color: ResponsiveHelper.isDesktop(context)
//                                       ? Colors.transparent
//                                       : Theme.of(context).cardColor,
//                                   child: TabBar(
//                                     controller: _tabController,
//                                     indicatorColor:
//                                         Theme.of(context).primaryColor,
//                                     indicatorWeight: 3,
//                                     labelColor: Theme.of(context).primaryColor,
//                                     unselectedLabelColor:
//                                         Theme.of(context).disabledColor,
//                                     unselectedLabelStyle:
//                                         robotoRegular.copyWith(
//                                       fontSize: Dimensions.fontSizeSmall,
//                                     ),
//                                     labelStyle: robotoBold.copyWith(
//                                       fontSize: Dimensions.fontSizeSmall,
//                                     ),
//                                     tabs: [
//                                       Tab(text: 'running'.tr),
//                                       Tab(text: 'history'.tr),
//                                       const Tab(text: 'Subscription'),
//                                     ],
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     Expanded(
//                       child: TabBarView(
//                         controller: _tabController,
//                         children: [
//                           const OrderViewWidget(isRunning: true),
//                           const OrderViewWidget(isRunning: false),
//                           subsmodels?.orders != null &&
//                                   subsmodels!.orders!.isNotEmpty
//                               ? Padding(
//                                   padding: const EdgeInsets.only(bottom: 100),
//                                   child: ListView.builder(
//                                     controller: _scrollController,
//                                     itemCount: subsmodels!.orders!.length +
//                                         (_isLoadingMore ? 1 : 0),
//                                     itemBuilder: (context, index) {
//                                       if (index == subsmodels!.orders!.length) {
//                                         return const Padding(
//                                           padding: EdgeInsets.symmetric(
//                                               vertical: 16),
//                                           child: Center(
//                                               child:
//                                                   CircularProgressIndicator()),
//                                         );
//                                       }

//                                       final order = subsmodels!.orders![index];
//                                       return Container(
//                                         margin: const EdgeInsets.symmetric(
//                                             horizontal: 16, vertical: 8),
//                                         padding: const EdgeInsets.all(12),
//                                         decoration: BoxDecoration(
//                                           borderRadius: BorderRadius.circular(
//                                               Dimensions.radiusSmall),
//                                           color: Theme.of(context).cardColor,
//                                           boxShadow: const [
//                                             BoxShadow(
//                                               color: Colors.black12,
//                                               blurRadius: 4,
//                                               offset: Offset(0, 2),
//                                             ),
//                                           ],
//                                         ),
//                                         child: Row(
//                                           children: [
//                                             ClipRRect(
//                                               borderRadius:
//                                                   BorderRadius.circular(
//                                                       Dimensions.radiusSmall),
//                                               // child: CustomImage(
//                                               //   image:
//                                               //       order.store?.logoFullUrl ??
//                                               //           '',
//                                               //   height:
//                                               //       ResponsiveHelper.isDesktop(
//                                               //               context)
//                                               //           ? 80
//                                               //           : 60,
//                                               //   width:
//                                               //       ResponsiveHelper.isDesktop(
//                                               //               context)
//                                               //           ? 80
//                                               //           : 60,
//                                               //   fit: BoxFit.cover,
//                                               // ),
//                                             ),
//                                             const SizedBox(width: 12),
//                                             Expanded(
//                                               child: Column(
//                                                 crossAxisAlignment:
//                                                     CrossAxisAlignment.start,
//                                                 children: [
//                                                   Row(
//                                                     mainAxisAlignment:
//                                                         MainAxisAlignment
//                                                             .spaceBetween,
//                                                     children: [
//                                                       Text(
//                                                         'Order ID: ${order.id}',
//                                                         style: robotoMedium
//                                                             .copyWith(
//                                                           fontSize: Dimensions
//                                                               .fontSizeSmall,
//                                                         ),
//                                                       ),
//                                                       Container(
//                                                         padding:
//                                                             const EdgeInsets
//                                                                 .symmetric(
//                                                           horizontal: Dimensions
//                                                               .paddingSizeSmall,
//                                                           vertical: Dimensions
//                                                               .paddingSizeExtraSmall,
//                                                         ),
//                                                         decoration:
//                                                             BoxDecoration(
//                                                           borderRadius: BorderRadius
//                                                               .circular(Dimensions
//                                                                   .radiusSmall),
//                                                           color: Theme.of(
//                                                                   context)
//                                                               .primaryColor
//                                                               .withOpacity(0.1),
//                                                         ),
//                                                         child: Text(
//                                                           order.orderStatus ??
//                                                               '',
//                                                           style: robotoMedium
//                                                               .copyWith(
//                                                             fontSize: Dimensions
//                                                                 .fontSizeExtraSmall,
//                                                             color: Theme.of(
//                                                                     context)
//                                                                 .primaryColor,
//                                                           ),
//                                                         ),
//                                                       )
//                                                     ],
//                                                   ),
//                                                   const SizedBox(height: 4),
//                                                   // Text(
//                                                   //   DateConverter
//                                                   //       .dateTimeStringToDateTime(
//                                                   //           order.createdAt ??
//                                                   //               ""),
//                                                   //   style:
//                                                   //       robotoRegular.copyWith(
//                                                   //     color: Theme.of(context)
//                                                   //         .disabledColor,
//                                                   //     fontSize: Dimensions
//                                                   //         .fontSizeSmall,
//                                                   //   ),
//                                                   // ),
//                                                 ],
//                                               ),
//                                             )
//                                           ],
//                                         ),
//                                       );
//                                     },
//                                   ),
//                                 )
//                               : Center(
//                                   child: Text('No subscriptions found',
//                                       style: Theme.of(context)
//                                           .textTheme
//                                           .bodyMedium),
//                                 ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 )
//               : const GuestTrackOrderInputViewWidget();
//         },
//       ),
//     );
//   }
// }
