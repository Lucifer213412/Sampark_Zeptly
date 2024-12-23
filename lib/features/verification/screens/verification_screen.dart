import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'package:zapitly_store_at_door/common/models/response_model.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_asset_image_widget.dart';
import 'package:zapitly_store_at_door/features/auth/domain/enum/centralize_login_enum.dart';
import 'package:zapitly_store_at_door/features/auth/screens/new_user_setup_screen.dart';
import 'package:zapitly_store_at_door/features/auth/widgets/sign_in/existing_user_bottom_sheet.dart';
import 'package:zapitly_store_at_door/features/location/controllers/location_controller.dart';
import 'package:zapitly_store_at_door/features/profile/controllers/profile_controller.dart';
import 'package:zapitly_store_at_door/features/profile/domain/models/update_user_model.dart';
import 'package:zapitly_store_at_door/features/splash/controllers/splash_controller.dart';
import 'package:zapitly_store_at_door/features/auth/controllers/auth_controller.dart';
import 'package:zapitly_store_at_door/features/verification/controllers/verification_controller.dart';
import 'package:zapitly_store_at_door/features/verification/domein/enum/verification_type_enum.dart';
import 'package:zapitly_store_at_door/features/verification/domein/models/verification_data_model.dart';
import 'package:zapitly_store_at_door/features/verification/screens/new_pass_screen.dart';
import 'package:zapitly_store_at_door/helper/auth_helper.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/helper/route_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/util/styles.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_app_bar.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_button.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:http/http.dart' as http;

import 'package:pin_code_fields/pin_code_fields.dart';

class VerificationScreen extends StatefulWidget {
  final String? number;
  final String? name;
  final String? email;
  final bool fromSignUp;
  final String? token;
  final String? password;
  final String loginType;
  final String? firebaseSession;
  final bool fromForgetPassword;
  final String? referalcode;
  final String? countrycode;
  final UpdateUserModel? userModel;
  const VerificationScreen(
      {super.key,
      this.name,
      this.countrycode,
      required this.number,
      required this.password,
      required this.fromSignUp,
      required this.token,
      required this.email,
      required this.loginType,
      this.referalcode,
      this.firebaseSession,
      required this.fromForgetPassword,
      this.userModel});

  @override
  VerificationScreenState createState() => VerificationScreenState();
}

class VerificationScreenState extends State<VerificationScreen> {
  String? _number;
  String? _email;
  Timer? _timer;
  int _seconds = 0;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    log("email ######-----------${widget.email}");
    log("country #### ${widget.countrycode}");
    log("name  #### ${widget.name}");
    log("number ######----${widget.number}");
    log("login type ###### ${widget.loginType}");
    log("email ###### ${widget.loginType}");
    log("message  #### ${widget.referalcode}");

