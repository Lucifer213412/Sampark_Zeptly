import 'dart:convert';
import 'dart:developer';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zapitly_store_at_door/common/models/config_model.dart';
import 'package:zapitly_store_at_door/common/models/response_model.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_snackbar.dart';
import 'package:zapitly_store_at_door/features/auth/controllers/auth_controller.dart';
import 'package:zapitly_store_at_door/features/auth/domain/enum/centralize_login_enum.dart';
import 'package:zapitly_store_at_door/features/auth/screens/new_user_setup_screen.dart';
import 'package:zapitly_store_at_door/features/auth/widgets/sign_in/manual_login_widget.dart';
import 'package:zapitly_store_at_door/features/auth/widgets/sign_in/otp_login_widget.dart';
import 'package:zapitly_store_at_door/features/auth/widgets/social_login_widget.dart';
import 'package:zapitly_store_at_door/features/favourite/controllers/favourite_controller.dart';
import 'package:zapitly_store_at_door/features/location/controllers/location_controller.dart';
import 'package:zapitly_store_at_door/features/splash/controllers/splash_controller.dart';
import 'package:zapitly_store_at_door/features/verification/domein/enum/verification_type_enum.dart';
import 'package:zapitly_store_at_door/features/verification/screens/verification_screen.dart';
import 'package:zapitly_store_at_door/helper/centralize_login_helper.dart';
import 'package:zapitly_store_at_door/helper/custom_validator.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/helper/route_helper.dart';
import 'package:zapitly_store_at_door/helper/validate_check.dart';

class SignInView extends StatefulWidget {
  final bool exitFromApp;
  final bool backFromThis;
  final bool fromResetPassword;
  final Function(bool val)? isOtpViewEnable;
  const SignInView(
      {super.key,
      required this.exitFromApp,
      required this.backFromThis,
      this.fromResetPassword = false,
      this.isOtpViewEnable});

  @override
  State<SignInView> createState() => _SignInViewState();
}

class _SignInViewState extends State<SignInView> {
  final FocusNode _phoneFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String? _countryDialCode;
  GlobalKey<FormState>? _formKeyLogin;
  bool _isOtpViewEnable = false;

