import 'package:flutter/material.dart';
import 'package:zapitly_store_at_door/features/store/widgets/grocery_list_model.dart';
import 'package:zapitly_store_at_door/features/store/widgets/grocery_list_repository_interface.dart';
import 'package:zapitly_store_at_door/features/store/widgets/grocery_services_list.dart';

class GroceryListRepository implements GroceryListRepositoryInterface {
  final GroceryListServices _groceryListServices = GroceryListServices();

  @override
  Future<void> storeOrderList(GroceryListModel groceryList,
      {BuildContext? context}) async {
    try {
      await _groceryListServices.storeOrderList(groceryList, context: context);
    } catch (e) {
      throw Exception('Failed to store order list: $e');
    }
  }

  @override
  Future<void> storeOrderListByAttachment(String filePath, String? storeId,
      {BuildContext? context}) async {
    try {
      await _groceryListServices.storeOrderListByAttachment(filePath, storeId,
          context: context);
    } catch (e) {
      throw Exception('Failed to store order list by attachment: $e');
    }
  }
}
