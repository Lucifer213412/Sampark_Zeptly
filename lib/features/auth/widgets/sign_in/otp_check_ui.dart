import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_snackbar.dart';
import 'package:zapitly_store_at_door/features/auth/controllers/auth_controller.dart';
import 'package:zapitly_store_at_door/features/location/controllers/location_controller.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:http/http.dart' as http;

class Otpcheckui extends StatefulWidget {
  var number;
  Otpcheckui({super.key, this.number});

  @override
  State<Otpcheckui> createState() => _OtpcheckuiState();
}

class _OtpcheckuiState extends State<Otpcheckui> {
  @override
  var loading = false;

  void _updatePersonalInfo(String numberWithCountryCode,
      {var name,
      var phone,
      var logintype,
      var email,
      var refcode,
      var lastname}) {
    AuthController authController = Get.find<AuthController>();

    authController
        .updatePersonalInfo(
      lastname: lastname,
      name: name ?? "",
      phone: phone,
      loginType: logintype,
      email: email ?? "",
      referCode: refcode,
    )
        .then((response) {
      log("{rao s s s ####}");
      if (response.isSuccess) {
        // Get.offAllNamed(RouteHelper.getInitialRoute());
        Get.find<LocationController>()
            .navigateToLocationScreen('sign-in', offNamed: true);
      } else {
        showCustomSnackBar(response.message);
      }
    });
  }

  void sendotp({var otp}) async {
    // Pass the phone number dynamically to the function
    var body = {
      "otp": "${otp}"
    }; // Use dynamic phone number instead of hardcoded one

    // Encode the body to JSON format
    var jsonBody = jsonEncode(body);
    loading = true;
    setState(() {});
    // Send the HTTP POST request
    var response = await http.post(
      Uri.parse("${AppConstants.baseUrl}/api/v1/auth/verify-otp-login"),
      headers: {"Content-Type": "application/json"}, // Set content type to JSON
      body: jsonBody, // Send the encoded body as JSON
    );

    // Decode the response body for debugging
    var responseBody = jsonDecode(response.body);

    log("The response otp otp check ui: $responseBody");

    if (response.statusCode == 200) {
      // If the request was successful, navigate to Otpcheckui
      log("OTP sent successfully: $responseBody");
      // Navigate to Otpcheckui screen
      log("numberdaar oneee email ${responseBody['data']['email']}");
      log("name ${responseBody['data']['name']}");
      log("name ${responseBody['data']['phone']}");
      log("refer id ${responseBody['data']['ref_by']}");

      _updatePersonalInfo(
        '91',
        email: responseBody['data']['email'],
        name: responseBody['data']['f_name'],
        lastname: responseBody['data']['l_name'],
        phone: responseBody['data']['phone'],
        logintype: 'otp',
        refcode: responseBody['data']['ref_by'],
      );
      loading = false;

      setState(() {});
    } else {
      loading = false;
      setState(() {});
      // If the request failed, show a SnackBar with the error
      log("Failed to send OTP: $responseBody");
      var res = jsonDecode(response.body);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${res['errors'][0]['message']}' ?? 'Try later'),
          action: SnackBarAction(
            label: '',
            onPressed: () {
              // You can handle retry logic here
            },
          ),
        ),
      );
    }
  }

  double borderWidth = 0.7;
  String otp = "";

  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Center(
              child: Image.asset(
            Images.logo,
            width: 125,
            // height: 100,
          )),
          Text(
            "Otp sent on your Whatsapp number ${widget.number}",
            style: TextStyle(color: Colors.grey),
          ),
          Center(
            child: Padding(
              padding: EdgeInsets.symmetric(
                  horizontal:
                      context.width > 850 ? 50 : Dimensions.paddingSizeDefault,
                  vertical: 20),
              child: SizedBox(
                width: 340,
                child: PinCodeTextField(
                  length: 6,
                  appContext: context,
                  keyboardType: TextInputType.number,
                  animationType: AnimationType.slide,
                  pinTheme: PinTheme(
                    shape: PinCodeFieldShape.box,
                    fieldHeight: 60,
                    fieldWidth: 50,
                    borderWidth: borderWidth,
                    borderRadius:
                        BorderRadius.circular(Dimensions.radiusDefault),
                    selectedColor: Theme.of(context).primaryColor,
                    selectedFillColor: Colors.white,
                    inactiveFillColor: Theme.of(context).cardColor,
                    inactiveColor: Colors.black,
                    // Theme.of(context).disabledColor,
                    activeColor: Theme.of(context).disabledColor,
                    activeFillColor: Theme.of(context).cardColor,
                    inactiveBorderWidth: borderWidth,
                    selectedBorderWidth: borderWidth,
                    disabledBorderWidth: borderWidth,
                    errorBorderWidth: borderWidth,
                    activeBorderWidth: borderWidth,
                  ),
                  animationDuration: const Duration(milliseconds: 300),
                  backgroundColor: Colors.transparent,
                  onChanged: (value) {
                    // Store the OTP entered by the user
                    otp = value;
                  },
                  enableActiveFill: true,
                  beforeTextPaste: (text) => true,
                ),
              ),
            ),
          ),
          InkWell(
            onTap: () {
              sendotp(otp: otp.trim().toString());
            },
            child: Container(
              decoration: BoxDecoration(
                color: Colors.green,
              ),
              width: 180,
              child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Center(
                    child: loading == true
                        ? const Padding(
                            padding: EdgeInsets.all(4.0),
                            child: Center(
                              child: SizedBox(
                                height: 30,
                                width: 30,
                                child: CircularProgressIndicator(
                                  color: Colors.white,

                                  strokeWidth:
                                      2.0, // Smaller size for the circular progress
                                ),
                              ),
                            ),
                          )
                        : const Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: const Text(
                              "Verify Otp",
                              style:
                                  TextStyle(color: Colors.white, fontSize: 18),
                            ),
                          ),
                  )),
            ),
          )
        ],
      ),
    );
  }
}
