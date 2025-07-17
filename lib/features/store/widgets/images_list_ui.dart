import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/common/controllers/theme_controller.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/util/styles.dart';

class Imageslistuis extends StatefulWidget {
  final List<File> images;
  final String? storeId;

  const Imageslistuis({Key? key, required this.images, this.storeId})
      : super(key: key);

  @override
  State<Imageslistuis> createState() => _ImageslistuisState();
}

class _ImageslistuisState extends State<Imageslistuis> {
  List<XFile>? _images; // Store multiple images
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final List<XFile>? pickedFiles =
        await _picker.pickMultiImage(); // Pick multiple images
    if (pickedFiles != null && pickedFiles.isNotEmpty) {
      List<File> selectedImages =
          pickedFiles.map((file) => File(file.path)).toList();
      widget.images.addAll(selectedImages);
      // Navigate to Imageui screen and pass the selected image

      setState(() {
        _images = pickedFiles; // Store the selected images
      });
    }
  }

  var num = 0;
  Future<void> storeOrderListByAttachments(
      List<String> filePaths, String? storeId2) async {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      num = 1;
      setState(() {});
    });

    SharedPreferences prefs = await SharedPreferences.getInstance();

    // Validate all file types
    for (String path in filePaths) {
      String ext = path.split('.').last.toLowerCase();
      if (!['jpg', 'jpeg', 'png', 'pdf'].contains(ext)) {
        log("Invalid file type found in list: $ext");
        return;
      }
    }

    var request = http.MultipartRequest(
      'POST',
      Uri.parse(
          '${AppConstants.baseUrl}${AppConstants.storeOrderListByAttachmentUri}'),
    );

    request.headers.addAll({
      'Authorization': 'Bearer ${prefs.getString(AppConstants.token)}',
    });

    // Add all files
    for (String path in filePaths) {
      request.files
          .add(await http.MultipartFile.fromPath('attachment[]', path));
    }

    if (storeId2 != null) {
      request.fields['store_id'] = "${storeId2}";
    }

    try {
      var response = await request.send();

      if (response.statusCode == 200) {
        print('Order list with attachments stored successfully');
        WidgetsBinding.instance.addPostFrameCallback((_) {
          num = 0;
          setState(() {});
        });
        showCustomDialog(context);
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          num = 0;
          setState(() {});
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.red,
            content: Text("Please Check Size/format"),
            duration: Duration(seconds: 2),
          ),
        );
        print("Error: ${response.statusCode}");
        print("Response Body: ${await response.stream.bytesToString()}");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          content: Text("Please Check Size/format"),
          duration: Duration(seconds: 2),
        ),
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        num = 0;
        setState(() {});
        Get.back();
      });
      print('Error storing order list with attachments: $e');
    }
  }

  void showCustomDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false, // Prevents dismissing by tapping outside

      builder: (BuildContext context) {
        return WillPopScope(
          onWillPop: () async => false, // Prevents back button dismiss
          child: AlertDialog(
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
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title:
            const Text('Request Orders', style: TextStyle(color: Colors.white)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: GridView.builder(
          itemCount: widget.images.length +
              1, // Add 1 extra item for the "Add More Images" container
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, // 2 images per row
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1,
          ),
          itemBuilder: (context, index) {
            if (index == widget.images.length) {
              // Show "Add More Images" Container at the end
              return InkWell(
                onTap: () async {
                  await _pickImage();
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(width: 0.1, color: Colors.black),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.upload,
                      size: 60,
                      color: Colors.green,
                    ),
                  ),
                ),
              );
            }

            return ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.file(
                widget.images[index],
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          if (widget.images.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                backgroundColor: Colors.red,
                content: Text("Please select at least one image"),
                duration: Duration(seconds: 2),
              ),
            );
            return;
          }

          // Convert List<File> to List<String> (paths)
          List<String> imagePaths =
              widget.images.map((file) => file.path).toList();

          // Call your API function with paths and storeId
          await storeOrderListByAttachments(imagePaths, widget.storeId);
        },
        backgroundColor: Colors.green, // Customize button color
        label: const Row(
          children: [
            Text(
              "Order Request",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(width: 8), // Space between text and icon
            Icon(Icons.send),
          ],
        ),
      ),
    );
  }
}
