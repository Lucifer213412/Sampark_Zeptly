import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_calendar/table_calendar.dart';

import 'package:zapitly_store_at_door/common/widgets/custom_app_bar.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_image.dart';
import 'package:zapitly_store_at_door/common/widgets/menu_drawer.dart';
import 'package:zapitly_store_at_door/features/chat/domain/models/chat_model.dart';
import 'package:zapitly_store_at_door/features/order/controllers/order_controller.dart';
import 'package:zapitly_store_at_door/features/order/domain/models/order_model.dart';
import 'package:zapitly_store_at_door/features/order/screens/order_details_screen.dart';
import 'package:zapitly_store_at_door/features/order/screens/subsmodel_ui.dart';
import 'package:zapitly_store_at_door/features/order/screens/subsmodel_ui.dart';
import 'package:zapitly_store_at_door/features/order/screens/subsmodel_ui.dart';
import 'package:zapitly_store_at_door/features/order/widgets/guest_track_order_input_view_widget.dart';
import 'package:zapitly_store_at_door/features/order/widgets/order_view_widget.dart';
import 'package:zapitly_store_at_door/helper/auth_helper.dart';
import 'package:zapitly_store_at_door/helper/date_converter.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/helper/route_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/styles.dart';
import 'package:intl/intl.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  OrderScreenState createState() => OrderScreenState();
}

