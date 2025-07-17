import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
// import 'package:image_compression_flutter/image_compression_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:zapitly_store_at_door/features/store/widgets/grocery_list_model.dart';
import 'package:zapitly_store_at_door/features/store/widgets/grocery_list_repository.dart';

class GroceryOrderController extends GetxController {
  final GroceryListRepository _repository = GroceryListRepository();
  RxList<Widget> items = <Widget>[].obs;
  RxList<TextEditingController> itemNameControllers =
      <TextEditingController>[].obs;

  RxList<TextEditingController> itemQuantityControllers =
      <TextEditingController>[].obs;
  RxBool isImageUploaded = false.obs;
  RxString uploadedImagePath = ''.obs;
  RxString storeId = ''.obs;

  void addItem(Widget item) {
    items.add(item);
  }

  void removeItem(int index) {
    if (index >= 0 && index < items.length) {
      items.removeAt(index);
      itemNameControllers.removeAt(index);
      itemQuantityControllers.removeAt(index);
    }
  }

  Future<void> scanList() async {
    final ImagePicker _picker = ImagePicker();
    final XFile? image = await _picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      isImageUploaded.value = true;
      uploadedImagePath.value = image.path;
      // Here you would typically process the image and extract the grocery list
      // For this example, we'll just set the flag and path
    }
  }

  Future<void> scanGallery() async {
    final ImagePicker _picker = ImagePicker();
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      isImageUploaded.value = true;
      uploadedImagePath.value = image.path;
      // Here you would typically process the image and extract the grocery list
      // For this example, we'll just set the flag and path
    }
  }

  Future<void> submitOrder({BuildContext? context}) async {
    // if (isImageUploaded.value) {
    // await _submitOrderByAttachment();
    // }
    // if (items.isNotEmpty) {
    await _submitOrderList(context: context);
    // }
  }

  Future<void> _submitOrderList({BuildContext? context}) async {
    List<GroceryItemModel> orderItems = [];
    for (int i = 0; i < items.length; i++) {
      orderItems.add(GroceryItemModel(
        itemName: itemNameControllers[i].text,
        qty: itemQuantityControllers[i].text,
        remark: '',
        storeId: storeId.value,
      ));
    }
    GroceryListModel groceryList = GroceryListModel(orders: orderItems);

    try {
      await _repository.storeOrderList(groceryList, context: context);
      log('Order submitted successfully');
      // Clear the list or navigate to a success screen
    } catch (e) {
      log('Failed to submit order: $e');
      // Show an error message to the user
    }
  }

  // Future<void> _submitOrderByAttachment() async {
  //   try {
  //     // Compress the image before passing it to the API
  //     final File originalFile = File(uploadedImagePath.value);
  //     final Uint8List originalBytes = await originalFile.readAsBytes();
  //     final ImageFile input = ImageFile(
  //       filePath: originalFile.path,
  //       rawBytes: originalBytes,
  //     );

  //     // Compress the image using the compressImage function
  //     // final ImageFile output = await compressImage(input);
  //     final Uint8List compressedBytes = output.rawBytes;

  //     // Create a temporary file to store the compressed image
  //     final String tempPath = (await getTemporaryDirectory()).path;
  //     final String compressedFilePath = '$tempPath/compressed_image.png';
  //     final File compressedFile = File(compressedFilePath);

  //     // Write the compressed image bytes to the temporary file
  //     await compressedFile.writeAsBytes(compressedBytes);

  //     // Submit the order with the compressed image
  //     await _repository.storeOrderListByAttachment(
  //         compressedFilePath, storeId.value);
  //     print('Order with compressed attachment submitted successfully');

  //     // Clear the image or navigate to a success screen
  //   } catch (e) {
  //     print('Failed to submit order with attachment: $e');
  //     // Show an error message to the user
  //   }
  // }

  void reset() {
    items.clear();
    itemNameControllers.forEach((controller) => controller.dispose());
    itemQuantityControllers.forEach((controller) => controller.dispose());
    itemNameControllers.clear();
    itemQuantityControllers.clear();
    isImageUploaded.value = false;
    uploadedImagePath.value = '';
  }

  // static Future<dynamic> compressImage(dynamic input) async {
  //   // Function to calculate quality based on input size
  //   int calculateQuality(int sizeInBytes) {
  //     if (sizeInBytes < 2 * 1048576) return 90;
  //     if (sizeInBytes < 5 * 1048576) return 50;
  //     if (sizeInBytes < 10 * 1048576) return 10;
  //     return 1;
  //   }

  //   int quality = calculateQuality(input.sizeInBytes);
  //    output;

  //   // Loop to compress until output size is less than 1 MB
  //   do {
  //     final Configuration config = Configuration(
  //       outputType: ImageOutputType.webpThenPng,
  //       useJpgPngNativeCompressor: false,
  //       quality: quality,
  //     );

  //     output = await compressor
  //         .compress(ImageFileConfiguration(input: input, config: config));

  //     // Update input to the newly compressed output for further compression if needed
  //     input = output;

  //     // Decrease quality if needed
  //     quality =
  //         quality > 1 ? quality - 10 : 1; // Decrease quality to compress more
  //   } while (output.sizeInBytes > 1048576); // Continue until under 1 MB

  //   return output;
  // }
}

class GroceryItem {
  String name;
  String quantity;

  GroceryItem({required this.name, required this.quantity});
}
