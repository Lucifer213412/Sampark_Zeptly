import 'dart:developer';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lottie/lottie.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/common/controllers/theme_controller.dart';
import 'dart:io';

import 'package:zapitly_store_at_door/features/store/widgets/add_grocery_list_controller.dart';
import 'package:zapitly_store_at_door/features/store/widgets/checks_just.dart';
import 'package:zapitly_store_at_door/features/store/widgets/images_list_ui.dart';
import 'package:zapitly_store_at_door/features/store/widgets/request_history.dart';
import 'package:zapitly_store_at_door/features/store/widgets/request_new_ui.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';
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
  List<GlobalKey<FormState>> formKeys = []; // List to store keys for each form
  Future<void> _openCamera() async {
    final cameras = await availableCameras();
    final camera = cameras[0];

    // Navigate to the camera screen
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CameraScreen(
          camera: camera,
          storeId: widget.storeId,
        ),
      ),
    );
  }

  void _showUploadDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text("Select an Option"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading:
                    const Icon(Icons.camera_alt, size: 40, color: Colors.blue),
                title: const Text("Camera",
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                onTap: () async {
                  Navigator.pop(context);
                  _openCamera();
                  // Implement camera functionality
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library,
                    size: 40, color: Colors.green),
                title: const Text("Gallery",
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage();
                  // Implement gallery functionality
                },
              ),
            ],
          ),
        );
      },
    );
  }

  XFile? _image;
  List<XFile>? _images; // Store multiple images

  // Function to pick an image from gallery
  Future<void> _pickImage() async {
    final List<XFile>? pickedFiles =
        await _picker.pickMultiImage(); // Pick multiple images
    if (pickedFiles != null && pickedFiles.isNotEmpty) {
      List<File> selectedImages =
          pickedFiles.map((file) => File(file.path)).toList();

      // Navigate to Imageui screen and pass the selected image
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => Imageslistuis(
              storeId: widget.storeId,
              images: selectedImages), // Pass the list of images
        ),
      );
      setState(() {
        _images = pickedFiles; // Store the selected images
      });
    }
  }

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

    formKeys = List.generate(
        controller.items.length, (index) => GlobalKey<FormState>());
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
    log("rao sabh $controller");
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Request Orders',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () {
              // Navigate to History Screen
              Get.to(() => RequestHistoryScreen(
                storeId:widget.storeId,
              ));
            },
            child: const Text(
              'History',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: Text(
                'Add your grocery items easily! Either manually scan an item or upload a copy of your shopping list.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 16,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
            SizedBox(
              height: 340,
              width: 300,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    height: 200,
                    width: 170,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      gradient: const LinearGradient(
                        colors: [
                          Color.fromARGB(255, 125, 144, 180),
                          Color.fromARGB(255, 181, 209, 232),
                          Color.fromARGB(255, 163, 225, 219)
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.5),
                          blurRadius: 10,
                          spreadRadius: 2,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Lottie.asset(
                      "assets/map/Animation - 1743660057833.json",
                      fit: BoxFit.contain,
                    ),
                  ),
                  Positioned(
                    top: 130,
                    left: 120,
                    child: Container(
                      height: 200,
                      width: 160,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        gradient: const LinearGradient(
                          colors: [
                            Color.fromARGB(255, 193, 216, 162),
                            Color.fromARGB(255, 181, 232, 200),
                            Color.fromARGB(255, 163, 225, 219)
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.5),
                            blurRadius: 10,
                            spreadRadius: 2,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Lottie.asset(
                        "assets/map/Animation - 1743659591936.json",
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: ElevatedButton(
                onPressed: () {
                  _showUploadDialog(context);
                },
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  backgroundColor: Colors.green,
                ),
                child: const Text(
                  "Upload Photo",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Enter items manually',
                style: TextStyle(fontWeight: FontWeight.w500, fontSize: 20),
              ),
            ),
            SizedBox(
              width: MediaQuery.of(Get.context!).size.width*0.96,
              child: Obx(() => ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: controller.items.length,
                    itemBuilder: (context, index) {
                      if (controller.items.isNotEmpty) {
                        return itemRow(
                          GroceryItem(
                            name: controller.itemNameControllers[index].text,
                            quantity:
                                controller.itemQuantityControllers[index].text,
                          ),
                          index,
                        );
                      }
                      return const SizedBox(); // Prevents returning null
                    },
                  )),
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF53B175),
                      shape: const RoundedRectangleBorder(),
                      padding: const EdgeInsets.symmetric(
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
                      controller.submitOrder(context: context);
                    },
                  ),
                ),
              ],
            ),
            // const Padding(
            //   padding: EdgeInsets.all(16),
            //   child: Center(
            //     child: Text(
            //       'Or',
            //       style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            //     ),
            //   ),
            // ),
            // Center(
            //   child: Obx(() => controller.isImageUploaded.value
            //       ? _buildUploadedImage()
            //       : _buildScanCopyWidget()),
            // ),
            num == 1
                ? Center(
                    child: Container(
                      decoration: BoxDecoration(
                          color: Colors.grey.shade100.withOpacity(0.3)),
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: Colors.green,
                        ),
                      ),
                    ),
                  )
                : const SizedBox(),
          ],
        ),
      ),
    );
  }

  // final _formKey = GlobalKey<FormState>();
  // Widget itemRow(GroceryItem item, int index) {
  //   return Padding(
  //     padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
  //     child: Row(
  //       mainAxisAlignment: MainAxisAlignment.spaceAround,
  //       children: [
  //         SizedBox(
  //           // height: 40,
  //           width: 170,
  //           child: TextFormField(
  //             validator: (value) {
  //               if (value == null || value.isEmpty) {
  //                 return 'Please enter some text';
  //               }
  //               return null;
  //             },
  //             controller: controller.itemNameControllers[index],
  //             decoration: const InputDecoration(
  //               hintText: 'Item name',
  //               hintStyle: TextStyle(fontSize: 12),
  //               border: OutlineInputBorder(),
  //             ),
  //           ),
  //         ),
  //         SizedBox(
  //           // height: 40,
  //           width: 70,
  //           child: TextFormField(
  //             validator: (value) {
  //               if (value == null || value.isEmpty) {
  //                 return 'Please enter quantity'; // Validation message
  //               }
  //               return null;
  //             },
  //             controller: controller.itemQuantityControllers[index],
  //             decoration: const InputDecoration(
  //               hintText: 'Quantity',
  //               hintStyle: TextStyle(fontSize: 12),
  //               border: OutlineInputBorder(),
  //             ),
  //           ),
  //         ),
  //         Padding(
  //           padding: const EdgeInsets.all(4.0),
  //           child: IconButton(
  //             iconSize: 32,
  //             icon: const Icon(Icons.delete_outline_outlined,
  //                 color: Color.fromARGB(255, 215, 65, 98)),
  //             onPressed: () {
  //               if (controller.items.length != 1 || index != 0)
  //                 controller.removeItem(index);
  //             },
  //           ),
  //         ),
  //         Padding(
  //           padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 16),
  //           child: Container(
  //             height: 40,
  //             width: 40,
  //             decoration: BoxDecoration(
  //                 border: Border.all(
  //                   width: 1,
  //                   color: Colors.black,
  //                 ),
  //                 shape: BoxShape.circle),
  //             child: IconButton(
  //               icon: Icon(Icons.add),
  //               onPressed: () {
  //                 controller.itemNameControllers.add(TextEditingController());
  //                 controller.itemQuantityControllers
  //                     .add(TextEditingController());
  //                 controller.addItem(itemRow(
  //                   GroceryItem(name: '', quantity: ''),
  //                   controller.items.length,
  //                 ));
  //               },
  //             ),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }
  Widget itemRow(GroceryItem item, int index) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 0),
      child: SizedBox(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            SizedBox(
              height: 50,
              width: 180,
              child: TextFormField(
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter some text';
                  }
                  return null;
                },
                controller: controller.itemNameControllers[index],
                decoration: const InputDecoration(
                  hintText: 'Item name',
                  hintStyle: TextStyle(fontSize: 12),
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(
              width: 0,
            ),
            SizedBox(
              height: 50,
              width: 90,
              child: TextFormField(
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter quantity'; // Validation message
                  }
                  return null;
                },
                controller: controller.itemQuantityControllers[index],
                decoration: const InputDecoration(
                  hintText: 'Quantity',
                  hintStyle: TextStyle(fontSize: 12),
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(4.0),
              child: IconButton(
                iconSize: 30,
                icon: const Icon(Icons.delete_outline_outlined,
                    color: Color.fromARGB(255, 215, 65, 98)),
                onPressed: () {
                  if (controller.items.length != 1 || index != 0)
                    controller.removeItem(index);
                },
              ),
            ),
            Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 0, vertical: 16),
                child: SizedBox(
                  height: 30,
                  width: 30,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      shape: const CircleBorder(),
                      backgroundColor: Colors.green,
                      elevation: 2,
                    ),
                    onPressed: () {
                      controller.itemNameControllers
                          .add(TextEditingController());
                      controller.itemQuantityControllers
                          .add(TextEditingController());
                      controller.addItem(itemRow(
                        GroceryItem(name: '', quantity: ''),
                        controller.items.length,
                      ));
                    },
                    child: const Icon(
                      Icons.add,
                      size: 25,
                      color: Colors.white,
                    ),
                  ),
                )),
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
            // pickImageFromGallery();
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
              child: const Column(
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
        const SizedBox(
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
            //         MyHomePage(), // The screen you want to navigate to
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
              child: const Column(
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
        const SnackBar(content: Text("Camera or Storage permission denied!")),
      );
    }
  }

  // Gallery se image pick karna
  Future<void> pickImageFromCamera() async {
    final dynamic image = await ImagePicker().pickImage(
      source: ImageSource.camera,
      imageQuality: 50, // Optional: Compress image to reduce file size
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

  final ImagePicker _picker = ImagePicker();

  // Future<void> pickImageFromGallery() async {
  //   final ImagePicker _picker = ImagePicker();
  //   final XFile? image = await _picker.pickImage(
  //     source: ImageSource.gallery,
  //     imageQuality: 85, // Optional: Compress image to reduce file size
  //   );

  //   if (image != null) {
  //     // Check file extension
  //     String fileExtension = image.path.split('.').last.toLowerCase();

  //     if (['jpg', 'jpeg', 'png'].contains(fileExtension)) {
  //       // Proceed with uploading image
  //       print("Valid image type selected");
  //       storeOrderListByAttachment(image.path, 'storeId');
  //     } else {
  //       // Show error message for invalid file type
  //       print("Invalid file type. Only jpg, jpeg, png are allowed.");
  //     }
  //   }
  // }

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
        // Get.back();
        showCustomDialog(context);

        WidgetsBinding.instance.addPostFrameCallback((_) {
          num = 0;
          setState(() {});
        });
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          num = 0;
          setState(() {});
        });

        // Get.back();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.red,
            content: Text("Please Check  Size/format"),
            duration:
                Duration(seconds: 2), // How long the SnackBar will be visible
          ),
        );
        print("Error: ${response.statusCode}");
        print("Response Body: ${await response.stream.bytesToString()}");
      }
    } catch (e) {
      // num = 0;
      // Get.back();
      // setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          content: Text("Please Check  Size/format"),
          duration:
              Duration(seconds: 2), // How long the SnackBar will be visible
        ),
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        num = 0;
        setState(() {});
        Get.back();
      });
      print('Error storing order list with attachment: $e');
    }
  }

  void showCustomDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          content: SizedBox(
            height: 240,
            child: Column(
              children: [
                Image.asset(
                    Get.find<ThemeController>().darkTheme
                        ? Images.congratulationDark
                        : Images.congratulationLight,
                    width: 100,
                    height: 100),
                Text('congratulations'.tr,
                    style: robotoMedium.copyWith(
                        fontSize: Dimensions.fontSizeLarge)),
                const SizedBox(height: Dimensions.paddingSizeSmall),
                const Text("Congratulations your Order has been done"),
                const SizedBox(
                  height: 20,
                ),
                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                  },
                  child: Container(
                    // height: 100,
                    width: double.infinity,
                    color: Colors.green,
                    child: const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Center(
                        child: Text(
                          "Ok",
                          style: TextStyle(color: Colors.white, fontSize: 20),
                        ),
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
        );
      },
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: TextField(
              controller: nameController,
              decoration: const InputDecoration(
                hintText: 'Item name',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 1,
            child: TextField(
              controller: quantityController,
              decoration: const InputDecoration(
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

class Imageui extends StatefulWidget {
  final File? image; // Use File type instead of var
  var storeid;
  Imageui({Key? key, this.image, this.storeid}) : super(key: key);

  @override
  State<Imageui> createState() => _ImageuiState();
}

class _ImageuiState extends State<Imageui> {
  var num = 0;
  void showCustomDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          content: SizedBox(
            height: 240,
            child: Column(
              children: [
                Image.asset(
                    Get.find<ThemeController>().darkTheme
                        ? Images.congratulationDark
                        : Images.congratulationLight,
                    width: 100,
                    height: 100),
                Text('congratulations'.tr,
                    style: robotoMedium.copyWith(
                        fontSize: Dimensions.fontSizeLarge)),
                const SizedBox(height: Dimensions.paddingSizeSmall),
                const Text("Congratulations your Order has been done"),
                const SizedBox(
                  height: 20,
                ),
                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                  },
                  child: Container(
                    // height: 100,
                    width: double.infinity,
                    color: Colors.green,
                    child: const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Center(
                        child: Text(
                          "Ok",
                          style: TextStyle(color: Colors.white, fontSize: 20),
                        ),
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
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
      request.fields['store_id'] = "${widget.storeid ?? ""}";
    }

    try {
      var response = await request.send();

      if (response.statusCode == 200) {
        print('Order list with attachment stored successfully');
        // Get.back();
        showCustomDialog(context);

        WidgetsBinding.instance.addPostFrameCallback((_) {
          num = 0;
          setState(() {});
        });
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          num = 0;
          setState(() {});
        });

        // Get.back();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.red,
            content: Text("Please Check  Size/format"),
            duration:
                Duration(seconds: 2), // How long the SnackBar will be visible
          ),
        );
        print("Error: ${response.statusCode}");
        print("Response Body: ${await response.stream.bytesToString()}");
      }
    } catch (e) {
      // num = 0;
      // Get.back();
      // setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          content: Text("Please Check  Size/format"),
          duration:
              Duration(seconds: 2), // How long the SnackBar will be visible
        ),
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        num = 0;
        setState(() {});
        Get.back();
      });
      print('Error storing order list with attachment: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: SafeArea(
        child: Column(
          children: [
            widget.image != null
                ? Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(width: 0.5, color: Colors.grey),
                      ),
                      width: double.infinity,
                      height: screenHeight * 0.85,
                      child: Image.file(
                        widget.image!, // Use widget.image instead of _image
                        fit: BoxFit.cover, // Better fit
                      ),
                    ),
                  )
                : const Center(
                    child: Text(
                      "No Image Selected",
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ),
            const SizedBox(
              height: 10,
            ),
            InkWell(
              onTap: () {
                if (widget.image != null) {
                  storeOrderListByAttachment(
                      widget.image!.path, widget.storeid);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      backgroundColor: Colors.red,
                      content: Text("No image selected!"),
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              },
              child: Center(
                child: Container(
                  width: 120,
                  decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(10)),
                  child: const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Center(
                      child: Text(
                        "Send Request",
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
