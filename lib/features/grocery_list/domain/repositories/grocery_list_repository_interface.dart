import 'package:grocery_app/features/grocery_list/domain/models/gorcery_list_model.dart';

abstract class GroceryListRepositoryInterface {
  Future<void> storeOrderList(GroceryListModel groceryList);
  Future<void> storeOrderListByAttachment(String filePath, String? storeId);
}
