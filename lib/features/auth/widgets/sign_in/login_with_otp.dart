import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zapitly_store_at_door/common/models/config_model.dart';
import 'package:zapitly_store_at_door/features/auth/widgets/sign_in/otp_check_ui.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:http/http.dart' as http;

class Loginwithotpui extends StatefulWidget {
  const Loginwithotpui({super.key});

  @override
  State<Loginwithotpui> createState() => _LoginwithotpuiState();
}

class _LoginwithotpuiState extends State<Loginwithotpui> {
  @override
  var loading = false;
  void sendotp({var number}) async {
    // Pass the phone number dynamically to the function
    var body = {
      "phone": "+91${number}"
    }; // Use dynamic phone number instead of hardcoded one

    // Encode the body to JSON format
    var jsonBody = jsonEncode(body);
    loading = true;
    setState(() {});

    // Send the HTTP POST request
    var response = await http.post(
      Uri.parse("${AppConstants.baseUrl}/api/v1/auth/send-otp-login"),
      headers: {"Content-Type": "application/json"}, // Set content type to JSON
      body: jsonBody, // Send the encoded body as JSON
    );

    // Decode the response body for debugging
    var responseBody = jsonDecode(response.body);

    log("The response otp login otp: $responseBody");

    if (response.statusCode == 200) {
      // If the request was successful, navigate to Otpcheckui
      log("OTP sent successfully: $responseBody");
      Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => Otpcheckui(
                  number: number,
                )), // Navigate to Otpcheckui screen
      );
      loading = false;

      setState(() {});
    } else {
      // If the request failed, show a SnackBar with the error
      loading = false;
      setState(() {});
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
      setState(() {});
    }
    setState(() {});
  }

  var controller = TextEditingController();
  Widget build(BuildContext context) {
    return Scaffold(
        body: SafeArea(
            child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
          Center(child: Image.asset(Images.logo, width: 125)),
          // const SizedBox(height: Dimensions.paddingSizeExtraLarge),
          SizedBox(
            width: ResponsiveHelper.isDesktop(context) ? 360 : 350,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(0, 0, 0, 8),
              child: TextFormField(
                keyboardType: TextInputType.number,
                controller: controller,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly, // ✅ Sirf digits (0-9)
                  LengthLimitingTextInputFormatter(10), // ✅ Max 10 digits
                ],
                decoration: const InputDecoration(
                  labelText: 'Phone',
                  hintText: 'Phone',
                  hintStyle: TextStyle(color: Colors.grey), // Reduced intensity
                  // Green border color when not focused
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.green, width: 1.0),
                  ),
                  // Green border color when focused
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.green, width: 1.0),
                  ),
                  // Green color for the label and hint text
                  labelStyle: TextStyle(color: Colors.grey),
                ),
              ),
            ),
          ),
          InkWell(
            onTap: () {
              if (controller.text.length < 9) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text("Proper mobile number"),
                    duration: const Duration(seconds: 1),
                    action: SnackBarAction(
                      label: '',
                      onPressed: () {
                        // You can handle retry logic here
                      },
                    ),
                  ),
                );
              } else {
                sendotp(number: controller.text.trim());
              }
            },
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(
                width: 180,
                decoration: BoxDecoration(
                  color: Colors.green,
                ),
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
                            "Send Otp",
                            style: TextStyle(color: Colors.white, fontSize: 18),
                          ),
                        ),
                ),
              ),
            ),
          )
        ])));
  }
}
