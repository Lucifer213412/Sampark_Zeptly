import 'dart:convert';
import 'package:grocery_app/features/grocery_list/domain/models/gorcery_list_model.dart';
import 'package:grocery_app/helper/module_helper.dart';
import 'package:http/http.dart' as http;
import 'package:grocery_app/features/grocery_list/domain/services/grocery_list_services_interface.dart';
import 'package:grocery_app/util/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GroceryListServices implements GroceryListServicesInterface {
  @override
  Future<void> storeOrderList(GroceryListModel groceryList) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    Map<String, String> headers = {
      'Content-Type': 'application/json; charset=UTF-8',
      AppConstants.localizationKey: AppConstants.languages[0].languageCode!,
      AppConstants.moduleId: '${ModuleHelper.getCacheModule()?.id}',
      'Authorization': 'Bearer ${prefs.getString(AppConstants.token)}'
    };

    try {
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.storeOrderListUri}'),
        headers: headers,
        body: json.encode(groceryList.toJson()),
      );

      if (response.statusCode == 200) {
        print('Order list stored successfully');
      } else {
        throw Exception('Failed to store order list');
      }
    } catch (e) {
      throw Exception('Error storing order list: $e');
    }
  }

  @override
  Future<void> storeOrderListByAttachment(
      String filePath, String? storeId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var request = http.MultipartRequest(
      'POST',
      Uri.parse(
          '${AppConstants.baseUrl}${AppConstants.storeOrderListByAttachmentUri}'),
    );

    request.headers.addAll({
      AppConstants.localizationKey: AppConstants.languages[0].languageCode!,
      AppConstants.moduleId: '${ModuleHelper.getCacheModule()?.id}',
      'Authorization': 'Bearer ${prefs.getString(AppConstants.token)}'
    });

    request.files
        .add(await http.MultipartFile.fromPath('attachment', filePath));
    if (storeId != null) {
      request.fields['store_id'] = storeId;
    }

    try {
      var response = await request.send();
      if (response.statusCode == 200) {
        print('Order list with attachment stored successfully');
      } else {
        throw Exception('Failed to store order list with attachment');
      }
    } catch (e) {
      throw Exception('Error storing order list with attachment: $e');
    }
  }
}
