import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/common/controllers/theme_controller.dart';
import 'package:zapitly_store_at_door/features/store/widgets/grocery_list_model.dart';
import 'package:zapitly_store_at_door/features/store/widgets/grocery_list_services_interface.dart';
import 'package:zapitly_store_at_door/helper/module_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/util/styles.dart';

class GroceryListServices implements GroceryListServicesInterface {
  @override
  Future<void> storeOrderList(GroceryListModel groceryList,
      {var context}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    Map<String, String> headers = {
      'Content-Type': 'application/json; charset=UTF-8',
      AppConstants.localizationKey: AppConstants.languages[0].languageCode!,
      AppConstants.moduleId: '${ModuleHelper.getCacheModule()?.id}',
      'Authorization': 'Bearer ${prefs.getString(AppConstants.token)}',
    };

    try {
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.storeOrderListUri}'),
        headers: headers,
        body: json.encode(groceryList.toJson()),
      );
      log("The body is the ahir  $groceryList");
      if (response.statusCode == 200) {
        log("Response body: ${jsonDecode(response.body)}");
        log('Order list stored successfully');
        showCustomDialog(context); // Displaying dialog here
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.red,
            content: Text("Please check your order."),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text("Error: $e"),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  void showCustomDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          content: SizedBox(
            height: 270,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  Get.find<ThemeController>().darkTheme
                      ? Images.congratulationDark
                      : Images.congratulationLight,
                  width: 100,
                  height: 100,
                ),
                const SizedBox(height: Dimensions.paddingSizeSmall),
                Text(
                  'congratulations'.tr,
                  style: robotoMedium.copyWith(
                    fontSize: Dimensions.fontSizeLarge,
                  ),
                ),
                const SizedBox(height: Dimensions.paddingSizeSmall),
                const Text(
                  "Congratulations! Your Order has been Done.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 20),
                InkWell(
                  onTap: () {
                    Navigator.pop(context); // Close the dialog
                    Navigator.pop(context); // Navigate back if needed
                  },
                  child: Container(
                    width: double.infinity,
                    color: Colors.green,
                    padding: const EdgeInsets.all(12),
                    child: const Center(
                      child: Text(
                        "Ok",
                        style: TextStyle(color: Colors.white, fontSize: 20),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Future<void> storeOrderListByAttachment(String filePath, String? storeId,
      {BuildContext? context}) async {
    String fileExtension = filePath.split('.').last.toLowerCase();
    SharedPreferences prefs = await SharedPreferences.getInstance();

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
        if (context != null) {
          showCustomDialog(context); // Display dialog on success
        }
      } else {
        print("Error: ${response.statusCode}");
        print("Response Body: ${await response.stream.bytesToString()}");
      }
    } catch (e) {
      print('Error storing order list with attachment: $e');
    }
  }
}
