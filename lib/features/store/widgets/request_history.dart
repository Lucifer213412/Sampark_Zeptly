import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:zapitly_store_at_door/features/store/widgets/request_order_model.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';

class RequestHistoryScreen extends StatefulWidget {
  final String? storeId;
  const RequestHistoryScreen({super.key,this.storeId});
  @override
  _RequestHistoryScreenState createState() => _RequestHistoryScreenState();
}

class _RequestHistoryScreenState extends State<RequestHistoryScreen> {
  final Dio _dio = Dio();
  List<Datum> _requestHistory = [];
  int _page = 1;
  final int _limit = 10;
  bool _isLoading = false;
  bool _hasMore = true;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _fetchRequestHistory();
    _scrollController.addListener(_scrollListener);
  }

  Future<void> _fetchRequestHistory() async {
    if (_isLoading || !_hasMore) return;

    setState(() => _isLoading = true);

    try {
      SharedPreferences sharedPreferences = await Get.find<SharedPreferences>();
      String? token = sharedPreferences.getString(AppConstants.token);

      final response = await _dio.get(
        "${AppConstants.baseUrl}${AppConstants.requesthistorylist}?store_id=${widget.storeId}",
        queryParameters: {
          "offset": _page,
          "limit": _limit,
          "page": _page,
        },
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
            "Content-Type": "application/json",
          },
        ),
      );

      if (response.statusCode == 200) {
        ListCouponModeldata listCouponModel =
            ListCouponModeldata.fromJson(response.data);

        setState(() {
          if (listCouponModel.data != null &&
              listCouponModel.data!.isNotEmpty) {
            _requestHistory.addAll(listCouponModel.data!);
            _page++;
          } else {
            _hasMore = false;
          }
        });
      }
    } catch (e) {
      print("Error fetching data: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _scrollListener() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 100) {
      _fetchRequestHistory();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Request History",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.green,
      ),
      body: SafeArea(
        child: _requestHistory.isEmpty && _isLoading
            ? const Center(
                child: CircularProgressIndicator()) // ✅ Initial loading
            : !_isLoading && _requestHistory.isEmpty
                ? const Center(
                    child: Text(
                      "No Request Found",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                  )
                : Column(
                    children: [
                      const SizedBox(
                        height: 20,
                      ),
                      Expanded(
                        child: GridView.builder(
                          controller: _scrollController,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            childAspectRatio: 0.9,
                          ),
                          itemCount: _requestHistory.length,
                          itemBuilder: (context, index) {
                            Datum item = _requestHistory[index];
                            return Card(
                              elevation: 20,
                              margin: const EdgeInsets.all(5),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  item.itemName != null &&
                                          item.itemName!.isNotEmpty
                                      ? const Center(
                                          child: Icon(Icons.shopping_bag,
                                              size: 75, color: Colors.green),
                                        )
                                      : item.attachment != null &&
                                              item.attachment!.isNotEmpty
                                          ? InkWell(
                                              onTap: () {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                        FullScreenImageViewer(
                                                      imageUrls: item
                                                          .attachment!
                                                          .map((e) =>
                                                              "${AppConstants.baseUrl}/storage/$e")
                                                          .toList(),
                                                      initialIndex: 0,
                                                    ),
                                                  ),
                                                );
                                              },
                                              child: ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                child: Image.network(
                                                  "${AppConstants.baseUrl}/storage/${item.attachment?[0]}",
                                                  fit: BoxFit.cover,
                                                  width: double.infinity,
                                                  height: 140,
                                                  errorBuilder: (context, error,
                                                          stackTrace) =>
                                                      const Icon(
                                                    Icons.image_not_supported,
                                                    size: 50,
                                                    color: Colors.red,
                                                  ),
                                                ),
                                              ))
                                          : const Icon(
                                              Icons.image_not_supported,
                                              size: 50,
                                              color: Colors.red),
                                  if (item.itemName != null &&
                                      item.itemName!.isNotEmpty)
                                    const Spacer(),
                                  if (item.itemName != null &&
                                      item.itemName!.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.all(4.0),
                                      child: Text(
                                        "Item Name: ${item.itemName}",
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  if (item.itemName != null &&
                                      item.itemName!.isNotEmpty)
                                    Text(
                                      "Quantity: ${item.qty ?? 'N/A'}",
                                      style: const TextStyle(
                                          fontSize: 12, color: Colors.grey),
                                    ),
                                  const SizedBox(height: 10),
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 8.0),
                                    child: Text(
                                      "Request Date: ${item.createdAt != null ? item.createdAt!.toIso8601String().split('T')[0] : 'N/A'}",
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  Text(
                                    "Request Status: ${item.orderStatus==null?"Not Seen":item.orderStatus}",                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.green,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      if (_isLoading && _hasMore && _requestHistory.isNotEmpty)
                        const Padding(
                          padding: EdgeInsets.all(12.0),
                          child: CircularProgressIndicator(), // ✅ Bottom loader
                        ),
                    ],
                  ),
      ),
    );
  }
}

class FullScreenImageViewer extends StatefulWidget {
  final List<String> imageUrls;
  final int initialIndex;

  const FullScreenImageViewer({
    Key? key,
    required this.imageUrls,
    this.initialIndex = 0,
  }) : super(key: key);

  @override
  State<FullScreenImageViewer> createState() => _FullScreenImageViewerState();
}

class _FullScreenImageViewerState extends State<FullScreenImageViewer> {
  late PageController _pageController;

  @override
  void initState() {
    _pageController = PageController(initialPage: widget.initialIndex);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: widget.imageUrls.length,
              itemBuilder: (context, index) {
                return Center(
                  child: Image.network(
                    widget.imageUrls[index],
                    fit: BoxFit.contain,
                    width: double.infinity,
                    height: double.infinity,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.broken_image,
                      color: Colors.white,
                      size: 60,
                    ),
                  ),
                );
              },
            ),
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                height: 40,
                width: 40,
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: Center(
                child: SmoothPageIndicator(
                  controller: _pageController,
                  count: widget.imageUrls.length,
                  effect: const ExpandingDotsEffect(
                    activeDotColor: Colors.purple,
                    dotColor: Colors.green,
                    dotHeight: 10,
                    dotWidth: 10,
                    spacing: 8,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
