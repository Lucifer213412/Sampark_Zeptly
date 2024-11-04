import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/features/grocery_list/controllers/add_grocery_list_controller.dart';
import 'dart:io';

import 'package:grocery_app/util/styles.dart';

class GroceryOrderScreen extends StatefulWidget {
  final String storeId;

  const GroceryOrderScreen({super.key, required this.storeId});
  @override
  State<GroceryOrderScreen> createState() => _GroceryOrderScreenState();
}

class _GroceryOrderScreenState extends State<GroceryOrderScreen> {
  final GroceryOrderController controller = Get.put(GroceryOrderController());

  final TextEditingController nameController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();

  @override
  void initState() {
    super.initState();
    controller.storeId.value = widget.storeId;
    if (controller.items.isEmpty) {
      controller.itemNameControllers.add(TextEditingController());
      controller.itemQuantityControllers.add(TextEditingController());
      controller.addItem(itemRow(
          GroceryItem(
              name: controller.itemNameControllers[0].text,
              quantity: controller.itemQuantityControllers[0].text),
          0));
    }
  }

  @override
  void dispose() {
    controller.reset();
    nameController.dispose();
    quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: Text('Order Groceries', style: TextStyle(color: Colors.white)),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'You can add your grocery items in two convenient ways. You can enter manually and scan item or you can scan a copy of your shopping list.',
                      style: robotoRegular.copyWith(
                          color: Colors.grey[400], fontStyle: FontStyle.italic),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(left: 16, bottom: 16),
                    child: Text(
                      'Read More Help',
                      style: robotoRegular.copyWith(
                          color: Colors.blue[400], fontStyle: FontStyle.italic),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Enter items manually',
                      style:
                          TextStyle(fontWeight: FontWeight.w500, fontSize: 20),
                    ),
                  ),
                  Obx(() => ListView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: controller.items.length,
                        itemBuilder: (context, index) {
                          if (controller.items.isNotEmpty) {
                            return itemRow(
                                GroceryItem(
                                    name: controller
                                        .itemNameControllers[index].text,
                                    quantity: controller
                                        .itemQuantityControllers[index].text),
                                index);
                          }
                        },
                      )),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Padding(
                        padding:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        child: ElevatedButton.icon(
                          icon: Icon(Icons.add_circle, color: Colors.white),
                          label: Text('Add Item',
                              style: TextStyle(color: Colors.white)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color.fromARGB(255, 104, 218, 108),
                            shape: RoundedRectangleBorder(
                                // borderRadius: BorderRadius.circular(8),
                                ),
                            padding: EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                          ),
                          onPressed: () {
                            controller.itemNameControllers
                                .add(TextEditingController());
                            controller.itemQuantityControllers
                                .add(TextEditingController());
                            controller.addItem(itemRow(
                                GroceryItem(name: '', quantity: ''),
                                controller.items.length));
                          },
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(
                      child: Text('Or',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 20)),
                    ),
                  ),
                  Center(
                    child: Obx(() => controller.isImageUploaded.value
                        ? _buildUploadedImage()
                        : _buildScanCopyWidget()),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF53B175),
                shape: RoundedRectangleBorder(),
                padding: EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(
                'Submit Order',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onPressed: () {
                controller.submitOrder().then((_) => Get.back());
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget itemRow(GroceryItem item, int index) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            height: 40,
            width: 200,
            child: TextFormField(
              controller: controller.itemNameControllers[index],
              decoration: InputDecoration(
                hintText: 'Item name',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          SizedBox(width: 2),
          Container(
            height: 40,
            width: 70,
            child: TextFormField(
              controller: controller.itemQuantityControllers[index],
              decoration: InputDecoration(
                hintText: '',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Container(
            decoration:
                ShapeDecoration(color: Colors.grey[200], shape: CircleBorder()),
            child: Padding(
              padding: const EdgeInsets.all(0.0),
              child: IconButton(
                icon: Icon(Icons.delete_outline_outlined,
                    color: Color(0xFF53B175)),
                onPressed: () {
                  if (controller.items.length != 1 || index != 0)
                    controller.removeItem(index);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScanCopyWidget() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: controller.scanGallery,
          child: Card(
            elevation: 5,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[200]!),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.camera_alt, size: 40, color: Colors.grey),
                  Text('Scan From Gallery',
                      style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          ),
        ),
        SizedBox(
          width: 30,
        ),
        GestureDetector(
          onTap: controller.scanList,
          child: Card(
            elevation: 5,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[200]!),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.camera_alt, size: 40, color: Colors.grey),
                  Text('Scan From Camera',
                      style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUploadedImage() {
    return Container(
      width: 200,
      height: 200,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(10),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.file(
          File(controller.uploadedImagePath.value),
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildNewItemRow() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: TextField(
              controller: nameController,
              decoration: InputDecoration(
                hintText: 'Item name',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            flex: 1,
            child: TextField(
              controller: quantityController,
              decoration: InputDecoration(
                hintText: 'Quantity',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
          ),
        ],
      ),
    );
  }
}
