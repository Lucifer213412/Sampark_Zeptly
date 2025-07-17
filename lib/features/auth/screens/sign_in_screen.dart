import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:zapitly_store_at_door/features/auth/widgets/condition_check_box_widget.dart';
import 'package:zapitly_store_at_door/features/auth/widgets/sign_in/login_with_otp.dart';
import 'package:zapitly_store_at_door/features/auth/widgets/sign_in/otp_check_ui.dart';
import 'package:zapitly_store_at_door/features/auth/widgets/sign_in/sign_in_view.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/helper/route_helper.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/common/widgets/menu_drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/styles.dart';

class SignInScreen extends StatefulWidget {
  final bool exitFromApp;
  final bool backFromThis;
  final bool fromNotification;
  final bool fromResetPassword;

  const SignInScreen({
    super.key,
    required this.exitFromApp,
    required this.backFromThis,
    this.fromNotification = false,
    this.fromResetPassword = false,
  });

  @override
  SignInScreenState createState() => SignInScreenState();
}

class SignInScreenState extends State<SignInScreen> {
  bool _canExit = GetPlatform.isWeb ? true : false;
  String _authMethod = "login"; // Default selection: Login with OTP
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

    log("The response otp signing screen: $responseBody");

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
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: Navigator.canPop(context),
      onPopInvokedWithResult: (didPop, result) async {
        if (widget.fromNotification || widget.fromResetPassword) {
          Navigator.pushNamed(context, RouteHelper.getInitialRoute());
        } else if (widget.exitFromApp) {
          if (_canExit) {
            if (GetPlatform.isAndroid) {
              SystemNavigator.pop();
            } else if (GetPlatform.isIOS) {
              exit(0);
            } else {
              Navigator.pushNamed(context, RouteHelper.getInitialRoute());
            }
          } else {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text('back_press_again_to_exit'.tr,
                  style: const TextStyle(color: Colors.white)),
              behavior: SnackBarBehavior.floating,
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
              margin: const EdgeInsets.all(Dimensions.paddingSizeSmall),
            ));
            _canExit = true;
            Timer(const Duration(seconds: 2), () {
              _canExit = false;
            });
          }
        } else {
          return;
        }
      },
      child: Scaffold(
        backgroundColor: ResponsiveHelper.isDesktop(context)
            ? Colors.transparent
            : Theme.of(context).cardColor,
        appBar: (ResponsiveHelper.isDesktop(context)
            ? null
            : !widget.exitFromApp
                ? AppBar(
                    leading: IconButton(
                      onPressed: () {
                        if (widget.fromNotification ||
                            widget.fromResetPassword) {
                          Navigator.pushNamed(
                              context, RouteHelper.getInitialRoute());
                        } else {
                          Get.back();
                        }
                      },
                      icon: Icon(Icons.arrow_back_ios_rounded,
                          color: Theme.of(context).textTheme.bodyLarge!.color),
                    ),
                    elevation: 0,
                    backgroundColor: Theme.of(context).cardColor,
                    actions: const [SizedBox()],
                  )
                : null),
        endDrawer: const MenuDrawer(),
        endDrawerEnableOpenDragGesture: false,
        body: SafeArea(
          child: Container(
            width: context.width > 700 ? 500 : context.width,
            padding: context.width > 700
                ? const EdgeInsets.all(50)
                : const EdgeInsets.symmetric(
                    horizontal: Dimensions.paddingSizeExtraLarge),
            margin: context.width > 700
                ? const EdgeInsets.all(50)
                : EdgeInsets.zero,
            decoration: context.width > 700
                ? BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                    boxShadow: ResponsiveHelper.isDesktop(context)
                        ? null
                        : const [
                            BoxShadow(
                                color: Colors.black12,
                                blurRadius: 5,
                                spreadRadius: 1)
                          ],
                  )
                : null,
            child: SingleChildScrollView(
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  // crossAxisAlignment: ,
                  children: [
                    ResponsiveHelper.isDesktop(context)
                        ? Align(
                            alignment: Alignment.topRight,
                            child: IconButton(
                              onPressed: () => Get.back(),
                              icon: const Icon(Icons.clear),
                            ),
                          )
                        : const SizedBox(),
                    Image.asset(Images.logo, width: 125),
                    const SizedBox(height: Dimensions.paddingSizeExtremeLarge),
                    Align(
                      alignment: Alignment.topLeft,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            // mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    height: 20,
                                    width: 20,
                                    child: Radio<String>(
                                      value: "login",
                                      groupValue: _authMethod,
                                      onChanged: (value) {
                                        setState(() {
                                          _authMethod = value!;
                                        });
                                      },
                                    ),
                                  ),
                                  SizedBox(
                                    width: 3,
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _authMethod = "login";
                                      });
                                    },
                                    child: const Text("Login with OTP"),
                                  ),
                                ],
                              )
                            ],
                          ),
                          Row(
                            children: [
                              Container(
                                height: 20,
                                width: 20,
                                child: Radio<String>(
                                  value: "signup",
                                  groupValue: _authMethod,
                                  onChanged: (value) {
                                    setState(() {
                                      _authMethod = value!;
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(
                                width: 3,
                              ),
                              GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _authMethod = "signup";
                                    });
                                  },
                                  child: const Text("Login with Password")),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    _authMethod == "login"
                        ? Column(children: [
                            const Align(
                              alignment: Alignment.topLeft,
                              child: Text(
                                "Login",
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w600),
                              ),
                            ),
                            const SizedBox(
                                height: Dimensions.paddingSizeDefault),
                            SizedBox(
                              height: 55,
                              width: ResponsiveHelper.isDesktop(context)
                                  ? 360
                                  : 350,
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(0, 0, 0, 8),
                                child: TextFormField(
                                  keyboardType: TextInputType.number,
                                  controller: controller,
                                  inputFormatters: [
                                    LengthLimitingTextInputFormatter(
                                        10), // Limit input to 10 digits
                                  ],
                                  decoration: InputDecoration(
                                    prefixIcon: Padding(
                                      padding: const EdgeInsets.all(
                                          12.0), // Adjust padding for better alignment
                                      child: Image.asset(
                                        Images.emailWithPhoneIcon,
                                        width: 24,
                                        height: 24,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                    labelText: 'Phone',
                                    hintText: 'Phone',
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
                                      borderSide: BorderSide(
                                          color: Colors.green, width: 1.0),
                                    ),
                                    // Green color for the label and hint text
                                    labelStyle:
                                        const TextStyle(color: Colors.grey),
                                  ),
                                ),
                              ),
                            ),

                            const Align(
                              alignment: Alignment.topLeft,
                              child: Text(
                                "  Please enter only whatsapp number.",
                                style:
                                    TextStyle(color: Colors.red, fontSize: 12),
                              ),
                            ),
                            const SizedBox(
                                height: Dimensions.paddingSizeDefault),

                            const ConditionCheckBoxWidget(forSignUp: true),
                            const SizedBox(
                                height: Dimensions.paddingSizeDefault),

                            GestureDetector(
                              onTap: () {
                                if (controller.text.length < 9) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content:
                                          const Text("Proper mobile number"),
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
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                      boxShadow: [], // This will ensure no shadow is applied

                                      borderRadius: BorderRadius.circular(10),
                                      color: Theme.of(context).primaryColor),
                                  child: Center(
                                    child: loading == true
                                        ? const Padding(
                                            padding: EdgeInsets.all(4.0),
                                            child: Center(
                                              child: SizedBox(
                                                height: 30,
                                                width: 30,
                                                child:
                                                    CircularProgressIndicator(
                                                  color: Colors.white,

                                                  strokeWidth:
                                                      2.0, // Smaller size for the circular progress
                                                ),
                                              ),
                                            ),
                                          )
                                        : Padding(
                                            padding: EdgeInsets.all(13.0),
                                            child: Text(
                                              "Send Otp",
                                              style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                            ),

                            Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text('do_not_have_account'.tr,
                                      style: robotoRegular.copyWith(
                                          color: Theme.of(context).hintColor)),
                                  InkWell(
                                    onTap: () {
                                      Get.toNamed(RouteHelper.getSignUpRoute());
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(
                                          Dimensions.paddingSizeExtraSmall),
                                      child: Text('sign_up'.tr,
                                          style: robotoMedium.copyWith(
                                              color: Theme.of(context)
                                                  .primaryColor)),
                                    ),
                                  ),
                                ]),
                            // const SizedBox(
                            //   height: 40,
                            // ),
                            // const SizedBox(
                            //     height: Dimensions.paddingSizeExtraSmall),
                            // const SizedBox(
                            //   height: 24,
                            // ),
                            // const SizedBox(
                            //   height: 40,
                            // ),
                            // const SizedBox(height: Dimensions.paddingSizeLarge),
                          ])
                        : SignInView(
                            exitFromApp: widget.exitFromApp,
                            backFromThis: widget.backFromThis,
                            fromResetPassword: widget.fromResetPassword,
                            isOtpViewEnable: (v) {},
                          )
                  ]),
            ),
          ),
        ),
      ),
    );
  }
}