  @override
  void initState() {
    super.initState();
    _formKeyLogin = GlobalKey<FormState>();
    AuthController authController = Get.find<AuthController>();
    SplashController splashController = Get.find<SplashController>();

    _countryDialCode = authController.getUserCountryCode().isNotEmpty
        ? authController.getUserCountryCode()
        : CountryCode.fromCountryCode(splashController.configModel!.country!)
            .dialCode;
    _phoneController.text = authController.getUserNumber();
    _passwordController.text = authController.getUserPassword();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      bool isOtpActive = CentralizeLoginHelper.getPreferredLoginMethod(
                      splashController.configModel!.centralizeLoginSetup!,
                      _isOtpViewEnable)
                  .type ==
              CentralizeLoginType.otp ||
          CentralizeLoginHelper.getPreferredLoginMethod(
                      splashController.configModel!.centralizeLoginSetup!,
                      _isOtpViewEnable)
                  .type ==
              CentralizeLoginType.otpAndSocial;

      if (_countryDialCode != "" &&
          _phoneController.text != "" &&
          _phoneController.text.contains('@') &&
          isOtpActive) {
        _phoneController.text = '';
      } else if (_countryDialCode != "" &&
          _phoneController.text != "" &&
          !_phoneController.text.contains('@')) {
        authController.toggleIsNumberLogin(value: true);
      } else {
        authController.toggleIsNumberLogin(value: false);
      }
      authController.initCountryCode(
          countryCode: _countryDialCode != "" ? _countryDialCode : null);
    });

    if (!kIsWeb) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        FocusScope.of(context).requestFocus(_phoneFocus);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKeyLogin,
      child: activeCentralizeLogin(
          Get.find<SplashController>().configModel!.centralizeLoginSetup!),
    );
  }

  Widget activeCentralizeLogin(CentralizeLoginSetup centralizeLoginSetup) {
    CentralizeLoginType centralizeLogin =
        CentralizeLoginHelper.getPreferredLoginMethod(
                centralizeLoginSetup, _isOtpViewEnable)
            .type;
    switch (centralizeLogin) {
      case CentralizeLoginType.otp:
        return OtpLoginWidget(
          phoneController: _phoneController,
          phoneFocus: _phoneFocus,
          countryDialCode: _countryDialCode,
          onCountryChanged: (CountryCode countryCode) =>
              _countryDialCode = countryCode.dialCode,
          onClickLoginButton: () {
            _otpLogin(Get.find<AuthController>(), _countryDialCode!,
                CentralizeLoginType.otp);
          },
        );

      case CentralizeLoginType.manual:
        return ManualLoginWidget(
          phoneController: _phoneController,
          passwordController: _passwordController,
          phoneFocus: _phoneFocus,
          passwordFocus: _passwordFocus,
          onWebSubmit: () {},
          onClickLoginButton: () {
            log("Ahirsss 111");
            _login(Get.find<AuthController>(), CentralizeLoginType.manual);
          },
        );

      case CentralizeLoginType.social:
        return const SocialLoginWidget(onlySocialLogin: true);

      case CentralizeLoginType.manualAndSocial:
        return ManualLoginWidget(
          phoneController: _phoneController,
          passwordController: _passwordController,
          phoneFocus: _phoneFocus,
          passwordFocus: _passwordFocus,
          socialEnable: true,
          onWebSubmit: () {},
          onClickLoginButton: () {
            log("Ahirsss 222");

            _login(Get.find<AuthController>(), CentralizeLoginType.manual);
          },
        );

      case CentralizeLoginType.manualAndOtp:
        return ManualLoginWidget(
          phoneController: _phoneController,
          passwordController: _passwordController,
          phoneFocus: _phoneFocus,
          passwordFocus: _passwordFocus,
          onOtpViewClick: () {
            widget.isOtpViewEnable!(true);
            if (_countryDialCode != "" &&
                _phoneController.text != "" &&
                _phoneController.text.contains('@')) {
              _phoneController.text = '';
            }
            setState(() {
              _isOtpViewEnable = true;
            });
          },
          onWebSubmit: () {},
          onClickLoginButton: () {
            log("Ahirsss 333");

            _login(Get.find<AuthController>(), CentralizeLoginType.manual);
          },
        );

      case CentralizeLoginType.otpAndSocial:
        return SocialLoginWidget(
            onlySocialLogin: true,
            onOtpViewClick: () {
              widget.isOtpViewEnable!(true);
              if (_countryDialCode != "" &&
                  _phoneController.text != "" &&
                  _phoneController.text.contains('@')) {
                _phoneController.text = '';
              }
              setState(() {
                _isOtpViewEnable = true;
              });
            });

      case CentralizeLoginType.manualAndSocialAndOtp:
        return ManualLoginWidget(
          phoneController: _phoneController,
          passwordController: _passwordController,
          phoneFocus: _phoneFocus,
          passwordFocus: _passwordFocus,
          onWebSubmit: () {},
          socialEnable: true,
          onClickLoginButton: () {
            log("Ahirsss 444");

            _login(Get.find<AuthController>(), CentralizeLoginType.manual);
          },
          onOtpViewClick: () {
            widget.isOtpViewEnable!(true);
            if (_countryDialCode != "" &&
                _phoneController.text != "" &&
                _phoneController.text.contains('@')) {
              _phoneController.text = '';
            }
            setState(() {
              _isOtpViewEnable = true;
            });
          },
        );

      default:
        return const SizedBox();
    }
  }

  void _otpLogin(AuthController authController, String countryDialCode,
      CentralizeLoginType loginType) async {
    String phone = _phoneController.text.trim();
    String numberWithCountryCode = countryDialCode + phone;
    PhoneValid phoneValid =
        await CustomValidator.isPhoneValid(numberWithCountryCode);
    numberWithCountryCode = phoneValid.phone;

    if (_formKeyLogin!.currentState!.validate()) {
      if (!phoneValid.isValid) {
        showCustomSnackBar('invalid_phone_number'.tr);
      } else {
        authController
            .otpLogin(
                phone: numberWithCountryCode,
                otp: '',
                loginType: loginType.name,
                verified: '',
                alreadyInApp: widget.backFromThis)
            .then((response) {
          if (response.isSuccess) {
            _processOtpSuccessSetup(
                response, authController, phone, countryDialCode);
          } else {
            showCustomSnackBar(response.message);
          }
        });
      }
    }
  }

  void _login(
      AuthController authController, CentralizeLoginType loginType) async {
    String phone = _phoneController.text.trim();
    String password = _passwordController.text.trim();
    String numberWithCountryCode = authController.countryDialCode + phone;
    PhoneValid phoneValid =
        await CustomValidator.isPhoneValid(numberWithCountryCode);
    numberWithCountryCode = phoneValid.phone;

    if (_formKeyLogin!.currentState!.validate()) {
      String isPhone = ValidateCheck.getValidPhone(
          authController.countryDialCode + _phoneController.text.trim(),
          withCountryCode: true);

      if (isPhone != "" && !phoneValid.isValid) {
        showCustomSnackBar('invalid_phone_number'.tr);
      } else {
        authController
            .login(
          emailOrPhone: isPhone != "" ? isPhone : phone,
          password: password,
          loginType: loginType.name,
          fieldType: isPhone != ""
              ? VerificationTypeEnum.phone.name
              : VerificationTypeEnum.email.name,
          alreadyInApp: widget.backFromThis,
        )
            .then((status) async {
          if (status.isSuccess) {
            if (status.isSuccess &&
                !status.authResponseModel!.isPersonalInfo!) {
              log("status of the login ${status.authResponseModel?.data?.lName ?? ""}");
              if (ResponsiveHelper.isDesktop(Get.context)) {
                Get.back();
                var emails = status.authResponseModel?.data?.email ?? "";
                var names = status.authResponseModel?.data?.fName ?? "";
                var lastname = status.authResponseModel?.data?.lName ?? "";
                var phones = status.authResponseModel?.data?.phone ?? "";
                var logins = 'manual';
                var refers = status.authResponseModel?.data?.refby;
                _updatePersonalInfo(
                  '91',
                  email: emails,
                  lastname: lastname,
                  name: names,
                  phone: phones,
                  logintype: logins,
                  refcode: refers,
                );
              } else {
                log("numberdaar oneee ${status.authResponseModel?.data?.lName ?? ""}");
                var emails = status.authResponseModel?.data?.email ?? "";
                var names = status.authResponseModel?.data?.fName ?? "";
                var phones = status.authResponseModel?.data?.phone ?? "";
                var lastname = status.authResponseModel?.data?.lName ?? "";

                var logins = 'manual';
                var refers = status.authResponseModel?.data?.refby;
                log("numberdaar oneee ${phones} ${logins} ${names} ${emails} the lastname ${lastname}");

                _updatePersonalInfo(
                  '91',
                  email: emails,
                  name: names,
                  lastname: lastname,
                  phone: phones,
                  logintype: logins,
                  refcode: refers,
                );
              }
            } else {
              log("numberdaar twooo");

              _processSuccessSetup(
                  authController, phone, isPhone, password, status);
            }
          } else {
            log("numberdaar threee");

            showCustomSnackBar(status.message);
          }
        });
      }
    }
  }

  void _updatePersonalInfo(String numberWithCountryCode,
      {var name,
      var phone,
      var logintype,
      var email,
      var refcode,
      var lastname}) {
    AuthController authController = Get.find<AuthController>();
    log("the last name of this is the ${lastname}");
    authController
        .updatePersonalInfo(
      name: name ?? "",
      phone: phone,
      lastname: lastname,
      loginType: logintype,
      email: email ?? "",
      referCode: refcode,
    )
        .then((response) {
      log("rao s s s #### $name");
      if (response.isSuccess) {
        // Get.offAllNamed(RouteHelper.getInitialRoute());
        Get.find<LocationController>()
            .navigateToLocationScreen('sign-in', offNamed: true);
      } else {
        showCustomSnackBar(response.message);
      }
    });
  }

  Future<void> _processSuccessSetup(AuthController authController, String phone,
      String email, String password, ResponseModel status) async {
    if (authController.isActiveRememberMe) {
      authController.saveUserNumberAndPassword(
          phone, password, authController.countryDialCode);
    } else {
      authController.clearUserNumberAndPassword();
    }
    if (GetPlatform.isWeb) {
      await Get.find<FavouriteController>().getFavouriteList();
    }
    if (status.authResponseModel != null &&
        !status.authResponseModel!.isPhoneVerified!) {
      List<int> encoded = utf8.encode(password);
      String data = base64Encode(encoded);
      String token = status.authResponseModel!.token ?? '';
      if (Get.find<SplashController>().configModel!.firebaseOtpVerification!) {
        Get.find<AuthController>().firebaseVerifyPhoneNumber(
            phone, token, CentralizeLoginType.manual.name,
            fromSignUp: true);
      } else {
        Get.toNamed(
          RouteHelper.getVerificationRoute(phone, null, token,
              RouteHelper.signUp, data, CentralizeLoginType.manual.name),
        );
      }
    } else if (status.authResponseModel != null &&
        !status.authResponseModel!.isEmailVerified!) {
      List<int> encoded = utf8.encode(password);
      String data = base64Encode(encoded);
      String token = status.authResponseModel!.token ?? '';
      Get.toNamed(RouteHelper.getVerificationRoute(null, email, token,
          RouteHelper.signUp, data, CentralizeLoginType.manual.name));
    } else {
      if (widget.backFromThis) {
        if (ResponsiveHelper.isDesktop(Get.context) ||
            widget.fromResetPassword) {
          Get.offAllNamed(RouteHelper.getInitialRoute(fromSplash: false));
        } else {
          Get.back();
        }
      } else {
        Get.find<LocationController>()
            .navigateToLocationScreen('sign-in', offNamed: true);
      }
    }
  }

  void _processOtpSuccessSetup(
      ResponseModel response,
      AuthController authController,
      String phone,
      String countryDialCode) async {
    if (authController.isActiveRememberMe) {
      authController.saveUserNumberAndPassword(phone, '', countryDialCode);
    } else {
      authController.clearUserNumberAndPassword();
    }
    if (GetPlatform.isWeb && response.authResponseModel == null) {
      await Get.find<FavouriteController>().getFavouriteList();
    }
    if (response.authResponseModel != null &&
        !response.authResponseModel!.isPhoneVerified!) {
      if (Get.find<SplashController>().configModel!.firebaseOtpVerification!) {
        Get.find<AuthController>().firebaseVerifyPhoneNumber(
            countryDialCode + phone, '', CentralizeLoginType.otp.name,
            fromSignUp: true);
      } else {
        if (ResponsiveHelper.isDesktop(Get.context)) {
          Get.back();
          Get.dialog(VerificationScreen(
            number: countryDialCode + phone,
            email: null,
            token: '',
            fromSignUp: true,
            fromForgetPassword: false,
            loginType: CentralizeLoginType.otp.name,
            password: '',
          ));
        } else {
          Get.toNamed(RouteHelper.getVerificationRoute(
            countryDialCode + phone,
            null,
            '',
            RouteHelper.signUp,
            null,
            CentralizeLoginType.otp.name,
          ));
        }
      }
    } else {
      if (widget.backFromThis) {
        if (ResponsiveHelper.isDesktop(Get.context)) {
          Get.offAllNamed(RouteHelper.getInitialRoute(fromSplash: false));
        } else {
          Get.back();
        }
      } else {
        Get.find<LocationController>()
            .navigateToLocationScreen('sign-in', offNamed: true);
      }
    }
  }
}
