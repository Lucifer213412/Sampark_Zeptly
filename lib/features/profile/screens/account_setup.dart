// ignore_for_file: use_build_context_synchronously

import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:http_parser/http_parser.dart'; // for MediaType

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/common/controllers/theme_controller.dart';
import 'package:zapitly_store_at_door/features/home/screens/location_model.dart';
import 'package:zapitly_store_at_door/features/profile/screens/account_setup_response_model.dart';
import 'package:zapitly_store_at_door/features/profile/screens/camera_screen_account_Setup.dart';
import 'package:zapitly_store_at_door/features/profile/screens/show_image_my.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:http/http.dart' as http;
import 'package:zapitly_store_at_door/util/styles.dart';

class AccountSetup extends StatefulWidget {
  final String? userid;
  const AccountSetup({super.key, this.userid});

  @override
  State<AccountSetup> createState() => _AccountSetupState();
}

class _AccountSetupState extends State<AccountSetup> {
  Map<String, String>? selectedAddressWithId; // Selected address and ID

  final TextEditingController namecontroller = TextEditingController();
  final TextEditingController emailcontroller = TextEditingController();
  final TextEditingController restraname = TextEditingController();
  final TextEditingController completeadress = TextEditingController();
  final TextEditingController pincodecontroller = TextEditingController();
  final TextEditingController floorcontroller = TextEditingController();
  final TextEditingController nearbylandmark = TextEditingController();
  final TextEditingController legalentity = TextEditingController();
  final TextEditingController pannumber = TextEditingController();
  final TextEditingController dateofregistration = TextEditingController();
  final TextEditingController gstcontroller = TextEditingController();
  final TextEditingController cinnumber = TextEditingController();
  DateTime? _lastSnackbarTime; // Define this globally or in a controller

  var latitudesz;
  var longitudesz;
  Future<String?> convertImageToBase64(File? file) async {
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    return base64Encode(bytes);
  }

  Accountsetupinformation? accountsetupinfo;
  var showdata = false;
  Future<void> getaccountsetupinfo() async {
    try {
      showdata = true;
      setState(() {}); // show loading

      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString(AppConstants.token);

      var response = await http.get(
        Uri.parse(
          "https://qa.shigmo.com/shigmo-backend/api/v1/auth/account-info?user_id=${widget.userid}",
        ),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      log("API Response: ${response.body}");

      if (response.statusCode == 200) {
        accountsetupinfo = accountsetupinformationFromJson(response.body);
        final data = accountsetupinfo?.data;

        if (data != null) {
          final businessName = data.businessName;

          final businessType = data.businessType;

          if (businessType != null) {
            final matchedBusiness = businessOptions.firstWhere(
              (option) => option.toLowerCase() == businessType.toLowerCase(),
              orElse: () => '',
            );

            if (matchedBusiness.isNotEmpty) {
              selectedBusiness = matchedBusiness;
            } else {
              selectedBusiness = null;
            }
          }
          selectedAddressWithId = addressesWithId.firstWhere(
            (addressMap) =>
                addressMap['address']?.toLowerCase().trim() ==
                data.address!.toLowerCase().trim(),
            orElse: () => {},
          );

          // Optional: also set other fields if found
          addressid = selectedAddressWithId?['id'] ?? '';
          // ✅ Populate controllers safely
          dateofregistration.text = data.dob.toString() ?? "";
          namecontroller.text = data.name ?? '';
          emailcontroller.text = data.email ?? '';
          restraname.text = data.businessName ?? '';
          completeadress.text = data.address ?? '';
          pincodecontroller.text = data.pincode ?? '';
          floorcontroller.text = data.floor ?? '';
          nearbylandmark.text = data.landmark ?? '';
          legalentity.text = data.legalEntityName ?? '';
          pannumber.text = data.panNumber ?? '';
          gstcontroller.text = data.gstNumber ?? '';
          cinnumber.text = data.cinNumber ?? '';
          gstImageUrl = data.gstImageFullUrl; // assign URL here
          latitudesz = data.latitude;
          longitudesz = data.longitude;
        }

        showdata = false;
        setState(() {}); // update UI after data loaded
      } else {
        showdata = false;
        setState(() {});
        log("Failed to fetch account setup info: ${response.statusCode}");
      }
    } catch (e) {
      showdata = false;
      setState(() {});
      log("The error in Account Setup Info: $e");
    }
  }

  bool showlader = false;
  Future<void> fetchAddress({
    required BuildContext context,
    required dynamic userid,
    required String name,
    required String email,
    required String choosebusiness,
    required String chooselocation,
    required String storename,
    required String completeaddress,
    required String pincode,
    required String floor,
    required String nearby,
    required String pannumber,
    required String legalentity,
    required String dateofregistration,
    required String gstnumber,
    required String cinnumber,
    required String latitudes,
    required String longitudes,
    required File? imagepick,
    required bool status,
  }) async {
    setState(() {
      showing = true;
      showlader = true; // Show loader
    });

    final Uri url = Uri.parse(
      'https://qa.shigmo.com/shigmo-backend/api/v1/auth/account-setup',
    );

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString(AppConstants.token);

      var request = http.MultipartRequest('POST', url);
      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
        'moduleId': '1',
        'zoneId': '[1]',
        'X-localization': 'en',
      });

