import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:zapitly_store_at_door/common/controllers/theme_controller.dart';
import 'package:zapitly_store_at_door/helper/module_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/util/styles.dart';

class NewRequestScreenui extends StatefulWidget {
  final String storeId;

  const NewRequestScreenui({super.key, required this.storeId});
  @override
  _NewRequestScreenuiState createState() => _NewRequestScreenuiState();
}

class _NewRequestScreenuiState extends State<NewRequestScreenui> {
  final TextEditingController _controller = TextEditingController();
  final List<String> _messages = [];
  XFile? _image;
  var num = 0;

  // Image picker for gallery or camera
  final ImagePicker _picker = ImagePicker();

  // Function to pick an image from gallery
  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = pickedFile;
      });
    }
  }

  // Future<void> storeOrderList({var context}) async {
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   Map<String, String> headers = {
  //     'Content-Type': 'application/json; charset=UTF-8',
  //     AppConstants.localizationKey: AppConstants.languages[0].languageCode!,
  //     AppConstants.moduleId: '${ModuleHelper.getCacheModule()?.id}',
  //     'Authorization': 'Bearer ${prefs.getString(AppConstants.token)}',
  //   };

  //   try {
  //     final response = await http.post(
  //       Uri.parse('${AppConstants.baseUrl}${AppConstants.storeOrderListUri}'),
  //       headers: headers,
  //       body: json.encode(groceryList.toJson()),
  //     );

  //     if (response.statusCode == 200) {
  //       log("Response body: ${jsonDecode(response.body)}");
  //       log('Order list stored successfully');
  //     } else {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //           backgroundColor: Colors.red,
  //           content: Text("Please check your order."),
  //           duration: Duration(seconds: 2),
  //         ),
  //       );
  //     }
  //   } catch (e) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(
  //         backgroundColor: Colors.red,
  //         content: Text("Error: $e"),
  //         duration: Duration(seconds: 2),
  //       ),
  //     );
  //   }
  // }

  // Function to handle capturing the image
  Future<void> _openCamera() async {
    final cameras = await availableCameras();
    final camera = cameras[0];

    // Navigate to the camera screen
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CameraScreen(
          camera: camera,
          // storeId: widget.storeId,
        ),
      ),
    );
  }

  // API call to send image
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
      request.fields['store_id'] = widget.storeId ?? "";
    }

    try {
      var response = await request.send();

      if (response.statusCode == 200) {
        print('Order list with attachment stored successfully');
        WidgetsBinding.instance.addPostFrameCallback((_) {
          num = 0;
          setState(() {});
        });
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          num = 0;
          setState(() {});
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.red,
            content: Text("Please Check  Size/format"),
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
          content: Text("Please Check  Size/format"),
          duration: Duration(seconds: 2),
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

  // Send text or image
  Future<void> storeOrderList(var item, var storeid) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    Map<String, String> headers = {
      'Content-Type': 'application/json; charset=UTF-8',
      AppConstants.localizationKey: AppConstants.languages[0].languageCode!,
      AppConstants.moduleId: '${ModuleHelper.getCacheModule()?.id}',
      'Authorization': 'Bearer ${prefs.getString(AppConstants.token)}',
    };
    Map<String, dynamic> requestBody = {
      "orders": [
        {
          "item_name": "$item",
          // "qty": "2 ltr",
          // "remark": "Urgent delivery",
          "store_id": "$storeid"
        }
      ]
    };

    try {
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.storeOrderListUri}'),
        headers: headers,
        body: jsonEncode(requestBody), // ✅ Convert body to JSON string
      );
      if (response.statusCode == 200) {
        log("Response body: ${jsonDecode(response.body)}");
        log('Order list stored successfully');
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

  void _sendMessage() {
    if (_controller.text.isNotEmpty) {
      storeOrderList(_controller.text.toString(), widget.storeId);
      setState(() {
        _messages.add(_controller.text);
      });
      _controller.clear();
    }

    if (_image != null) {
      setState(() {
        _messages.add('Image: ${_image!.path}');
      });

      // Call the API function to send image
      storeOrderListByAttachment(_image!.path, widget.storeId);

      _image = null;
    }
  }

  @override
  void initState() {
    super.initState();
  }

  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: const Text('Request Groceries',
            style: TextStyle(color: Colors.white)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'You can add your grocery items in two convenient ways. You can enter manually and scan item or you can scan a copy of your shopping list.',
              style: robotoRegular.copyWith(
                  color: Colors.grey[400], fontStyle: FontStyle.italic),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _messages.length,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
              itemBuilder: (context, index) {
                bool isImage = _messages[index].startsWith('Image:');

                return Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    margin:
                        const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                    padding: isImage
                        ? EdgeInsets.zero
                        : const EdgeInsets.symmetric(
                            vertical: 10, horizontal: 14),
                    decoration: const BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                        bottomLeft: Radius.circular(12),
                        bottomRight: Radius.circular(12),
                      ),
                    ),
                    child: isImage
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(
                              File(_messages[index].substring(6)),
                              width: 250,
                              height: 250,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Text(
                            _messages[index],
                            style: const TextStyle(
                                fontSize: 16, color: Colors.white),
                          ),
                  ),
                );
              },
            ),
          ),
          _image != null
              ? Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Container(
                    decoration: BoxDecoration(
                        border: Border.all(width: 0.5, color: Colors.grey)),
                    width: double.infinity,
                    height: screenHeight * 0.65,
                    child: Image.file(
                      File(_image!.path),
                      fit: BoxFit.fill, // Prevent overflow
                    ),
                  ),
                )
              : const SizedBox.shrink(),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                IconButton(
                  iconSize: 40,
                  color: Colors.green,
                  icon: const Icon(Icons.camera_alt),
                  onPressed: _openCamera, // Open camera
                ),
                IconButton(
                  iconSize: 40,
                  color: Colors.green,
                  icon: const Icon(Icons.image),
                  onPressed: _pickImage, // Open gallery
                ),
                _image == null
                    ? Expanded(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                              maxHeight: 50), // Max height limit
                          child: Scrollbar(
                            child: ListView(
                              controller: _scrollController,
                              shrinkWrap: true,
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                          color: Colors.green.shade200)),
                                  child: Padding(
                                    padding:
                                        const EdgeInsets.fromLTRB(4, 0, 0, 0),
                                    child: TextField(
                                      controller: _controller,
                                      maxLines: null,
                                      keyboardType: TextInputType.multiline,
                                      decoration: const InputDecoration(
                                        hintText: 'Request Order.....',
                                        border: InputBorder.none,
                                      ),
                                      onChanged: (text) {
                                        WidgetsBinding.instance
                                            .addPostFrameCallback((_) {
                                          if (_scrollController.hasClients) {
                                            _scrollController.jumpTo(
                                              _scrollController
                                                  .position.maxScrollExtent,
                                            );
                                          }
                                        });
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : const SizedBox(),
                _image != null
                    ? const Expanded(
                        child: Text(
                          "     Send Image....",
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      )
                    : const SizedBox(),
                IconButton(
                  iconSize: 40,
                  color: Colors.green,
                  icon: const Icon(Icons.send),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CameraScreen extends StatefulWidget {
  final CameraDescription camera;
  final String? storeId;
  List<XFile>? newcapturedImages;

  CameraScreen(
      {super.key, required this.camera, this.storeId, this.newcapturedImages});

  @override
  _CameraScreenState createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _cameraController;
  Future<void>? _initializeControllerFuture;
  final List<XFile> _capturedImages = [];

  @override
  void initState() {
    super.initState();
    _initializeCamera();
    _capturedImages.addAll(widget.newcapturedImages ?? []);
  }

  Future<void> _initializeCamera() async {
    _cameraController = CameraController(widget.camera, ResolutionPreset.high);
    _initializeControllerFuture = _cameraController!.initialize();
    await _initializeControllerFuture;
    setState(() {});
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _captureImage() async {
    try {
      await _initializeControllerFuture;
      final image = await _cameraController!.takePicture();
      setState(() {
        _capturedImages.add(image);
      });
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
              ImageListScreen(storeId: widget.storeId, images: _capturedImages),
        ),
      );
    } catch (e) {
      print("Error capturing image: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Camera")),
      body: Column(
        children: [
          Expanded(
            child: FutureBuilder<void>(
              future: _initializeControllerFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.done) {
                  return CameraPreview(_cameraController!);
                } else {
                  return const Center(child: CircularProgressIndicator());
                }
              },
            ),
          ),
          ElevatedButton(
            onPressed: _captureImage,
            child: const Text("Click Image"),
          ),
        ],
      ),
    );
  }
}

class ImageListScreen extends StatefulWidget {
  final List<XFile> images;
  final String? storeId;

  const ImageListScreen({super.key, required this.images, this.storeId});

  @override
  State<ImageListScreen> createState() => _ImageListScreenState();
}

class _ImageListScreenState extends State<ImageListScreen> {
  int num = 0; // For loading state control

  Future<void> _openCamera() async {
    final cameras = await availableCameras();
    final camera = cameras[0];

    await Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => CameraScreen(
          storeId: widget.storeId,
          camera: camera,
          newcapturedImages: widget.images,
        ),
      ),
    );
  }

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
      request.fields['store_id'] = storeId2;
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
      backgroundColor: Colors.grey.shade100,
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
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: widget.images.length + 1,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 18,
            mainAxisSpacing: 18,
            childAspectRatio: 1,
          ),
          itemBuilder: (context, index) {
            if (index == widget.images.length) {
              return InkWell(
                onTap: () async {
                  await _openCamera();
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(width: 0.1, color: Colors.black),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.add_a_photo,
                      size: 60,
                      color: Colors.green,
                    ),
                  ),
                ),
              );
            }

            return ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.file(
                File(widget.images[index].path),
                width: 200,
                height: 200,
                fit: BoxFit.cover,
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          // 🟢 Call the API with image paths
          List<String> imagePaths =
              widget.images.map((xfile) => xfile.path).toList();
          await storeOrderListByAttachments(imagePaths, widget.storeId);
        },
        backgroundColor: Colors.green,
        label: const Row(
          children: [
            Text(
              "Order Request",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(width: 8),
            Icon(Icons.send),
          ],
        ),
      ),
    );
  }
}

