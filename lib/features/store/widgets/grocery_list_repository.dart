import 'package:zapitly_store_at_door/features/store/widgets/grocery_list_model.dart';
import 'package:zapitly_store_at_door/features/store/widgets/grocery_list_repository_interface.dart';
import 'package:zapitly_store_at_door/features/store/widgets/grocery_services_list.dart';

class GroceryListRepository implements GroceryListRepositoryInterface {
  final GroceryListServices _groceryListServices = GroceryListServices();

  @override
  Future<void> storeOrderList(GroceryListModel groceryList) async {
    try {
      await _groceryListServices.storeOrderList(groceryList);
    } catch (e) {
      throw Exception('Failed to store order list: $e');
    }
  }

  @override
  Future<void> storeOrderListByAttachment(
      String filePath, String? storeId) async {
    try {
      await _groceryListServices.storeOrderListByAttachment(filePath, storeId);
    } catch (e) {
      throw Exception('Failed to store order list by attachment: $e');
    }
  }
}
