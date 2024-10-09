import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/features/grocery_list/domain/models/gorcery_list_model.dart';
import 'package:image_compression_flutter/image_compression_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:grocery_app/features/grocery_list/domain/repositories/grocery_list_repository.dart';
import 'package:path_provider/path_provider.dart';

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

  Future<void> submitOrder() async {
    if (isImageUploaded.value) {
      await _submitOrderByAttachment();
    }
    if (items.isNotEmpty) {
      await _submitOrderList();
    }
  }

  Future<void> _submitOrderList() async {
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
      await _repository.storeOrderList(groceryList);
      print('Order submitted successfully');
      // Clear the list or navigate to a success screen
    } catch (e) {
      print('Failed to submit order: $e');
      // Show an error message to the user
    }
  }

  Future<void> _submitOrderByAttachment() async {
    try {
      // Compress the image before passing it to the API

      final File originalFile = File(uploadedImagePath.value);
      final ImageFile input = ImageFile(
          filePath: originalFile.path,
          rawBytes: await originalFile.readAsBytes());
      final Configuration config = Configuration(
        outputType: ImageOutputType.webpThenPng,
        useJpgPngNativeCompressor: false,
        quality: (input.sizeInBytes / 1048576) < 2
            ? 50
            : (input.sizeInBytes / 1048576) < 5
                ? 30
                : (input.sizeInBytes / 1048576) < 10
                    ? 2
                    : 1,
      );
      final ImageFile output = await compressor
          .compress(ImageFileConfiguration(input: input, config: config));
      final Uint8List imageBytes = await output.rawBytes;
      final ui.Image decodedImage = await decodeImageFromList(imageBytes);
      final ByteData? compressedByteData =
          await decodedImage.toByteData(format: ui.ImageByteFormat.png);

      if (compressedByteData != null) {
        final String tempPath = (await getTemporaryDirectory()).path;
        final String compressedFilePath = '$tempPath/compressed_image.png';
        final File compressedFile = File(compressedFilePath);
        await compressedFile
            .writeAsBytes(compressedByteData.buffer.asUint8List());

        await _repository.storeOrderListByAttachment(
            compressedFilePath, storeId.value);
        print('Order with compressed attachment submitted successfully');
        // Clear the image or navigate to a success screen
      } else {
        throw Exception('Failed to compress image');
      }
    } catch (e) {
      print('Failed to submit order with attachment: $e');
      // Show an error message to the user
    }
  }

  void reset() {
    items.clear();
    itemNameControllers.forEach((controller) => controller.dispose());
    itemQuantityControllers.forEach((controller) => controller.dispose());
    itemNameControllers.clear();
    itemQuantityControllers.clear();
    isImageUploaded.value = false;
    uploadedImagePath.value = '';
  }
}

class GroceryItem {
  String name;
  String quantity;

  GroceryItem({required this.name, required this.quantity});
}
