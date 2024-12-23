import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/features/store/widgets/grocery_list_model.dart';
import 'package:zapitly_store_at_door/features/store/widgets/grocery_list_services_interface.dart';
import 'package:zapitly_store_at_door/helper/module_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';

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
        log("response body ${jsonDecode(response.body)}");
        log('Order list stored successfully');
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
    String fileExtension = filePath.split('.').last.toLowerCase();
    SharedPreferences prefs = await SharedPreferences.getInstance();

    // Validate the file type
    if (!['jpg', 'jpeg', 'png', 'pdf'].contains(fileExtension)) {
      print("Invalid file type. Only jpg, jpeg, png, pdf are allowed.");
      return;
    }

    var request = http.MultipartRequest(
      'POST',
      Uri.parse(
          '${AppConstants.baseUrl}${AppConstants.storeOrderListByAttachmentUri}'),
    );

    request.headers.addAll({
      'Authorization': 'Bearer ${prefs.getString(AppConstants.token)}',
    });

    request.files
        .add(await http.MultipartFile.fromPath('attachment', filePath));

    if (storeId != null) {
      request.fields['store_id'] = storeId;
    }

    try {
      var response = await request.send();

      if (response.statusCode == 200) {
        log('Order list with attachment stored successfully');
      } else {
        print("Error: ${response.statusCode}");
        print("Response Body: ${await response.stream.bytesToString()}");
      }
    } catch (e) {
      print('Error storing order list with attachment: $e');
    }
  }

  // Future<void> storeOrderListByAttachment(
  //     String filePath, String? storeId) async {
  //   SharedPreferences prefs = await SharedPreferences.getInstance();

  //   var request = http.MultipartRequest(
  //     'POST',
  //     Uri.parse(
  //         '${AppConstants.baseUrl}${AppConstants.storeOrderListByAttachmentUri}'),
  //   );

  //   // Adding Headers
  //   request.headers.addAll({
  //     // AppConstants.localizationKey: AppConstants.languages[0].languageCode!,
  //     // AppConstants.moduleId: '${ModuleHelper.getCacheModule()?.id}',
  //     'Authorization': 'Bearer ${prefs.getString(AppConstants.token)}',
  //   });

  //   // Print the headers for debugging
  //   log("Request Headers: ${request.headers}");

  //   // Adding attachment (file)
  //   request.files
  //       .add(await http.MultipartFile.fromPath('attachment', filePath));

  //   // Adding store_id field
  //   if (storeId != null) {
  //     request.fields['store_id'] = storeId;
  //   }

  //   // Print the request fields for debugging
  //   log("Request Fields: ${request.fields}");

  //   try {
  //     // Sending the request
  //     var response = await request.send();

  //     // Checking the response status code
  //     if (response.statusCode == 200) {
  //       print('Order list with attachment stored successfully');
  //     } else {
  //       // Logging status code and response body
  //       log("Error: ${response.statusCode}");
  //       log("Response Body: ${await response.stream.bytesToString()}");
  //       throw Exception('Failed to store order list with attachment');
  //     }
  //   } catch (e) {
  //     // Logging the error
  //     throw Exception('Error storing order list with attachment: $e');
  //   }
  // }
}
