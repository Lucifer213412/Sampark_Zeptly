import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zapitly_store_at_door/features/cart/controllers/cart_controller.dart';
import 'package:zapitly_store_at_door/features/store/controllers/store_controller.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/styles.dart';
import 'package:zapitly_store_at_door/common/widgets/footer_view.dart';
import 'package:zapitly_store_at_door/common/widgets/item_view.dart';
import 'package:zapitly_store_at_door/common/widgets/paginated_list_view.dart';
import 'package:zapitly_store_at_door/common/widgets/veg_filter_widget.dart';
import 'package:zapitly_store_at_door/features/store/widgets/bottom_cart_widget.dart';
import 'package:zapitly_store_at_door/features/item/domain/models/item_model.dart'; // ✅ Correct import for 'Item'
import 'package:http/http.dart' as http;

class StoreItemSearchScreen extends StatefulWidget {
  final String? storeID;
  const StoreItemSearchScreen({super.key, required this.storeID});

  @override
  State<StoreItemSearchScreen> createState() => _StoreItemSearchScreenState();
}

class _StoreItemSearchScreenState extends State<StoreItemSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final http.Client _client = http.Client();
  Timer? _debounce;
  final Map<String, List<Item>> _cache = {}; // ✅ Change list type to 'Item'
  List<Item> _searchResults = [];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _debounce?.cancel();
    _client.close();
    super.dispose();
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      final query = _searchController.text.trim();
      if (query.isEmpty) {
        setState(() => _searchResults.clear());
        return;
      }

      if (_cache.containsKey(query)) {
        setState(() => _searchResults = _cache[query]!);
        return;
      }

      final results = await fetchElasticSearchSuggestions(query);
      setState(() {
        _searchResults = results;
        _cache[query] = results;
      });
    });
  }

  Future<List<Item>> fetchElasticSearchSuggestions(String query) async {
    if (query.isEmpty) return [];

    try {
      final headers = {
        'Accept': 'application/json',
        'latitude': '28.4455414',
        'longitude': '77.0430913',
        'zoneId': '[1]',
        'X-localization': 'en',
        'moduleId': '1',
        'Content-Type': 'application/json; charset=UTF-8',
      };

      final uri = Uri.parse(
        "${AppConstants.baseUrl}/api/v1/items/store-product?"
        "store_id=${widget.storeID}&category_id=0&offset=1&limit=10&type=all&search=$query",
      );

      final response = await _client.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        log("ElasticSearch Response: $data");

        return (data['products'] as List<dynamic>)
            .map<Item>((json) => Item.fromJson(json))
            .toList();
      } else {
        log("API Error: ${response.statusCode}");
        return [];
      }
    } catch (e) {
      log("Exception: $e");
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<StoreController>(builder: (storeController) {
      return Scaffold(
          appBar: PreferredSize(
            preferredSize: const Size(Dimensions.webMaxWidth, 60),
            child: Container(
              height: 60 + context.mediaQueryPadding.top,
              width: Dimensions.webMaxWidth,
              padding: EdgeInsets.only(top: context.mediaQueryPadding.top),
              color: Theme.of(context).cardColor,
              alignment: Alignment.center,
              child: SizedBox(
                  width: Dimensions.webMaxWidth,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: Dimensions.paddingSizeSmall,
                        vertical: Dimensions.paddingSizeSmall),
                    child: Row(children: [
                      IconButton(
                        onPressed: () => Get.back(),
                        icon: Icon(Icons.arrow_back_ios,
                            color: Theme.of(context).primaryColor),
                      ),
                      Expanded(
                          child: TextField(
                        controller: _searchController,
                        style: robotoRegular.copyWith(
                            fontSize: Dimensions.fontSizeLarge),
                        textInputAction: TextInputAction.search,
                        cursorColor: Theme.of(context).primaryColor,
                        textAlignVertical: TextAlignVertical.center,
                        decoration: InputDecoration(
                          hintText: 'search_item_in_store'.tr,
                          hintStyle: robotoRegular.copyWith(
                              fontSize: Dimensions.fontSizeLarge,
                              color: Theme.of(context).hintColor),
                          isDense: true,
                          contentPadding:
                              const EdgeInsets.all(Dimensions.paddingSizeSmall),
                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(Dimensions.radiusSmall),
                            borderSide: BorderSide(
                                color: Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.3),
                                width: 1),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(Dimensions.radiusSmall),
                            borderSide: BorderSide(
                                color: Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.3),
                                width: 1),
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(Icons.search,
                                color: Theme.of(context).hintColor, size: 25),
                            onPressed: () => Get.find<StoreController>()
                                .getStoreSearchItemList(
                              _searchController.text.trim(),
                              widget.storeID,
                              1,
                              Get.find<StoreController>().searchType,
                            ),
                          ),
                        ),
                        onSubmitted: (text) =>
                            Get.find<StoreController>().getStoreSearchItemList(
                          _searchController.text.trim(),
                          widget.storeID,
                          1,
                          Get.find<StoreController>().searchType,
                        ),
                      )),
                      const SizedBox(width: Dimensions.paddingSizeSmall),
                      VegFilterWidget(
                        type: storeController.searchText.isNotEmpty
                            ? storeController.searchType
                            : null,
                        onSelected: (String type) {
                          storeController.getStoreSearchItemList(
                              storeController.searchText,
                              widget.storeID,
                              1,
                              type);
                        },
                        fromAppBar: true,
                      )
                    ]),
                  )),
            ),
          ),
          body: SingleChildScrollView(
            controller: _scrollController,
            padding: ResponsiveHelper.isDesktop(context)
                ? null
                : const EdgeInsets.all(Dimensions.paddingSizeSmall),
            child: FooterView(
                child: SizedBox(
                    width: Dimensions.webMaxWidth,
                    child: PaginatedListView(
                      scrollController: _scrollController,
                      onPaginate: (int? offset) =>
                          storeController.getStoreSearchItemList(
                        storeController.searchText,
                        widget.storeID,
                        offset!,
                        storeController.searchType,
                      ),
                      totalSize:
                          storeController.storeSearchItemModel?.totalSize,
                      offset: storeController.storeSearchItemModel?.offset,
                      itemView: ItemsView(
                        isStore: false,
                        stores: null,
                        items: storeController.storeSearchItemModel?.items,
                        inStorePage: true,
                      ),
                    ))),
          ),
          bottomNavigationBar:
              GetBuilder<CartController>(builder: (cartController) {
            return cartController.cartList.isNotEmpty &&
                    !ResponsiveHelper.isDesktop(context)
                ? const BottomCartWidget()
                : const SizedBox();
          }));
    });
  }
}