// class ImageListScreen extends StatefulWidget {
//   final List<XFile> images;

//   ImageListScreen({required this.images});

//   @override
//   State<ImageListScreen> createState() => _ImageListScreenState();
// }

// class _ImageListScreenState extends State<ImageListScreen> {
//   Future<void> _openCamera() async {
//     final cameras = await availableCameras();
//     final camera = cameras[0];

//     // Navigate to the camera screen
//     await Navigator.pushReplacement(
//       context,
//       MaterialPageRoute(
//         builder: (context) => CameraScreen(
//           camera: camera,
//           newcapturedImages: widget.images,
//           // storeId: widget.storeId,
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey.shade100,
//       appBar: AppBar(
//         backgroundColor: Colors.green,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: Colors.white),
//           onPressed: () => Get.back(),
//         ),
//         title:
//             const Text('Request Orders', style: TextStyle(color: Colors.white)),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(8.0),
//         child: GridView.builder(
//           shrinkWrap: true,
//           physics:
//               const NeverScrollableScrollPhysics(), // Prevents internal scrolling
//           itemCount: widget.images.length + 1, // +1 for "Add More" container
//           gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//             crossAxisCount: 2,
//             crossAxisSpacing: 18,
//             mainAxisSpacing: 18,
//             childAspectRatio: 1,
//           ),
//           itemBuilder: (context, index) {
//             if (index == widget.images.length) {
//               // Show "Add More Images" Container at the end
//               return InkWell(
//                 onTap: () async {
//                   await _openCamera();
//                 },
//                 child: Container(
//                   decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(15),
//                       border: Border.all(width: 0.1, color: Colors.black)),
//                   child: const Center(
//                     child: Icon(
//                       Icons.add_a_photo,
//                       size: 60,
//                       color: Colors.green,
//                     ),
//                   ),
//                 ),
//               );
//             }

//             // Show Images
//             return ClipRRect(
//               borderRadius: BorderRadius.circular(15),
//               child: Image.file(
//                 File(widget.images[index].path),
//                 width: 200,
//                 height: 200,
//                 fit: BoxFit.cover,
//               ),
//             );
//           },
//         ),
//       ),
//       floatingActionButton: FloatingActionButton.extended(
//         onPressed: () async {
//           // yha api call kro aur jitne bhi images ki list hai vo isme
//         },
//         backgroundColor: Colors.green, // Customize button color
//         label: const Row(
//           children: [
//             Text(
//               "Order Request",
//               style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//             ),
//             SizedBox(width: 8), // Space between text and icon
//             Icon(Icons.send),
//           ],
//         ),
//       ),
//     );
//   }
// }
