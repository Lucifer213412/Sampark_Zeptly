import 'package:zapitly_store_at_door/features/store/widgets/grocery_list_model.dart';

abstract class GroceryListRepositoryInterface {
  Future<void> storeOrderList(GroceryListModel groceryList);
  Future<void> storeOrderListByAttachment(String filePath, String? storeId);
}