class OrderScreenState extends State<OrderScreen>
    with TickerProviderStateMixin {
  TabController? _tabController;
  bool _isLoggedIn = AuthHelper.isLoggedIn();
  SharedPreferences? prefs;

  var idz, namez, latitude, longitude;
  Subsmodels? subsmodels = Subsmodels(orders: []);
  int _offset = 1; // Start with page 1
  final int _limit = 10; // Matches your example
  bool _isLoadingMore = false;
  bool _hasMoreData = true;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    fetchsubscription();
    fetchLatLng();

    _scrollController.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_hasMoreData && !_isLoadingMore) {
        fetchsubscription(isLoadMore: true);
      }
    });

    _tabController = TabController(length: 3, initialIndex: 0, vsync: this);
    initCall();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 100 &&
        !_isLoadingMore &&
        _hasMoreData) {
      fetchsubscription(isLoadMore: true);
    }
  }

  void initCall() {
    if (_isLoggedIn) {
      Get.find<OrderController>().getRunningOrders(
        1,
      );
      Get.find<OrderController>().getHistoryOrders(1);
    }
  }

  Future<Map<String, String?>> fetchFullLocation() async {
    prefs = await SharedPreferences.getInstance();
    return {
      'id': prefs?.getString('id'),
      'name': prefs?.getString('name'),
      'latitude': prefs?.getString('latitude'),
      'zoneid': prefs?.getString('zoneid'),
      'country': prefs?.getString('country'),
      'state': prefs?.getString('state'),
      'city': prefs?.getString('city'),
      'pincode': prefs?.getString('pincode'),
      'address': prefs?.getString('address'),
      'createdat': prefs?.getString('createdat'),
      'updatedAt': prefs?.getString('updatedAt'),
      'distance': prefs?.getString('distance'),
    };
  }

  void fetchLatLng() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    Map<String, String?> locationData = await fetchFullLocation();

    namez = locationData['name'];
    idz = locationData['id'];
    latitude = prefs.getString('latitude');
    longitude = prefs.getString('longitude');

    setState(() {});
  }

  var usefilter = false;
  var dataloading = false;

  Future<void> fetchsubscription(
      {bool isLoadMore = false, usefilter, var formdate, var todate}) async {
    if (_isLoadingMore || (!_hasMoreData && isLoadMore)) return;

    setState(() => _isLoadingMore = true);
    setState(() {
      dataloading = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppConstants.token);
      var uri;
      if (usefilter == true) {
        log("the api is runing");
        uri = Uri.parse(
          'https://qa.shigmo.com/shigmo-backend/api/v1/customer/order/subscription-orders?offset=$_offset&limit=$_limit&filter=custom&from=${formdate}&to=${todate}',
        );
      } else {
        uri = Uri.parse(
          'https://qa.shigmo.com/shigmo-backend/api/v1/customer/order/subscription-orders?offset=$_offset&limit=$_limit',
        );
      }

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'latitude': '28.4455414',
          'longitude': '77.0430913',
          'zoneId': '[1]',
          'X-localization': 'en',
          'moduleId': '1',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      log("the the api is runing response ${response.body}");
      if (response.statusCode == 200) {
        final newData = subsmodelsFromJson(response.body);
        final newOrders = newData.orders ?? [];

        if (isLoadMore) {
          if (newOrders.isNotEmpty) {
            setState(() {
              subsmodels?.orders?.addAll(newOrders);
              subsmodels = Subsmodels(orders: List.from(subsmodels!.orders!));
              _offset += 1; // Increment by 1 for next page
            });
          } else {
            setState(() => _hasMoreData = false);
          }
        } else {
          setState(() {
            subsmodels = newData;
            _offset = 2; // Since first page has already been loaded
            // Optional: Use total_size to decide _hasMoreData more accurately
            _hasMoreData = (newData.totalSize ?? 0) > newOrders.length;
          });
        }
        setState(() {
          dataloading = false;
        });
      } else {
        setState(() {
          dataloading = false;
        });
        debugPrint('❌ Failed: ${response.statusCode}');
      }
    } catch (e, s) {
      setState(() {
        dataloading = false;
      });
      debugPrint('❌ Exception: $e\n$s');
    } finally {
      setState(() {
        dataloading = false;
      });
      setState(() => _isLoadingMore = false);
    }
  }

  void showSimpleFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: Colors.white,
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Select Filter',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              const SizedBox(height: 20),
              _buildSimpleButton(context, 'All'),
              _buildSimpleButton(context, 'Monthly'),
              _buildSimpleButton(context, 'Custom'),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  var labelshow = 'All';
  // yeh mera date show krega

  Future<void> showCustomRangeDialog(BuildContext context) async {
    DateTime? startDate;
    DateTime? endDate;
    DateTime focusedDay = DateTime.now();
    final firstDay = DateTime.now().subtract(const Duration(days: 180));
    final lastDay = DateTime.now();

    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios),
                    onPressed: () {
                      final previousMonth =
                          DateTime(focusedDay.year, focusedDay.month - 1, 1);
                      if (!previousMonth.isBefore(firstDay)) {
                        setState(() {
                          focusedDay = previousMonth;
                        });
                      }
                    },
                  ),
                  Text(
                    DateFormat.yMMMM().format(focusedDay),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_forward_ios),
                    onPressed: () {
                      final nextMonth =
                          DateTime(focusedDay.year, focusedDay.month + 1, 1);
                      if (!nextMonth.isAfter(lastDay)) {
                        setState(() {
                          focusedDay = nextMonth;
                        });
                      }
                    },
                  ),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TableCalendar(
                      firstDay: firstDay,
                      lastDay: lastDay,
                      focusedDay: focusedDay,
                      calendarFormat: CalendarFormat.month,
                      headerVisible: false,
                      availableGestures: AvailableGestures.none,
                      onPageChanged: (newFocusedDay) {
                        setState(() {
                          focusedDay = newFocusedDay;
                        });
                      },
                      calendarStyle: CalendarStyle(
                        rangeHighlightColor: Colors.blue.shade100,
                        rangeStartDecoration: const BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                        ),
                        rangeEndDecoration: const BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                        ),
                        todayDecoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          shape: BoxShape.circle,
                        ),
                      ),
                      selectedDayPredicate: (day) =>
                          isSameDay(startDate, day) || isSameDay(endDate, day),
                      rangeStartDay: startDate,
                      rangeEndDay: endDate,
                      onDaySelected: (selectedDay, _) {
                        setState(() {
                          focusedDay = selectedDay;

                          if (startDate == null || endDate != null) {
                            startDate = selectedDay;
                            endDate = null;
                          } else {
                            if (selectedDay.isBefore(startDate!)) {
                              startDate = selectedDay;
                            } else {
                              final difference =
                                  selectedDay.difference(startDate!).inDays + 1;
                              if (difference <= 30) {
                                endDate = selectedDay;
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("Maximum range is 30 days."),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            }
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    if (startDate != null)
                      Text(
                        endDate != null
                            ? "Selected: ${DateFormat('yyyy-MM-dd').format(startDate!)} → ${DateFormat('yyyy-MM-dd').format(endDate!)}"
                            : "Start: ${DateFormat('yyyy-MM-dd').format(startDate!)}",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text("Cancel"),
                ),
                TextButton(
                  onPressed: () {
                    if (startDate != null && endDate != null) {
                      print(
                          "Start: ${DateFormat('yyyy-MM-dd').format(startDate!)}");
                      print(
                          "End:   ${DateFormat('yyyy-MM-dd').format(endDate!)}");
                      Navigator.of(context).pop();
                      labelshow = 'Custom';
                      setState(() {});
                      fetchsubscription(
                          usefilter: true,
                          formdate: DateFormat('yyyy-MM-dd').format(startDate!),
                          todate: DateFormat('yyyy-MM-dd').format(endDate!),
                          isLoadMore: false);

                      Get.find<OrderController>().getHistoryOrders(
                        1,
                        formdate: DateFormat('yyyy-MM-dd').format(startDate!),
                        usefilter: true,
                        todate: DateFormat('yyyy-MM-dd').format(endDate!),
                      );

                      Get.find<OrderController>().getRunningOrders(
                        1,
                        formdate: DateFormat('yyyy-MM-dd').format(startDate!),
                        usefilter: true,
                        todate: DateFormat('yyyy-MM-dd').format(endDate!),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content:
                              Text("Please select both start and end dates."),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  child: const Text("Apply"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  final now = DateTime.now(); // ✅ Define current date
  // yeh mera month show krega

  void showLastSixMonthsGridDialog(BuildContext context) {
    final now = DateTime.now();
    final dateFormatter = DateFormat('yyyy-MM-dd');

    final List<DateTime> lastSixMonthDates = List.generate(6, (index) {
      return DateTime(now.year, now.month - index - 1, 1); // 1st of each month
    }).reversed.toList();

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Last 6 Months',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                GridView.builder(
                  shrinkWrap: true,
                  itemCount: lastSixMonthDates.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 3,
                  ),
                  itemBuilder: (context, index) {
                    final date = lastSixMonthDates[index];
                    final formattedMonth = DateFormat('MMMM yyyy').format(date);

                    return InkWell(
                      onTap: () {
                        final startDate = DateTime(date.year, date.month, 1);
                        final endDate = DateTime(
                            date.year, date.month + 1, 0); // last date of month

                        final String start = dateFormatter.format(startDate);
                        final String end = dateFormatter.format(endDate);

                        print(
                            'the api is runing Selected Month: $formattedMonth');
                        print('the api is runing Start Date: $start');
                        print('the api is runing End Date start: $end');
                        labelshow = 'Monthly';
                        setState(() {});
                        fetchsubscription(
                            usefilter: true,
                            formdate: start,
                            todate: end,
                            isLoadMore: false);
                        Get.find<OrderController>().getHistoryOrders(
                          1,
                          formdate: DateFormat('yyyy-MM-dd').format(startDate!),
                          usefilter: true,
                          todate: DateFormat('yyyy-MM-dd').format(endDate!),
                        );
                        Get.find<OrderController>().getRunningOrders(
                          1,
                          formdate: DateFormat('yyyy-MM-dd').format(startDate!),
                          usefilter: true,
                          todate: DateFormat('yyyy-MM-dd').format(endDate!),
                        );
                        // You can now assign them to variables or use them
                        Navigator.pop(context); // optionally close the dialog
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 4,
                              offset: Offset(2, 2),
                            )
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          formattedMonth,
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSimpleButton(BuildContext context, String label) {
    return Container(
      width: double.infinity,
      // margin: const EdgeInsets.only(bottom: 12),
      child: ElevatedButton(
        onPressed: () {
          Navigator.pop(context);
          if (label == 'Monthly') {
            showLastSixMonthsGridDialog(context);
          } else if (label == 'Custom') {
            showCustomRangeDialog(context);
          } else {
            Get.find<OrderController>().getRunningOrders(
              1,
            );
            Get.find<OrderController>().getHistoryOrders(1);

            fetchsubscription(usefilter: false, isLoadMore: false);
            labelshow = 'All';
            setState(() {});
          }
          print('$label selected');
        },
        style: ElevatedButton.styleFrom(
          foregroundColor: Colors.white,
          backgroundColor: Colors.green,
          padding: const EdgeInsets.symmetric(vertical: 0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(label, style: const TextStyle(fontSize: 16)),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _isLoggedIn = AuthHelper.isLoggedIn();
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: ResponsiveHelper.isDesktop(context)
          ? CustomAppBar(
              lang: longitude,
              lat: latitude,
              address: prefs?.getString('name') ?? 'your_location',
              title: 'my_orders'.tr,
              backButton: ResponsiveHelper.isDesktop(context),
            )
          : AppBar(
              title: Text('my_orders'.tr,
                  style: robotoMedium.copyWith(
                      fontSize: Dimensions.fontSizeLarge,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).textTheme.bodyLarge!.color)),
              centerTitle: true,
              actions: [
                InkWell(
                    onTap: () async {
                      showSimpleFilterBottomSheet(context);
                    },
                    child: const Icon(Icons.more_vert)),
                const SizedBox(
                  width: 10,
                  height: 10,
                )
              ],
            ),
      // endDrawer: const MenuDrawer(),
      endDrawerEnableOpenDragGesture: false,
      body: GetBuilder<OrderController>(
        builder: (orderController) {
          return _isLoggedIn
              ? Column(
                  children: [
                    // Align(
                    //     alignment: Alignment.topLeft,
                    //     child: Text("       $labelshow Orders")),
                    Container(
                      color: ResponsiveHelper.isDesktop(context)
                          ? Theme.of(context).primaryColor.withOpacity(0.1)
                          : Colors.transparent,
                      child: Column(
                        children: [
                          if (ResponsiveHelper.isDesktop(context))
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.only(
                                    top: Dimensions.paddingSizeSmall),
                                child:
                                    Text('my_orders'.tr, style: robotoMedium),
                              ),
                            ),
                          Center(
                            child: SizedBox(
                              width: Dimensions.webMaxWidth,
                              child: Align(
                                alignment: ResponsiveHelper.isDesktop(context)
                                    ? Alignment.centerLeft
                                    : Alignment.center,
                                child: Container(
                                  width: ResponsiveHelper.isDesktop(context)
                                      ? 400
                                      : Dimensions.webMaxWidth,
                                  color: ResponsiveHelper.isDesktop(context)
                                      ? Colors.transparent
                                      : Theme.of(context).cardColor,
                                  child: TabBar(
                                    controller: _tabController,
                                    indicatorColor:
                                        Theme.of(context).primaryColor,
                                    indicatorWeight: 3,
                                    labelColor: Theme.of(context).primaryColor,
                                    unselectedLabelColor:
                                        Theme.of(context).disabledColor,
                                    unselectedLabelStyle:
                                        robotoRegular.copyWith(
                                      fontSize: Dimensions.fontSizeSmall,
                                    ),
                                    labelStyle: robotoBold.copyWith(
                                      fontSize: Dimensions.fontSizeSmall,
                                    ),
                                    tabs: [
                                      Tab(text: 'running'.tr),
                                      Tab(text: 'history'.tr),
                                      const Tab(text: 'Subscription'),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          const OrderViewWidget(isRunning: true),
                          const OrderViewWidget(isRunning: false),
                          dataloading == true
                              ? const Center(
                                  child: CircularProgressIndicator(
                                  color: Colors.green,
                                ))
                              : subsmodels?.orders != null &&
                                      subsmodels!.orders!.isNotEmpty
                                  ? Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 50),
                                      child: ListView.builder(
                                        controller: _scrollController,
                                        itemCount: subsmodels!.orders!.length +
                                            (_hasMoreData ? 1 : 0),
                                        itemBuilder: (context, index) {
                                          if (index ==
                                              subsmodels!.orders!.length) {
                                            return const Padding(
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 16),
                                              child: Center(
                                                  // child:
                                                  //     CircularProgressIndicator()
                                                  ),
                                            );
                                          }

                                          final order =
                                              subsmodels!.orders![index];
                                          return InkWell(
                                            onTap: () async {
                                              final order =
                                                  subsmodels!.orders![index];

                                              Get.toNamed(
                                                RouteHelper
                                                    .getOrderDetailsRoute(
                                                        order.id),
                                                arguments: OrderDetailsScreen(
                                                  orderId: order.id,
                                                  orderModel: OrderModel(
                                                    id: order.id,
                                                    orderType: order.orderType,
                                                    prescriptionOrder: false,
                                                    createdAt: order.createdAt,
                                                    paymentStatus:
                                                        order.paymentStatus,
                                                    orderStatus:
                                                        order.orderStatus,
                                                    detailsCount:
                                                        order.detailsCount,
                                                    moduleType:
                                                        order.moduleType,
                                                  ),
                                                ),
                                              );
                                            },
                                            child: Container(
                                              // margin: const EdgeInsets.symmetric(
                                              //     horizontal: 16, vertical: 8),
                                              padding: const EdgeInsets.all(12),
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        Dimensions.radiusSmall),
                                                color:
                                                    Theme.of(context).cardColor,
                                                boxShadow: const [
                                                  BoxShadow(
                                                    color: Colors.black12,
                                                    blurRadius: 4,
                                                    offset: Offset(0, 2),
                                                  ),
                                                ],
                                              ),
                                              child: Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            Dimensions
                                                                .radiusSmall),
                                                    child: CustomImage(
                                                      image: order.store
                                                              ?.logoFullUrl ??
                                                          "",
                                                      height: ResponsiveHelper
                                                              .isDesktop(
                                                                  context)
                                                          ? 80
                                                          : 60,
                                                      width: ResponsiveHelper
                                                              .isDesktop(
                                                                  context)
                                                          ? 80
                                                          : 60,
                                                      fit: BoxFit.cover,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .spaceBetween,
                                                          children: [
                                                            // Order ID and Date
                                                            Column(
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .start,
                                                              children: [
                                                                Text(
                                                                  'Order ID: ${order.id}',
                                                                  style: robotoMedium
                                                                      .copyWith(
                                                                    fontSize:
                                                                        Dimensions
                                                                            .fontSizeSmall,
                                                                  ),
                                                                ),
                                                                const SizedBox(
                                                                    height: 4),
                                                                Text(
                                                                  DateConverter
                                                                      .dateTimeStringToDateTime(
                                                                          order.createdAt ??
                                                                              ""),
                                                                  style: robotoRegular
                                                                      .copyWith(
                                                                    color: Theme.of(
                                                                            context)
                                                                        .disabledColor,
                                                                    fontSize:
                                                                        Dimensions
                                                                            .fontSizeSmall,
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                            // Order Status & Frequency
                                                            Column(
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .start,
                                                              children: [
                                                                Container(
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .symmetric(
                                                                    horizontal:
                                                                        Dimensions
                                                                            .paddingSizeSmall,
                                                                    vertical:
                                                                        Dimensions
                                                                            .paddingSizeExtraSmall,
                                                                  ),
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    borderRadius:
                                                                        BorderRadius.circular(
                                                                            Dimensions.radiusSmall),
                                                                    color: Theme.of(
                                                                            context)
                                                                        .primaryColor
                                                                        .withOpacity(
                                                                            0.1),
                                                                  ),
                                                                  child: Text(
                                                                    order.orderStatus ??
                                                                        '',
                                                                    style: robotoMedium
                                                                        .copyWith(
                                                                      fontSize:
                                                                          Dimensions
                                                                              .fontSizeExtraSmall,
                                                                      color: Theme.of(
                                                                              context)
                                                                          .primaryColor,
                                                                    ),
                                                                  ),
                                                                ),
                                                                const SizedBox(
                                                                    height: 4),
                                                                Container(
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .symmetric(
                                                                    horizontal:
                                                                        Dimensions
                                                                            .paddingSizeSmall,
                                                                    vertical:
                                                                        Dimensions
                                                                            .paddingSizeExtraSmall,
                                                                  ),
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    borderRadius:
                                                                        BorderRadius.circular(
                                                                            Dimensions.radiusSmall),
                                                                    color: Theme.of(
                                                                            context)
                                                                        .primaryColor
                                                                        .withOpacity(
                                                                            0.1),
                                                                  ),
                                                                  child: Text(
                                                                    order.subscription
                                                                            ?.frequency ??
                                                                        'Deleted by user',
                                                                    style: robotoMedium
                                                                        .copyWith(
                                                                      fontSize:
                                                                          Dimensions
                                                                              .fontSizeExtraSmall,
                                                                      color: Theme.of(
                                                                              context)
                                                                          .primaryColor,
                                                                    ),
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ],
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    )
                                  : Center(
                                      child: Text('No subscriptions found',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium),
                                    ),
                        ],
                      ),
                    ),
                  ],
                )
              : const GuestTrackOrderInputViewWidget();
        },
      ),
    );
  }
}
