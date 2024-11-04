import 'package:grocery_app/features/grocery_list/domain/models/gorcery_list_model.dart';
import 'package:grocery_app/features/grocery_list/domain/services/grocery_list_services.dart';
import 'package:grocery_app/features/grocery_list/domain/repositories/grocery_list_repository_interface.dart';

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