    Get.find<VerificationController>()
        .updateVerificationCode('', canUpdate: false);
    if (widget.number != null) {
      _number = widget.number!.startsWith('+')
          ? widget.number
          : '+${widget.number!.substring(1, widget.number!.length)}';
    }
    _email = widget.email;
    _startTimer();
  }

  void _startTimer() {
    _seconds = 60;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _seconds = _seconds - 1;
      if (_seconds == 0) {
        timer.cancel();
        _timer?.cancel();
      }
      setState(() {});
    });
  }

  // void sendotp({var number}) async {
  //   // Pass the phone number dynamically to the function
  //   var body = {
  //     "phone": "+91${number}"
  //   }; // Use dynamic phone number instead of hardcoded one

  //   // Encode the body to JSON format
  //   var jsonBody = jsonEncode(body);
  //   loading = true;
  //   setState(() {});

  //   // Send the HTTP POST request
  //   var response = await http.post(
  //     Uri.parse(
  //         "https://demo.aidigitalmart.com/grocery/api/v1/auth/send-otp-login"),
  //     headers: {"Content-Type": "application/json"}, // Set content type to JSON
  //     body: jsonBody, // Send the encoded body as JSON
  //   );

  //   // Decode the response body for debugging
  //   var responseBody = jsonDecode(response.body);

  //   log("The response otp: $responseBody");

  //   if (response.statusCode == 200) {
  //     // If the request was successful, navigate to Otpcheckui
  //     log("OTP sent successfully: $responseBody");
  //     Navigator.push(
  //       context,
  //       MaterialPageRoute(
  //           builder: (context) => Otpcheckui(
  //                 number: number,
  //               )), // Navigate to Otpcheckui screen
  //     );
  //     loading = false;

  //     setState(() {});
  //   } else {
  //     // If the request failed, show a SnackBar with the error
  //     loading = false;
  //     setState(() {});
  //     log("Failed to send OTP: $responseBody");
  //     var res = jsonDecode(response.body);
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(
  //         content: Text('${res['errors'][0]['message']}' ?? 'Try later'),
  //         action: SnackBarAction(
  //           label: '',
  //           onPressed: () {
  //             // You can handle retry logic here
  //           },
  //         ),
  //       ),
  //     );
  //     setState(() {});
  //   }
  //   setState(() {});
  // }
  void sendotp({var number}) async {
    // Pass the phone number dynamically to the function
    var body = {
      "phone": "${number}"
    }; // Use dynamic phone number instead of hardcoded one
    log("the body ___________${body}");
    // Encode the body to JSON format
    var jsonBody = jsonEncode(body);
    // loading = true;
    setState(() {});

    // Send the HTTP POST request
    var response = await http.post(
      Uri.parse(
          "https://demo.aidigitalmart.com/grocery/api/v1/auth/send-otp-login"),
      headers: {"Content-Type": "application/json"}, // Set content type to JSON
      body: jsonBody, // Send the encoded body as JSON
    );

    // Decode the response body for debugging
    var responseBody = jsonDecode(response.body);

    log("The response otp: $responseBody");

    if (response.statusCode == 200) {
      // If the request was successful, navigate to Otpcheckui
      log("OTP sent successfully: $responseBody");
      // Navigator.push(
      //   context,
      //   MaterialPageRoute(
      //       builder: (context) => Otpcheckui(
      //             number: number,
      //           )), // Navigate to Otpcheckui screen
      // );
      // loading = false;

      setState(() {});
    } else {
      // If the request failed, show a SnackBar with the error
      // loading = false;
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

  @override
  void dispose() {
    super.dispose();

    _timer?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    bool isDesktop = ResponsiveHelper.isDesktop(context);
    double borderWidth = 0.7;
    return Scaffold(
      appBar: isDesktop
          ? null
          : CustomAppBar(
              title: _email != null
                  ? 'email_verification'.tr
                  : 'phone_verification'.tr),
      backgroundColor: isDesktop ? Colors.transparent : null,
      body: SafeArea(
          child: Center(
              child: SingleChildScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
        child: Center(
            child: Container(
          width: context.width > 700 ? 500 : context.width,
          padding: context.width > 700
              ? const EdgeInsets.all(Dimensions.paddingSizeDefault)
              : null,
          decoration: context.width > 700
              ? BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                )
              : null,
          child: GetBuilder<VerificationController>(
              builder: (verificationController) {
            return Column(children: [
              isDesktop
                  ? Align(
                      alignment: Alignment.topRight,
                      child: IconButton(
                          onPressed: () => Get.back(),
                          icon: const Icon(Icons.clear)),
                    )
                  : const SizedBox(),
              isDesktop
                  ? Padding(
                      padding: const EdgeInsets.only(
                          bottom: Dimensions.paddingSizeLarge),
                      child: Text(
                        'otp_verification'.tr,
                        style: robotoRegular,
                      ),
                    )
                  : const SizedBox(),
              CustomAssetImageWidget(
                  _email != null
                      ? Images.emailVerifiedIcon
                      : Images.otpVerification,
                  height: 100),
              const SizedBox(height: Dimensions.paddingSizeExtremeLarge),
              Get.find<SplashController>().configModel!.demo!
                  ? Text(
                      'for_demo_purpose'.tr,
                      style: robotoMedium,
                    )
                  : SizedBox(
                      width: 250,
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          RichText(
                            text: TextSpan(children: [
                              TextSpan(
                                  text: 'we_have_a_verification_code'.tr,
                                  style: robotoRegular.copyWith(
                                      color: Theme.of(context).disabledColor)),
                              TextSpan(
                                  text: ' ${_number ?? _number}',
                                  style: robotoMedium.copyWith(
                                      color: Theme.of(context)
                                          .textTheme
                                          .bodyLarge!
                                          .color)),
                            ]),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
              Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: context.width > 850
                        ? 50
                        : Dimensions.paddingSizeDefault,
                    vertical: 35),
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
                    inactiveColor:
                        Theme.of(context).disabledColor.withOpacity(0.6),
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
                  enableActiveFill: true,
                  onChanged: verificationController.updateVerificationCode,
                  beforeTextPaste: (text) => true,
                ),
              ),
              const SizedBox(height: Dimensions.paddingSizeExtraLarge),
              GetBuilder<ProfileController>(builder: (profileController) {
                return Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 32 : Dimensions.paddingSizeSmall),
                  child: CustomButton(
                    radius: Dimensions.radiusDefault,
                    buttonText: 'verify'.tr,
                    isLoading: verificationController.isLoading ||
                        profileController.isLoading,
                    onPressed: verificationController.verificationCode.length <
                            6
                        ? null
                        : () {
                            if (widget.firebaseSession != null &&
                                widget.userModel == null) {
                              verificationController
                                  .verifyFirebaseOtp(
                                phoneNumber: _number!,
                                session: widget.firebaseSession!,
                                loginType: widget.loginType,
                                otp: verificationController.verificationCode,
                                token: widget.token,
                                isForgetPassPage: widget.fromForgetPassword,
                                isSignUpPage: widget.loginType ==
                                        CentralizeLoginType.otp.name
                                    ? false
                                    : true,
                              )
                                  .then((value) {
                                if (value.isSuccess) {
                                  _handleVerifyResponse(value, _number, _email);
                                } else {
                                  showCustomSnackBar(value.message);
                                }
                              });
                            } else if (widget.userModel != null) {
                              widget.userModel!.otp =
                                  verificationController.verificationCode;
                              Get.find<ProfileController>().updateUserInfo(
                                  widget.userModel!,
                                  Get.find<AuthController>().getUserToken(),
                                  fromButton: true);
                            } else if (widget.fromSignUp) {
                              verificationController
                                  .verifyPhone(
                                      data: VerificationDataModel(
                                phone: _number,
                                email: _email,
                                verificationType: _number != null
                                    ? VerificationTypeEnum.phone.name
                                    : VerificationTypeEnum.email.name,
                                otp: verificationController.verificationCode,
                                loginType: widget.loginType,
                                guestId: AuthHelper.getGuestId(),
                              ))
                                  .then((value) {
                                if (value.isSuccess) {
                                  _handleVerifyResponse(value, _number, _email);
                                } else {
                                  showCustomSnackBar(value.message);
                                }
                              });
                            } else {
                              verificationController
                                  .verifyToken(_number)
                                  .then((value) {
                                if (value.isSuccess) {
                                  if (ResponsiveHelper.isDesktop(
                                      Get.context!)) {
                                    Get.dialog(Center(
                                        child: NewPassScreen(
                                            resetToken: verificationController
                                                .verificationCode,
                                            number: _number,
                                            fromPasswordChange: false,
                                            fromDialog: true)));
                                  } else {
                                    Get.toNamed(
                                        RouteHelper.getResetPasswordRoute(
                                            _number,
                                            verificationController
                                                .verificationCode,
                                            'reset-password'));
                                  }
                                } else {
                                  showCustomSnackBar(value.message);
                                }
                              });
                            }
                          },
                  ),
                );
              }),
              const SizedBox(height: Dimensions.paddingSizeDefault),
              Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: isDesktop ? 29 : Dimensions.paddingSizeDefault),
                child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'did_not_receive_the_code'.tr,
                        style: robotoRegular.copyWith(
                            color: Theme.of(context).disabledColor),
                      ),
                      TextButton(
                        onPressed: _seconds < 1
                            ? () async {
                                log("ahirs one one 111111111111");
                                if (widget.firebaseSession != null) {
                                  await Get.find<AuthController>()
                                      .firebaseVerifyPhoneNumber(_number!,
                                          widget.token, widget.loginType,
                                          fromSignUp: widget.fromSignUp,
                                          canRoute: false);
                                  _startTimer();
                                } else {
                                  log("ahirs one two 22222222");

                                  sendotp(number: '+${widget.number?.trim()}');
                                }
                              }
                            : null,
                        child: Text(
                          '${'resent_it'.tr}${_seconds > 0 ? ' (${_seconds}s)' : ''}',
                          style:
                              TextStyle(color: Theme.of(context).primaryColor),
                        ),
                      ),
                    ]),
              ),
              const SizedBox(height: Dimensions.paddingSizeLarge),
            ]);
          }),
        )),
      ))),
    );
  }

  void _handleVerifyResponse(
      ResponseModel response, String? number, String? email) {
    if (response.authResponseModel != null &&
        response.authResponseModel!.isExistUser != null) {
      if (ResponsiveHelper.isDesktop(context)) {
        Get.back();
        Get.dialog(Center(
          child: ExistingUserBottomSheet(
            userModel: response.authResponseModel!.isExistUser!,
            number: _number,
            email: _email,
            loginType: widget.loginType,
            otp: Get.find<VerificationController>().verificationCode,
          ),
        ));
      } else {
        Get.bottomSheet(ExistingUserBottomSheet(
          userModel: response.authResponseModel!.isExistUser!,
          number: _number,
          email: _email,
          loginType: widget.loginType,
          otp: Get.find<VerificationController>().verificationCode,
        ));
      }
    } else if (response.authResponseModel != null &&
        !response.authResponseModel!.isPersonalInfo!) {
      if (ResponsiveHelper.isDesktop(context)) {
        Get.back();
        Get.dialog(NewUserSetupScreen(
            name: '',
            loginType: widget.loginType,
            phone: number,
            email: email));
      } else {
        log("email ######-----------${widget.email}");
        log("number ######----${widget.number}");
        log("login type ###### ${widget.loginType}");
        log("email ###### ${widget.loginType}");
        log("message  #### ${widget.referalcode}");
        // _updatePersonalInfo('+91');
        _updatePersonalInfo('91');
      }
    } else {
      if (widget.fromForgetPassword) {
        Get.toNamed(RouteHelper.getResetPasswordRoute(
            _number,
            Get.find<VerificationController>().verificationCode,
            'reset-password'));
      } else {
        Get.find<LocationController>()
            .navigateToLocationScreen('verification', offNamed: true);
      }
    }
  }

  void _updatePersonalInfo(String numberWithCountryCode) {
    AuthController authController = Get.find<AuthController>();

    authController
        .updatePersonalInfo(
      name: widget.name ?? "",
      phone: (widget.number != null && widget.number!.isNotEmpty)
          ? "+${widget.number?.trim()}"
          : numberWithCountryCode,
      loginType: widget.loginType ?? 'otp',
      email: widget.email ?? "",
      referCode: widget.referalcode,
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

  void _resendOtp() {
    if (widget.userModel != null) {
      Get.find<ProfileController>().updateUserInfo(
          widget.userModel!, Get.find<AuthController>().getUserToken(),
          fromVerification: true);
    } else if (widget.fromSignUp) {
      if (widget.loginType == CentralizeLoginType.otp.name) {
        Get.find<AuthController>()
            .otpLogin(
                phone: _number!,
                otp: '',
                loginType: widget.loginType,
                verified: '')
            .then((response) {
          if (response.isSuccess) {
            _startTimer();
            showCustomSnackBar('resend_code_successful'.tr, isError: false);
          } else {
            showCustomSnackBar(response.message);
          }
        });
      } else {
        Get.find<AuthController>()
            .login(
          emailOrPhone: _number != null ? _number! : _email ?? '',
          password: widget.password!,
          loginType: widget.loginType,
          fieldType: _number != null
              ? VerificationTypeEnum.phone.name
              : VerificationTypeEnum.email.name,
        )
            .then((value) {
          if (value.isSuccess) {
            _startTimer();
            showCustomSnackBar('resend_code_successful'.tr, isError: false);
          } else {
            showCustomSnackBar(value.message);
          }
        });
      }
    } else {
      Get.find<VerificationController>().forgetPassword(_number).then((value) {
        if (value.isSuccess) {
          _startTimer();
          showCustomSnackBar('resend_code_successful'.tr, isError: false);
        } else {
          showCustomSnackBar(value.message);
        }
      });
    }
  }
}