      // ✅ Add text fields
      request.fields.addAll({
        "user_id": "$userid",
        "name": name,
        "email": email,
        "business_type": choosebusiness,
        "business_name": storename,
        "latitude": latitudes,
        "longitude": longitudes,
        "address": completeaddress,
        "pincode": pincode,
        "floor": floor,
        "landmark": nearby,
        "pan_number": pannumber,
        "legal_entity_name": legalentity,
        "dob": dateofregistration,
        "gst_number": gstnumber,
        "cin_number": cinnumber,
        "status": status ? '1' : '0',
      });

      // ✅ Attach image if exists
      if (imagepick != null) {
        request.files.add(await http.MultipartFile.fromPath(
          'gst_image',
          imagepick.path,
          contentType: MediaType('image', 'jpeg'), // adjust if not JPEG
        ));
      }

      // ✅ Send request
      final response = await request.send();

      if (response.statusCode == 200) {
        setState(() {
          showlader = false;
        });
        final responseBody = await response.stream.bytesToString();
        print('✅ API Success: $responseBody');
        showCustomDialog(context);
      } else {
        setState(() {
          showlader = false;
        });
        final responseBody = await response.stream.bytesToString();
        print('❌ API Failed: ${response.statusCode} $responseBody');
      }
    } catch (e) {
      setState(() {
        showlader = false;
      });
      print('❌ Error: $e');
    } finally {
      setState(() {
        showing = false;
        showlader = false;
      });
    }
  }

  DateTime? selectedDate;

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(), // current date
      firstDate: DateTime(2025, 1, 1), // January 1, 2025
      lastDate: DateTime(2100), // Any future date
    );
    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  final List<String> chooselocationoptions = [
    'Andour heights sector 71',
    'Suncity sector 76',
    'Avenue sector 71',
    'Corona Gracieux sector 76',
  ];
  final List<String> businessOptions = [
    'Restaurant',
    'Grocery',
    'Pharmacy',
    'Ecommerce',
  ];
  String? selectedBusiness;
  String? chooselocation;
  var selecteditem = 1;
  File? _image;

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedFile =
        await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
        log("the image path is the $_image");
      });
    }
  }

  var myCapturedImage;
  Future<void> _openCamera() async {
    final cameras = await availableCameras();
    final camera = cameras[0];

    final XFile? capturedImage = await Navigator.push<XFile>(
      context,
      MaterialPageRoute(
        builder: (context) => Accountcamera(camera: camera),
      ),
    );

    if (capturedImage != null) {
      // Use capturedImage here (e.g. show preview or save it)
      print('Captured Image Path: ${capturedImage.path}');
      setState(() {
        // Save it in a variable, list, etc.
        myCapturedImage = capturedImage; // ✅ Save it
        _image = File(capturedImage.path); // ✅ This converts XFile → File
      });
    }
  }

  List<Map<String, String>> addressesWithId = [];
  var store;
  var show = true;
  var notres = false;

  List<Locationmodel>? locationdart;
  var c = 0;

  Future<void> locationchecksss(var lat, var long) async {
    try {
      var response = await http.get(Uri.parse(
          "${AppConstants.baseUrl}${AppConstants.listOfApartments}?lat=${lat.toString()}&lng=${long.toString()}&radius=1000"));

      if (response.statusCode == 200) {
        var jsondecodes = jsonDecode(response.body);

        if (jsondecodes.isNotEmpty) {
          for (var apartment in jsondecodes) {
            if (apartment['address'] != null &&
                apartment['id'] != null &&
                apartment['pin_code'] != null) {
              if (!addressesWithId
                  .any((a) => a['id'] == apartment['id'].toString())) {
                addressesWithId.add({
                  'address': "${apartment['name']}, ${apartment['address']}",
                  'pincode': apartment['pin_code'].toString(),
                  'id': apartment['id'].toString(),
                  'latitude': apartment['latitude'].toString(),
                  'longitude': apartment['longitude'].toString(),
                });
              }
            }
          }
          store = true;
          setState(() {
            show = false;
          });
        } else {
          c = 2;
          store = false;
          setState(() {
            show = false;
          });
        }
        log("%%%%%%% check society response $jsondecodes");
      } else {
        c = 2;
        notres = true;
        setState(() {
          show = false;
        });
      }
    } catch (e) {
      notres = true;
      c = 2;
      log("%%%%%%% the answers $e");
      setState(() {
        show = false;
      });
    }
  }

  void showCustomDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Container(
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
                Text("Account Setup Successfully",
                    style: robotoRegular.copyWith(
                        fontSize: Dimensions.fontSizeDefault)),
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
                  FocusScope.of(context)
                      .unfocus(); // 👈 Ensure focus is removed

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
                  FocusScope.of(context)
                      .unfocus(); // 👈 Ensure focus is removed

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

  void showCustomSnackBar(BuildContext context, String message,
      {Color backgroundColor = Colors.red}) {
    if (_lastSnackbarTime == null ||
        DateTime.now().difference(_lastSnackbarTime!) >
            const Duration(seconds: 3)) {
      _lastSnackbarTime = DateTime.now();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: backgroundColor,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(milliseconds: 1200),
        ),
      );
    }
  }

  var showing = false;
  var addressid;
  String? gstImageUrl; // for image from API (URL string)

  @override
  void initState() {
    super.initState();

    double userLat = 28.4166;
    double userLong = 77.0269;

    // Call API to load nearby apartments
    getaccountsetupinfo();
    log("the user id is the ${widget.userid}");
    locationchecksss(userLat, userLong);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Account Setup'),
      ),
      body: showdata == true
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Image.asset(Images.logo),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Column(
                          children: [
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      selecteditem = 1;
                                    });
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: (selecteditem == 1 ||
                                              selecteditem == 2 ||
                                              selecteditem == 3)
                                          ? Theme.of(context).primaryColor
                                          : Colors.white,
                                      shape:
                                          BoxShape.circle, // 👈 Circular shape
                                      border: Border.all(
                                        color: (selecteditem == 1 ||
                                                selecteditem == 2 ||
                                                selecteditem == 3)
                                            ? Theme.of(context).primaryColor
                                            : Colors.grey, // 👈 Border color
                                        width: 1.0, // 👈 Border width
                                      ),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Center(
                                        child: Column(
                                          children: [
                                            Text(
                                              "1",
                                              style: TextStyle(
                                                  fontSize: 30,
                                                  color: (selecteditem == 1 ||
                                                          selecteditem == 2 ||
                                                          selecteditem == 3)
                                                      ? Colors.white
                                                      : Colors.grey),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Text(
                                  "  ------------------ ",
                                  style: TextStyle(
                                      color: (selecteditem == 1 ||
                                              selecteditem == 2 ||
                                              selecteditem == 3)
                                          ? Theme.of(context).primaryColor
                                          : Colors.grey),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Row(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(0.0),
                                  child: GestureDetector(
                                    onTap: () {
                                      if (selecteditem == 3) {
                                        setState(() {
                                          selecteditem = 2;
                                        });
                                      }
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: (selecteditem == 2 ||
                                                selecteditem == 3)
                                            ? Theme.of(context).primaryColor
                                            : Colors.white,
                                        shape: BoxShape
                                            .circle, // 👈 Circular shape
                                        border: Border.all(
                                          color: (selecteditem == 2 ||
                                                  selecteditem == 3)
                                              ? Theme.of(context).primaryColor
                                              : Colors.grey, // 👈 Border color
                                          width: 1.0, // 👈 Border width
                                        ),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Center(
                                          child: Column(
                                            children: [
                                              Text(
                                                "2",
                                                style: TextStyle(
                                                    fontSize: 30,
                                                    color: (selecteditem == 2 ||
                                                            selecteditem == 3)
                                                        ? Colors.white
                                                        : Colors.grey),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Text(
                                  "  ------------------ ",
                                  style: TextStyle(
                                      color: (selecteditem == 2 ||
                                              selecteditem == 3)
                                          ? Theme.of(context).primaryColor
                                          : Colors.grey),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Row(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(0.0),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: selecteditem == 3
                                          ? Theme.of(context).primaryColor
                                          : Colors.white,
                                      shape:
                                          BoxShape.circle, // 👈 Circular shape
                                      border: Border.all(
                                        color: selecteditem == 3
                                            ? Theme.of(context).primaryColor
                                            : Colors.grey, // 👈 Border color
                                        width: 1.0, // 👈 Border width
                                      ),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Center(
                                        child: Column(
                                          children: [
                                            Text(
                                              "3",
                                              style: TextStyle(
                                                  fontSize: 30,
                                                  color: selecteditem == 3
                                                      ? Colors.white
                                                      : Colors.grey),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                    const Row(
                      children: [
                        Text("   Owner Details   "),
                        Text("     Outlet Details   "),
                        Text("  Business Details  "),
                      ],
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    selecteditem == 1
                        ? Column(
                            children: [
                              SizedBox(
                                height: 55,
                                width: ResponsiveHelper.isDesktop(context)
                                    ? 360
                                    : 350,
                                child: Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(0, 0, 0, 8),
                                  child: TextFormField(
                                    keyboardType: TextInputType.name,
                                    controller: namecontroller,
                                    decoration: InputDecoration(
                                      prefixIcon: Padding(
                                        padding: const EdgeInsets.all(
                                            12.0), // Adjust padding for better alignment
                                        child: Image.asset(
                                          Images.user,
                                          width: 24,
                                          height: 24,
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                      labelText: 'Name',
                                      hintText: 'Name',
                                      hintStyle: const TextStyle(
                                          color:
                                              Colors.grey), // Reduced intensity
                                      // Green border color when not focused
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide(
                                            color: Colors.grey.shade300,
                                            width: 0.5),
                                      ),
                                      // Green border color when focused
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: const BorderSide(
                                            color: Colors.green, width: 1.0),
                                      ),
                                      // Green color for the label and hint text
                                      labelStyle:
                                          const TextStyle(color: Colors.grey),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(
                                height: 10,
                              ),
                              SizedBox(
                                height: 55,
                                width: ResponsiveHelper.isDesktop(context)
                                    ? 360
                                    : 350,
                                child: Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(0, 0, 0, 8),
                                  child: TextFormField(
                                    keyboardType: TextInputType.emailAddress,
                                    controller: emailcontroller,
                                    decoration: InputDecoration(
                                      prefixIcon: Padding(
                                        padding: const EdgeInsets.all(
                                            12.0), // Adjust padding for better alignment
                                        child: Image.asset(
                                          Images.emailIcon,
                                          width: 24,
                                          height: 24,
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                      labelText: 'Email',
                                      hintText: 'Email',
                                      hintStyle: const TextStyle(
                                          color:
                                              Colors.grey), // Reduced intensity
                                      // Green border color when not focused
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide(
                                            color: Colors.grey.shade300,
                                            width: 0.5),
                                      ),
                                      // Green border color when focused
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: const BorderSide(
                                            color: Colors.green, width: 1.0),
                                      ),
                                      // Green color for the label and hint text
                                      labelStyle:
                                          const TextStyle(color: Colors.grey),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(
                                height: 10,
                              ),
                              SizedBox(
                                height: 55,
                                width: ResponsiveHelper.isDesktop(context)
                                    ? 360
                                    : 350,
                                child: DropdownButtonFormField<String>(
                                  value:
                                      selectedBusiness, // can be null initially
                                  decoration: const InputDecoration(
                                    labelText: 'Choose Business',
                                    labelStyle: TextStyle(color: Colors.grey),
                                    border: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Colors.grey,
                                        width: 0.1,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Colors.grey,
                                        width: 0.1,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Colors.grey,
                                        width: 0.5,
                                      ),
                                    ),
                                  ),
                                  items: businessOptions.map((String value) {
                                    return DropdownMenuItem<String>(
                                      value: value,
                                      child: Text(
                                        value,
                                        style: const TextStyle(
                                            color: Colors.grey,
                                            fontWeight: FontWeight.w400),
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (String? newValue) {
                                    setState(() {
                                      selectedBusiness = newValue;
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(
                                height: 20,
                              ),
                              GestureDetector(
                                onTap: () {
                                  String name = namecontroller.text.trim();
                                  String email = emailcontroller.text.trim();
                                  final emailRegex = RegExp(
                                      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

                                  if (name.isEmpty || name.length < 4) {
                                    showCustomSnackBar(context,
                                        "Please enter proper your name");
                                    return;
                                  }

                                  if (email.isEmpty) {
                                    showCustomSnackBar(
                                        context, "Please enter your email");
                                    return;
                                  }

                                  if (!emailRegex.hasMatch(email)) {
                                    showCustomSnackBar(context,
                                        "Please enter a valid email address");
                                    return;
                                  }
                                  if (selectedBusiness?.isEmpty ?? true) {
                                    showCustomSnackBar(
                                        context, "Please choose business type");
                                    return;
                                  }

                                  // If all validations pass
                                  setState(() {
                                    selecteditem = 2;
                                  });
                                  FocusScope.of(context).unfocus();
                                },
                                child: Container(
                                  width: ResponsiveHelper.isDesktop(context)
                                      ? 360
                                      : 350,
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      color: Theme.of(context).primaryColor),
                                  child: const Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(8.0),
                                      child: Text(
                                        "Next",
                                        style: TextStyle(
                                            color: Colors.white, fontSize: 18),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        : selecteditem == 2
                            ? Column(
                                children: [
                                  // const SizedBox(
                                  //   height: 10,
                                  // ),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  SizedBox(
                                    height: 55,
                                    width: ResponsiveHelper.isDesktop(context)
                                        ? 360
                                        : 350,
                                    child: Padding(
                                      padding:
                                          const EdgeInsets.fromLTRB(0, 0, 0, 8),
                                      child: TextFormField(
                                        keyboardType: TextInputType.name,
                                        controller: restraname,
                                        decoration: InputDecoration(
                                          prefixIcon: Padding(
                                            padding: const EdgeInsets.all(
                                                12.0), // Adjust padding for better alignment
                                            child: Image.asset(
                                              Images.storeIcon,
                                              color: Colors.grey,
                                              width: 24,
                                              height: 24,
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                          labelText: 'Store Name',
                                          hintText: 'Store Name',
                                          hintStyle: const TextStyle(
                                              color: Colors
                                                  .grey), // Reduced intensity
                                          // Green border color when not focused
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            borderSide: BorderSide(
                                                color: Colors.grey.shade300,
                                                width: 0.5),
                                          ),
                                          // Green border color when focused
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            borderSide: const BorderSide(
                                                color: Colors.green,
                                                width: 1.0),
                                          ),
                                          // Green color for the label and hint text
                                          labelStyle: const TextStyle(
                                              color: Colors.grey),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 5,
                                  ),
                                  SizedBox(
                                    height: 55,
                                    width: ResponsiveHelper.isDesktop(context)
                                        ? 360
                                        : 350,
                                    child: Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal:
                                              8.0), // Padding around text
                                      decoration: BoxDecoration(
                                        borderRadius:
                                            BorderRadius.circular(12.0),
                                        color: Colors.white, // Background color
                                        border: Border.all(
                                          color: Colors
                                              .grey.shade300, // Border color
                                          width: 0.5, // Border width
                                        ),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(0.0),
                                        child:
                                            DropdownButton<Map<String, String>>(
                                          value: selectedAddressWithId,
                                          hint: const Text(
                                            "Select Location",
                                            style: const TextStyle(
                                                color: Colors.black),
                                          ),
                                          items: addressesWithId.map(
                                              (Map<String, String>
                                                  addressWithId) {
                                            bool isSelected =
                                                selectedAddressWithId ==
                                                    addressWithId;

                                            return DropdownMenuItem<
                                                Map<String, String>>(
                                              value: addressWithId,
                                              child: Container(
                                                margin: const EdgeInsets
                                                    .symmetric(
                                                    vertical:
                                                        10.0), // <-- margin between items
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Container(
                                                      height: 15,
                                                      width: 15,
                                                      decoration: BoxDecoration(
                                                        border: Border.all(
                                                          width: 1.5,
                                                          color: Colors
                                                              .black, // Always black outer border
                                                        ),
                                                        shape: BoxShape.circle,
                                                      ),
                                                      child: isSelected
                                                          ? Padding(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .all(
                                                                      3.0), // margin inside border
                                                              child: Container(
                                                                decoration:
                                                                    const BoxDecoration(
                                                                  color: Colors
                                                                      .green, // inner red circle
                                                                  shape: BoxShape
                                                                      .circle,
                                                                ),
                                                              ),
                                                            )
                                                          : null,
                                                    ),
                                                    const SizedBox(width: 10),
                                                    Expanded(
                                                      child: Text(
                                                          "${addressWithId['address']}."),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                          style: const TextStyle(
                                              color: Colors
                                                  .black), // Text color inside the dropdown
                                          icon: const Icon(
                                              Icons.arrow_drop_down,
                                              color: Colors
                                                  .black), // Arrow icon color
                                          isExpanded: true,
                                          underline:
                                              Container(), // No underline under the dropdown
                                          itemHeight: null,

                                          selectedItemBuilder:
                                              (BuildContext context) {
                                            return addressesWithId.map(
                                                (Map<String, String>
                                                    addressWithId) {
                                              return Align(
                                                alignment: Alignment.centerLeft,
                                                child: Text(
                                                  "${addressWithId['address']}.", // Only text when collapsed
                                                  style: const TextStyle(
                                                      color: Colors.black),
                                                ),
                                              );
                                            }).toList();
                                          },

                                          onChanged:
                                              (Map<String, String>? newValue) {
                                            setState(() {
                                              selectedAddressWithId = newValue;
                                              addressid = newValue?['id'] ?? '';
                                              pincodecontroller.text =
                                                  newValue?['pincode'] ?? '';
                                              completeadress.text =
                                                  newValue?['address'] ?? '';
                                              latitudesz =
                                                  newValue?['latitude'] ?? '';
                                              longitudesz =
                                                  newValue?['longitude'] ?? '';
                                              // ctcontroller.text =
                                              //     newValue?['address'] ?? '';
                                              // latitude = newValue?['latitude']; // 🆕
                                              // longitude = newValue?['longitude'];
                                              // log("The address ${ctcontroller.text.toString()} --- ${newValue?['latitude'] ?? ''} -- $longitude  $addressid"); // Set selected address to the TextField
                                            });
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  SizedBox(
                                    width: ResponsiveHelper.isDesktop(context)
                                        ? 360
                                        : 350,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        SizedBox(
                                          height: 55,
                                          width: 170,
                                          child: Padding(
                                            padding: const EdgeInsets.fromLTRB(
                                                0, 0, 0, 8),
                                            child: TextFormField(
                                              keyboardType:
                                                  TextInputType.number,
                                              controller: pincodecontroller,
                                              decoration: InputDecoration(
                                                prefixIcon: Padding(
                                                  padding: const EdgeInsets.all(
                                                      12.0),
                                                  child: Image.asset(
                                                    Images.pinterest,
                                                    color: Colors.grey,
                                                    width: 24,
                                                    height: 24,
                                                    fit: BoxFit.contain,
                                                  ),
                                                ),
                                                labelText: 'Pincode',
                                                hintText: 'Pincode',
                                                hintStyle: const TextStyle(
                                                    color: Colors.grey),
                                                enabledBorder:
                                                    OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  borderSide: BorderSide(
                                                      color:
                                                          Colors.grey.shade300,
                                                      width: 0.5),
                                                ),
                                                focusedBorder:
                                                    OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  borderSide: const BorderSide(
                                                      color: Colors.green,
                                                      width: 1.0),
                                                ),
                                                // Green color for the label and hint text
                                                labelStyle: const TextStyle(
                                                    color: Colors.grey),
                                              ),
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          height: 55,
                                          width: 170,
                                          child: Padding(
                                            padding: const EdgeInsets.fromLTRB(
                                                0, 0, 0, 8),
                                            child: TextFormField(
                                              keyboardType: TextInputType.name,
                                              controller: floorcontroller,
                                              decoration: InputDecoration(
                                                prefixIcon: Padding(
                                                  padding: const EdgeInsets.all(
                                                      12.0), // Adjust padding for better alignment
                                                  child: Image.asset(
                                                    Images.house,
                                                    color: Colors.grey,
                                                    width: 24,
                                                    height: 24,
                                                    fit: BoxFit.contain,
                                                  ),
                                                ),
                                                labelText: 'Floor',
                                                hintText: 'Floor',
                                                hintStyle: const TextStyle(
                                                    color: Colors
                                                        .grey), // Reduced intensity
                                                // Green border color when not focused
                                                enabledBorder:
                                                    OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  borderSide: BorderSide(
                                                      color:
                                                          Colors.grey.shade300,
                                                      width: 0.5),
                                                ),
                                                // Green border color when focused
                                                focusedBorder:
                                                    OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  borderSide: const BorderSide(
                                                      color: Colors.green,
                                                      width: 1.0),
                                                ),
                                                // Green color for the label and hint text
                                                labelStyle: const TextStyle(
                                                    color: Colors.grey),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  SizedBox(
                                    height: 55,
                                    width: ResponsiveHelper.isDesktop(context)
                                        ? 360
                                        : 350,
                                    child: Padding(
                                      padding:
                                          const EdgeInsets.fromLTRB(0, 0, 0, 8),
                                      child: TextFormField(
                                        keyboardType: TextInputType.name,
                                        controller: nearbylandmark,
                                        decoration: InputDecoration(
                                          prefixIcon: Padding(
                                            padding: const EdgeInsets.all(
                                                12.0), // Adjust padding for better alignment
                                            child: Image.asset(
                                              Images.language,
                                              color: Colors.grey,
                                              width: 24,
                                              height: 24,
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                          labelText: 'Nearby Landmark',
                                          hintText: 'Nearby Landmark',
                                          hintStyle: const TextStyle(
                                              color: Colors
                                                  .grey), // Reduced intensity
                                          // Green border color when not focused
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            borderSide: BorderSide(
                                                color: Colors.grey.shade300,
                                                width: 0.5),
                                          ),
                                          // Green border color when focused
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            borderSide: const BorderSide(
                                                color: Colors.green,
                                                width: 1.0),
                                          ),
                                          // Green color for the label and hint text
                                          labelStyle: const TextStyle(
                                              color: Colors.grey),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        String storenamedetailses =
                                            restraname.text.trim();
                                        String completeadresses =
                                            completeadress.text.trim();
                                        String pincodes =
                                            pincodecontroller.text.trim();
                                        String floores =
                                            floorcontroller.text.trim();
                                        String nearbylandes =
                                            nearbylandmark.text.trim();
                                        log("the choice is location $chooselocation");
                                        // if (chooselocation?.isEmpty ?? true) {
                                        //   showCustomSnackBar(
                                        //       context, "Please choose location");
                                        //   return;
                                        // }
                                        if (storenamedetailses.isEmpty ||
                                            storenamedetailses.length < 4) {
                                          showCustomSnackBar(context,
                                              "Please enter proper store name");
                                          return;
                                        }

                                        if (completeadresses.isEmpty ||
                                            completeadresses.length < 4) {
                                          showCustomSnackBar(context,
                                              "Please enter complete address");
                                          return;
                                        }

                                        if (pincodes.isEmpty ||
                                            pincodes.length < 4) {
                                          showCustomSnackBar(
                                              context, "Please select address");
                                          return;
                                        }
                                        if (floores.isEmpty) {
                                          showCustomSnackBar(context,
                                              "Please enter proper floor");
                                          return;
                                        }
                                        if (nearbylandes.isEmpty ||
                                            nearbylandes.length < 4) {
                                          showCustomSnackBar(context,
                                              "Please enter proper landmark");
                                          return;
                                        }
                                        FocusScope.of(context).unfocus();

                                        selecteditem = 3;
                                      });
                                    },
                                    child: Container(
                                      width: ResponsiveHelper.isDesktop(context)
                                          ? 360
                                          : 350,
                                      decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          color:
                                              Theme.of(context).primaryColor),
                                      child: const Center(
                                        child: Padding(
                                          padding: EdgeInsets.all(8.0),
                                          child: Text(
                                            "Next",
                                            style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 18),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                children: [
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  SizedBox(
                                    height: 55,
                                    width: ResponsiveHelper.isDesktop(context)
                                        ? 360
                                        : 350,
                                    child: Padding(
                                      padding:
                                          const EdgeInsets.fromLTRB(0, 0, 0, 8),
                                      child: TextFormField(
                                        keyboardType:
                                            TextInputType.emailAddress,
                                        controller: pannumber,
                                        decoration: InputDecoration(
                                          prefixIcon: Padding(
                                            padding: const EdgeInsets.all(
                                                12.0), // Adjust padding for better alignment
                                            child: Image.asset(
                                              Images.termsIcon,
                                              color: Colors.grey,
                                              width: 24,
                                              height: 24,
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                          labelText: 'Pan Number',
                                          hintText: 'Pan Number',
                                          hintStyle: const TextStyle(
                                              color: Colors
                                                  .grey), // Reduced intensity
                                          // Green border color when not focused
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            borderSide: BorderSide(
                                                color: Colors.grey.shade300,
                                                width: 0.5),
                                          ),
                                          // Green border color when focused
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            borderSide: const BorderSide(
                                                color: Colors.green,
                                                width: 1.0),
                                          ),
                                          // Green color for the label and hint text
                                          labelStyle: const TextStyle(
                                              color: Colors.grey),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  SizedBox(
                                    height: 55,
                                    width: ResponsiveHelper.isDesktop(context)
                                        ? 360
                                        : 350,
                                    child: Padding(
                                      padding:
                                          const EdgeInsets.fromLTRB(0, 0, 0, 8),
                                      child: TextFormField(
                                        keyboardType: TextInputType.name,
                                        controller: legalentity,
                                        decoration: InputDecoration(
                                          prefixIcon: Padding(
                                            padding: const EdgeInsets.all(
                                                12.0), // Adjust padding for better alignment
                                            child: Image.asset(
                                              Images.termsIcon,
                                              color: Colors.grey,
                                              width: 24,
                                              height: 24,
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                          labelText: 'Legal Entity',
                                          hintText: 'Legal Entity',
                                          hintStyle: const TextStyle(
                                              color: Colors
                                                  .grey), // Reduced intensity
                                          // Green border color when not focused
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            borderSide: BorderSide(
                                                color: Colors.grey.shade300,
                                                width: 0.5),
                                          ),
                                          // Green border color when focused
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            borderSide: const BorderSide(
                                                color: Colors.green,
                                                width: 1.0),
                                          ),
                                          // Green color for the label and hint text
                                          labelStyle: const TextStyle(
                                              color: Colors.grey),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  Container(
                                    height: 55,
                                    width: ResponsiveHelper.isDesktop(context)
                                        ? 360
                                        : 350,
                                    margin: const EdgeInsets.only(bottom: 8),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: Colors.grey.shade300,
                                        width: 0.5,
                                      ),
                                    ),
                                    child: Center(
                                      child: TextFormField(
                                        readOnly: true,
                                        controller: dateofregistration,
                                        onTap: () async {
                                          final DateTime? picked =
                                              await showDatePicker(
                                            context: context,
                                            initialDate: DateTime.now(),
                                            firstDate: DateTime(2025, 1, 1),
                                            lastDate: DateTime(2100),
                                          );
                                          if (picked != null) {
                                            dateofregistration.text =
                                                "${picked.day.toString().padLeft(2, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.year}";
                                            setState(
                                                () {}); // Refresh the UI to show the new value
                                          }
                                        },
                                        style: TextStyle(
                                          color: dateofregistration.text.isEmpty
                                              ? Colors.grey
                                              : Colors.black,
                                        ),
                                        decoration: InputDecoration(
                                          prefixIcon: Padding(
                                            padding: const EdgeInsets.all(12.0),
                                            child: Image.asset(
                                              Images.noDataFound,
                                              color: Colors.grey,
                                              width: 24,
                                              height: 24,
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                          hintText:
                                              'Choose Date of Registration',
                                          hintStyle: const TextStyle(
                                              color: Colors.grey),
                                          border: InputBorder.none,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 16),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  SizedBox(
                                    height: 55,
                                    width: ResponsiveHelper.isDesktop(context)
                                        ? 360
                                        : 350,
                                    child: Padding(
                                      padding:
                                          const EdgeInsets.fromLTRB(0, 0, 0, 8),
                                      child: TextFormField(
                                        autofocus: false,
                                        keyboardType:
                                            TextInputType.emailAddress,
                                        controller: gstcontroller,
                                        decoration: InputDecoration(
                                          prefixIcon: Padding(
                                            padding: const EdgeInsets.all(
                                                12.0), // Adjust padding for better alignment
                                            child: Image.asset(
                                              Images.trackOrderAccept,
                                              color: Colors.grey,
                                              width: 24,
                                              height: 24,
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                          labelText: 'Gst Number',
                                          hintText: 'Gst Number',
                                          hintStyle: const TextStyle(
                                              color: Colors
                                                  .grey), // Reduced intensity
                                          // Green border color when not focused
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            borderSide: BorderSide(
                                                color: Colors.grey.shade300,
                                                width: 0.5),
                                          ),
                                          // Green border color when focused
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            borderSide: const BorderSide(
                                                color: Colors.green,
                                                width: 1.0),
                                          ),
                                          // Green color for the label and hint text
                                          labelStyle: const TextStyle(
                                              color: Colors.grey),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      FocusScope.of(context).unfocus();
                                      _showUploadDialog(
                                          context); // 👈 Call the dialog slightly after unfocus
                                    },
                                    child: Container(
                                      height: 55,
                                      width: ResponsiveHelper.isDesktop(context)
                                          ? 360
                                          : 350,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: Colors.grey.shade300,
                                          width: 0.5,
                                        ),
                                      ),
                                      alignment: Alignment.centerLeft,
                                      child: Row(
                                        children: [
                                          const SizedBox(
                                            width: 10,
                                          ),
                                          const Icon(
                                            Icons.document_scanner,
                                            color: Colors.grey,
                                          ),
                                          Expanded(
                                            child: _image != null
                                                ? Text(
                                                    _image!.path
                                                        .split('/')
                                                        .last, // show file name
                                                    style: const TextStyle(
                                                        color: Colors.grey),
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  )
                                                : gstImageUrl != null &&
                                                        gstImageUrl!.isNotEmpty
                                                    ? Text(
                                                        "Existing: ${gstImageUrl!.split('/').last}",
                                                        style: const TextStyle(
                                                            color: Colors.grey),
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      )
                                                    : const Text(
                                                        "  Upload Document",
                                                        style: TextStyle(
                                                            color: Colors.grey),
                                                      ),
                                          ),
                                          InkWell(
                                            onTap: () {
                                              Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) =>
                                                        Showimage(
                                                            imageUrl:
                                                                gstImageUrl ??
                                                                    ""),
                                                  ));
                                            },
                                            child: Container(
                                                decoration: BoxDecoration(
                                                    color: Theme.of(context)
                                                        .primaryColor,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10)),
                                                child: const Padding(
                                                  padding:
                                                      const EdgeInsets.all(8.0),
                                                  child: Text(
                                                    "preview",
                                                    style: TextStyle(
                                                        color: Colors.white),
                                                  ),
                                                )),
                                          )
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  SizedBox(
                                    height: 55,
                                    width: ResponsiveHelper.isDesktop(context)
                                        ? 360
                                        : 350,
                                    child: Padding(
                                      padding:
                                          const EdgeInsets.fromLTRB(0, 0, 0, 8),
                                      child: TextFormField(
                                        keyboardType: TextInputType.name,
                                        controller: cinnumber,
                                        decoration: InputDecoration(
                                          prefixIcon: Padding(
                                            padding: const EdgeInsets.all(
                                                12.0), // Adjust padding for better alignment
                                            child: Image.asset(
                                              Images.termsIcon,
                                              color: Colors.grey,
                                              width: 24,
                                              height: 24,
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                          labelText: 'Cin Number',
                                          hintText: 'Cin Number',
                                          hintStyle: const TextStyle(
                                              color: Colors
                                                  .grey), // Reduced intensity
                                          // Green border color when not focused
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            borderSide: BorderSide(
                                                color: Colors.grey.shade300,
                                                width: 0.5),
                                          ),
                                          // Green border color when focused
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            borderSide: const BorderSide(
                                                color: Colors.green,
                                                width: 1.0),
                                          ),
                                          // Green color for the label and hint text
                                          labelStyle: const TextStyle(
                                              color: Colors.grey),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  GestureDetector(
                                    onTap: () async {
                                      setState(() async {
                                        String pancardes =
                                            pannumber.text.trim();
                                        String legalentityes =
                                            legalentity.text.trim();
                                        String dateofregisteres =
                                            dateofregistration.text.trim();
                                        String gstnumbers =
                                            gstcontroller.text.trim();
                                        String citinumber =
                                            cinnumber.text.trim();
                                        log("the choice is location $chooselocation");
                                        // if (chooselocation?.isEmpty ?? true) {
                                        //   showCustomSnackBar(
                                        //       context, "Please choose location");
                                        //   return;
                                        // }
                                        if (pancardes.isEmpty ||
                                            pancardes.length < 8) {
                                          showCustomSnackBar(context,
                                              "Please enter pan number");
                                          return;
                                        }

                                        if (legalentityes.isEmpty ||
                                            legalentityes.length < 4) {
                                          showCustomSnackBar(context,
                                              "Please enter legal entity");
                                          return;
                                        }

                                        if (dateofregisteres.isEmpty ||
                                            dateofregisteres.length < 4) {
                                          showCustomSnackBar(context,
                                              "Please enter date of regsiter");
                                          return;
                                        }
                                        if (gstnumbers.isEmpty ||
                                            gstnumbers.length < 7) {
                                          showCustomSnackBar(context,
                                              "Please enter proper gst number");
                                          return;
                                        }
                                        if (citinumber.isEmpty ||
                                            citinumber.length < 4) {
                                          showCustomSnackBar(context,
                                              "please enter proper cin number");
                                          return;
                                        }

                                        fetchAddress(
                                          email: emailcontroller.text.trim(),
                                          choosebusiness: selectedBusiness
                                              .toString(), // If it's not a controller
                                          chooselocation: chooselocation
                                              .toString(), // Assuming it's a string
                                          completeaddress:
                                              completeadress.text.trim(),
                                          pincode:
                                              pincodecontroller.text.trim(),
                                          floor: floorcontroller.text.trim(),
                                          nearby: nearbylandmark.text
                                              .trim(), // ✅ correct

                                          pannumber: pannumber.text.trim(),
                                          legalentity: legalentity.text.trim(),
                                          dateofregistration:
                                              dateofregistration.text.trim(),
                                          cinnumber: cinnumber.text.trim(),
                                          gstnumber: gstcontroller.text.trim(),
                                          latitudes:
                                              '${latitudesz}', // Replace with actual lat if needed
                                          longitudes:
                                              '${longitudesz}', // Replace with actual long if needed
                                          status:
                                              true, // Or use a boolean if required
                                          storename: restraname.text.trim(),
                                          userid:
                                              '${widget.userid}', // Replace with dynamic user ID if needed
                                          imagepick:
                                              _image, // Replace with actual file/image string
                                          context: context,
                                          name: namecontroller.text.trim(),
                                        );

                                        selecteditem = 3;
                                      });
                                    },
                                    child: Container(
                                      width: ResponsiveHelper.isDesktop(context)
                                          ? 360
                                          : 350,
                                      decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          color:
                                              Theme.of(context).primaryColor),
                                      child: Center(
                                        child: Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: showlader
                                              ? const CircularProgressIndicator(
                                                  color: Colors.white,
                                                )
                                              : const Text(
                                                  "Submit",
                                                  style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 18),
                                                ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                  ],
                ),
              ),
            ),
    );
  }
}
