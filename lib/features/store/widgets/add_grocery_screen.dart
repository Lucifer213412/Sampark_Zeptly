import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';

import 'package:zapitly_store_at_door/features/store/widgets/add_grocery_list_controller.dart';
import 'package:zapitly_store_at_door/features/store/widgets/checks_just.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/styles.dart';
import 'package:http/http.dart' as http;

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

  var num = 0;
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
      body: Stack(
        children: [
          Column(
            children: [
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          'You can add your grocery items in two convenient ways. You can enter manually and scan item or you can scan a copy of your shopping list.',
                          style: robotoRegular.copyWith(
                              color: Colors.grey[400],
                              fontStyle: FontStyle.italic),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(left: 16, bottom: 16),
                        child: Text(
                          'Read More Help',
                          style: robotoRegular.copyWith(
                              color: Colors.blue[400],
                              fontStyle: FontStyle.italic),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'Enter items manually',
                          style: TextStyle(
                              fontWeight: FontWeight.w500, fontSize: 20),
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
                                            .itemQuantityControllers[index]
                                            .text),
                                    index);
                              }
                            },
                          )),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFF53B175),
                              shape: RoundedRectangleBorder(),
                              padding: EdgeInsets.symmetric(
                                  vertical: 10, horizontal: 10),
                            ),
                            child: const Text(
                              'Submit Order',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onPressed: () {
                              // pickImageFromGallery();
                              if (_formKey.currentState!.validate()) {
                                // If valid, show success message
                                controller
                                    .submitOrder()
                                    .then((_) => Get.back());
                              }
                            },
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 16, vertical: 16),
                            child: ElevatedButton.icon(
                              icon: Icon(Icons.add_circle, color: Colors.white),
                              label: Text('Add Item',
                                  style: TextStyle(color: Colors.white)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    Color.fromARGB(255, 104, 218, 108),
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
                      const Padding(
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
            ],
          ),
          num == 1
              ? Center(
                  child: Container(
                    // width: double.infinity,
                    // height: double.infinity,
                    decoration: BoxDecoration(
                        color: Colors.grey.shade100.withOpacity(0.3)),
                    // color: Colors.black.withOpacity(0.3),
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: Colors.green,
                      ),
                    ),
                  ),
                )
              : const SizedBox()
        ],
      ),
    );
  }

  final _formKey = GlobalKey<FormState>();
  Widget itemRow(GroceryItem item, int index) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Form(
        key: _formKey,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              // height: 40,
              width: 200,
              child: TextFormField(
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter some text';
                  }
                  return null;
                },
                controller: controller.itemNameControllers[index],
                decoration: InputDecoration(
                  hintText: 'Item name',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            SizedBox(width: 2),
            Container(
              // height: 40,
              width: 70,
              child: TextFormField(
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter quantity'; // Validation message
                  }
                  return null;
                },
                keyboardType: TextInputType.number,
                controller: controller.itemQuantityControllers[index],
                decoration: InputDecoration(
                  hintText: 'Quantity',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            Container(
              decoration: ShapeDecoration(
                  color: Colors.grey[200], shape: CircleBorder()),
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
      ),
    );
  }

  Widget _buildScanCopyWidget() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: () {
            pickImageFromGallery();
          },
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
          onTap: () async {
            await _requestPermissions();
            // pickImageFromCamera();
            // Navigator.push(
            //   context, // The BuildContext for the current screen
            //   MaterialPageRoute(
            //     builder: (context) =>
            //         PermissionsHandler(), // The screen you want to navigate to
            //   ),
            // );
          },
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

  File? _image;
  bool _isUploading = false;

  Future<void> _requestPermissions() async {
    // Request Camera permission
    PermissionStatus cameraStatus = await Permission.camera.request();
    PermissionStatus storageReadStatus = await Permission.storage.request();
    // PermissionStatus storageWriteStatus = await Permission.storage.request();
    // PermissionStatus storageStatus = await Permission.storage.request();

    PermissionStatus manageExternalStorageStatus =
        await Permission.manageExternalStorage.request();

    // Check if Camera, Storage Read, and Storage Write permissions are granted
    if (cameraStatus.isGranted &&
            storageReadStatus.isGranted &&
            // storageStatus.isGranted &&
            manageExternalStorageStatus.isGranted
        // storageWriteStatus.isGranted
        ) {
      // Proceed to pick image from the camera
      await pickImageFromCamera(); // Your logic to pick an image from the camera
    } else {
      // Handle permission denial
      print('Camera or storage permission denied');

      // Show a message if permissions are denied
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Camera or Storage permission denied!")),
      );
    }
  }

  // Gallery se image pick karna
  Future<void> pickImageFromCamera() async {
    final ImagePicker picker = ImagePicker();

    final XFile? image = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85, // Optional: Compress image to reduce file size
    );

    if (image != null) {
      // Check file extension
      String fileExtension = await image.path.split('.').last.toLowerCase();

      if (['jpg', 'jpeg', 'png'].contains(fileExtension)) {
        // Proceed with uploading image
        print("Valid image type selected");
        await storeOrderListByAttachment(
            image.path, 'storeId'); // Pass image to API
      } else {
        // Show error message for invalid file type
        print("Invalid file type. Only jpg, jpeg, png are allowed.");
      }
    }
  }

  Future<void> pickImageFromGallery() async {
    final ImagePicker _picker = ImagePicker();
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85, // Optional: Compress image to reduce file size
    );

    if (image != null) {
      // Check file extension
      String fileExtension = image.path.split('.').last.toLowerCase();

      if (['jpg', 'jpeg', 'png'].contains(fileExtension)) {
        // Proceed with uploading image
        print("Valid image type selected");
        storeOrderListByAttachment(image.path, 'storeId');
      } else {
        // Show error message for invalid file type
        print("Invalid file type. Only jpg, jpeg, png are allowed.");
      }
    }
  }

  Future<void> storeOrderListByAttachment(
      String filePath, String? storeId) async {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      num = 1;
      setState(() {});
    });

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
      request.fields['store_id'] = "${widget.storeId ?? ""}";
    }

    try {
      var response = await request.send();

      if (response.statusCode == 200) {
        print('Order list with attachment stored successfully');
        Get.back();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          num = 0;
          setState(() {});
        });
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          num = 0;
          setState(() {});
        });
        Get.back();
        print("Error: ${response.statusCode}");
        print("Response Body: ${await response.stream.bytesToString()}");
      }
    } catch (e) {
      // num = 0;
      // Get.back();
      // setState(() {});
      WidgetsBinding.instance.addPostFrameCallback((_) {
        num = 0;
        setState(() {});
        Get.back();
      });
      print('Error storing order list with attachment: $e');
    }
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
