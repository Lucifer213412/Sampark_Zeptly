import 'dart:developer';

import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/features/language/controllers/language_controller.dart';
import 'package:zapitly_store_at_door/features/splash/controllers/splash_controller.dart';
import 'package:zapitly_store_at_door/features/auth/controllers/auth_controller.dart';
import 'package:zapitly_store_at_door/features/verification/controllers/verification_controller.dart';
import 'package:zapitly_store_at_door/features/verification/screens/verification_screen.dart';
import 'package:zapitly_store_at_door/helper/custom_validator.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/helper/route_helper.dart';
import 'package:zapitly_store_at_door/helper/validate_check.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/util/styles.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_app_bar.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_button.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_snackbar.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ForgetPassScreen extends StatefulWidget {
  final bool fromDialog;
  const ForgetPassScreen({super.key, this.fromDialog = false});

  @override
  State<ForgetPassScreen> createState() => _ForgetPassScreenState();
}

class _ForgetPassScreenState extends State<ForgetPassScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _numberController = TextEditingController();
  final FocusNode _numberFocusNode = FocusNode();
  String? _countryDialCode = CountryCode.fromCountryCode(
          Get.find<SplashController>().configModel!.country!)
      .dialCode;
  GlobalKey<FormState>? _formKeyLogin;
  SharedPreferences? prefs;
  Future<Map<String, String?>> fetchFullLocation() async {
    // Get the SharedPreferences instance
    prefs = await SharedPreferences.getInstance();

    // Retrieve the values stored in SharedPreferences
    String? id = prefs?.getString('id');
    String? name = prefs?.getString('name');
    String? latitude = prefs?.getString('latitude');
    String? zoneid = prefs?.getString('zoneid');
    String? country = prefs?.getString('country');
    String? state = prefs?.getString('state');
    String? city = prefs?.getString('city');
    String? pincode = prefs?.getString('pincode');
    String? address = prefs?.getString('address');
    String? createdat = prefs?.getString('createdat');
    String? updatedAt = prefs?.getString('updatedAt');
    String? distance = prefs?.getString('distance');
    log(" %%%%% iddddddddddd ${id} ${name} ${latitude}");
    // Return the values as a map
    return {
      'id': id,
      'name': name,
      'latitude': latitude,
      'zoneid': zoneid,
      'country': country,
      'state': state,
      'city': city,
      'pincode': pincode,
      'address': address,
      'createdat': createdat,
      'updatedAt': updatedAt,
      'distance': distance,
    };
  }

  void fetchLatLng() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    Map<String, String?> locationData = await fetchFullLocation();

    log("IDz: ${locationData['id']}");
    log("Namez: ${namez} ${locationData['name']}");

    log("Latitudez: ${locationData['latitude']}");
    log("Zone IDz: ${locationData['zoneid']}");
    log("Countryz: ${locationData['country']}");
    namez = locationData['name'];
    idz = locationData['id'];
    // Fetch the saved latitude and longitude
    latitude = prefs.getString('latitude');
    longitude = prefs.getString('longitude');
    log("tttttttttttttttttttttttttt ${latitude}");
    log("tttttttttttttttttttttttttt ${longitude}");

    if (latitude != null && longitude != null) {
      // locationchecksss(latitude, longitude);

      // await homelocationmarket(lat: latitude, long: longitude);
    }
    log("the lll ${latitude} ${longitude}");
    if (prefs.getString('latitude') == null ||
        prefs.getString('longitude') == null ||
        prefs.getString('name') == null ||
        prefs.getString('id') == null) {
      // getUserCurrentLocation();
    }
    setState(() {});
  }

  var idz;
  var namez;
  var latitude;
  var longitude;
  var notres = false;
  var store;
  void fetchLonglat() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    Map<String, String?> locationData = await fetchFullLocation();

    log("IDz: ${locationData['id']}");
    log("Namez: ${namez} ${locationData['name']}");

    log("Latitudez: ${locationData['latitude']}");
    log("Zone IDz: ${locationData['zoneid']}");
    log("Countryz: ${locationData['country']}");
    namez = locationData['name'];
    idz = locationData['id'];
    // Fetch the saved latitude and longitude
    latitude = prefs.getString('latitude');
    longitude = prefs.getString('longitude');
    log("tttttttttttttttttttttttttt ${latitude}");
    log("tttttttttttttttttttttttttt ${longitude}");

    if (latitude != null && longitude != null) {
      // locationchecksss(latitude, longitude);

      // await homelocationmarket(lat: latitude, long: longitude);
    }
    log("the lll ${latitude} ${longitude}");
    if (prefs.getString('latitude') == null ||
        prefs.getString('longitude') == null) {
      // getUserCurrentLocation();
    }
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    fetchLatLng();
    fetchLonglat();
    _formKeyLogin = GlobalKey<FormState>();
    if (!kIsWeb) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        FocusScope.of(context).requestFocus(_numberFocusNode);
      });
    }
  }

  @override
  void dispose() {
    _numberController.dispose();
    _numberFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ResponsiveHelper.isDesktop(context)
          ? Colors.transparent
          : Theme.of(context).cardColor,
      appBar: ResponsiveHelper.isDesktop(context)
          ? null
          : CustomAppBar(
              lang: longitude,
              lat: latitude,
              address: prefs?.getString('name') ?? 'your_location',
              title: 'forgot_password'.tr),
      body: Center(
          child: SingleChildScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
        child: Center(
            child: Container(
          height: widget.fromDialog ? 600 : null,
          width: widget.fromDialog
              ? 475
              : context.width > 700
                  ? 700
                  : context.width,
          //padding: widget.fromDialog ? const EdgeInsets.all(Dimensions.paddingSizeOverLarge) : context.width > 700 ? const EdgeInsets.all(Dimensions.paddingSizeDefault) : const EdgeInsets.all(Dimensions.paddingSizeLarge),
          decoration: context.width > 700
              ? BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                  boxShadow: ResponsiveHelper.isDesktop(context)
                      ? null
                      : [
                          BoxShadow(
                              color: Colors.grey[Get.isDarkMode ? 700 : 300]!,
                              blurRadius: 5,
                              spreadRadius: 1)
                        ],
                )
              : null,
          child: Column(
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
              Padding(
                padding: widget.fromDialog
                    ? const EdgeInsets.all(Dimensions.paddingSizeExtremeLarge)
                    : context.width > 700
                        ? const EdgeInsets.all(Dimensions.paddingSizeDefault)
                        : const EdgeInsets.all(Dimensions.paddingSizeLarge),
                child: Column(children: [
                  Image.asset(Images.forgot,
                      height: widget.fromDialog ? 160 : 220),
                  Padding(
                    padding: const EdgeInsets.all(30),
                    child: Text('please_enter_mobile'.tr,
                        style: robotoRegular.copyWith(
                            fontSize: widget.fromDialog
                                ? Dimensions.fontSizeSmall
                                : null),
                        textAlign: TextAlign.center),
                  ),
                  Form(
                    key: _formKeyLogin,
                    child: CustomTextField(
                      titleText: 'xxx-xxx-xxxxx'.tr,
                      controller: _numberController,
                      focusNode: _numberFocusNode,
                      inputType: TextInputType.phone,
                      inputAction: TextInputAction.done,
                      isPhone: true,
                      onCountryChanged: (CountryCode countryCode) {
                        _countryDialCode = countryCode.dialCode;
                      },
                      countryDialCode: _countryDialCode ??
                          Get.find<LocalizationController>().locale.countryCode,
                      onSubmit: (text) => GetPlatform.isWeb
                          ? _onPressedForgetPass(_countryDialCode!)
                          : null,
                      labelText: 'phone'.tr,
                      validator: (value) =>
                          ValidateCheck.validateEmptyText(value, null),
                    ),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeLarge),
                  GetBuilder<VerificationController>(
                      builder: (verificationController) {
                    return GetBuilder<AuthController>(
                        builder: (authController) {
                      return CustomButton(
                        radius: Dimensions.radiusDefault,
                        buttonText: widget.fromDialog ? 'verify'.tr : 'next'.tr,
                        isLoading: verificationController.isLoading ||
                            authController.isLoading,
                        onPressed: () =>
                            _onPressedForgetPass(_countryDialCode!),
                      );
                    });
                  }),
                  const SizedBox(height: Dimensions.paddingSizeExtraLarge),
                  RichText(
                      text: TextSpan(children: [
                        TextSpan(
                          text:
                              '${'if_you_have_any_queries_feel_free_to_contact_with_our'.tr} ',
                          style: robotoRegular.copyWith(
                              color: Theme.of(context).hintColor,
                              fontSize: Dimensions.fontSizeSmall),
                        ),
                        TextSpan(
                          text: 'help_and_support'.tr,
                          style: robotoMedium.copyWith(
                              color: Theme.of(context).primaryColor,
                              fontSize: Dimensions.fontSizeDefault),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () =>
                                Get.toNamed(RouteHelper.getSupportRoute()),
                        ),
                      ]),
                      textAlign: TextAlign.center,
                      maxLines: 3),
                ]),
              )
            ],
          ),
        )),
      )),
    );
  }

  void _onPressedForgetPass(String countryCode) async {
    String phone = _numberController.text.trim();
    String email = '';

    String numberWithCountryCode = countryCode + phone;
    PhoneValid phoneValid =
        await CustomValidator.isPhoneValid(numberWithCountryCode);
    numberWithCountryCode = phoneValid.phone;

    if (_formKeyLogin!.currentState!.validate()) {
      if (!phoneValid.isValid) {
        showCustomSnackBar('invalid_phone_number'.tr);
      } else {
        Get.find<VerificationController>()
            .forgetPassword(numberWithCountryCode)
            .then((status) async {
          log("Ahirs number one one");

          if (status.isSuccess) {
            log("Ahirs number two two");

            if (Get.find<SplashController>()
                .configModel!
                .firebaseOtpVerification!) {
              log("Ahirs number three three");

              Get.find<AuthController>().firebaseVerifyPhoneNumber(
                  numberWithCountryCode, status.message, '',
                  fromSignUp: false);
            } else {
              log("Ahirs number four four");

              if (ResponsiveHelper.isDesktop(Get.context)) {
                log("Ahirs number five five");

                Get.dialog(VerificationScreen(
                  number: numberWithCountryCode,
                  email: email,
                  token: '',
                  fromSignUp: false,
                  fromForgetPassword: true,
                  loginType: '',
                  password: '',
                ));
              } else {
                log("Ahirs number six six");
                Get.toNamed(RouteHelper.getVerificationRoute(
                    numberWithCountryCode,
                    email,
                    '',
                    RouteHelper.forgotPassword,
                    '',
                    ''));
              }
            }
          } else {
            showCustomSnackBar(status.message);
          }
        });
      }
    }
  }
}
