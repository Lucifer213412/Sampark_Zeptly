import 'dart:developer';
import 'dart:io';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:just_the_tooltip/just_the_tooltip.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_image.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_loader.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_text_field.dart';
import 'package:zapitly_store_at_door/common/widgets/menu_drawer.dart';
import 'package:zapitly_store_at_door/common/widgets/web_menu_bar.dart';
import 'package:zapitly_store_at_door/features/language/controllers/language_controller.dart';
import 'package:zapitly_store_at_door/features/profile/controllers/profile_controller.dart';
import 'package:zapitly_store_at_door/features/profile/domain/models/update_user_model.dart';
import 'package:zapitly_store_at_door/features/auth/controllers/auth_controller.dart';
import 'package:zapitly_store_at_door/features/profile/widgets/profile_bg_widget.dart';
import 'package:zapitly_store_at_door/features/splash/controllers/splash_controller.dart';
import 'package:zapitly_store_at_door/helper/custom_validator.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/helper/validate_check.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/util/styles.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_button.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_snackbar.dart';
import 'package:zapitly_store_at_door/common/widgets/footer_view.dart';
import 'package:zapitly_store_at_door/common/widgets/not_logged_in_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class UpdateProfileScreen extends StatefulWidget {
  const UpdateProfileScreen({super.key});

  @override
  State<UpdateProfileScreen> createState() => _UpdateProfileScreenState();
}

class _UpdateProfileScreenState extends State<UpdateProfileScreen> {
  final FocusNode _nameFocus = FocusNode();

  final FocusNode _lastFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _phoneFocus = FocusNode();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _lastnameController = TextEditingController();

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  JustTheController toolController = JustTheController();
  final ScrollController scrollController = ScrollController();
  bool isPhoneVerified = false;
  bool isEmailVerified = false;
  String? _countryDialCode;
  bool _isPhoneLoading = true;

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

  void fetchlatlong() async {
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
    zoness = prefs?.getString('zoneid');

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

  var zoness;
  var idz;
  var namez;
  var latitude;
  var longitude;
  var notres = false;
  var store;
  @override
  void initState() {
    super.initState();
    fetchLatLng();
    fetchlatlong();

    _initCall();
  }

  void _initCall() {
    AuthController authController = Get.find<AuthController>();
    _countryDialCode = authController.getUserCountryCode().isNotEmpty
        ? authController.getUserCountryCode()
        : CountryCode.fromCountryCode(
                Get.find<SplashController>().configModel!.country!)
            .dialCode;

    if (Get.find<AuthController>().isLoggedIn() &&
        Get.find<ProfileController>().userInfoModel == null) {
      Get.find<ProfileController>().getUserInfo();
    }
    Get.find<ProfileController>().getUserInfo();
    Get.find<ProfileController>().initData();
  }

  @override
  void dispose() {
    toolController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _splitPhoneNumber(String number) async {
    _isPhoneLoading = true;
    try {
      PhoneValid phoneNumber = await CustomValidator.isPhoneValid(number);
      _phoneController.text =
          phoneNumber.phone.replaceFirst('+${phoneNumber.countryCode}', '');
      _countryDialCode = '+${phoneNumber.countryCode}';
    } catch (_) {}
    setState(() {
      _isPhoneLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isLoggedIn = Get.find<AuthController>().isLoggedIn();
    return Scaffold(
      appBar: ResponsiveHelper.isDesktop(context)
          ? WebMenuBar(
              lang: longitude,
              lat: latitude,
              num: "1",
              token: '${prefs?.getString(AppConstants.token)}',
              zones: zoness,
              address: prefs?.getString('name') ?? '',
            )
          : null,
      endDrawer: const MenuDrawer(),
      endDrawerEnableOpenDragGesture: false,
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: GetBuilder<ProfileController>(builder: (profileController) {
        if (profileController.userInfoModel != null &&
            _phoneController.text.isEmpty &&
            _isPhoneLoading) {
          if (profileController.userInfoModel?.phone != null &&
              profileController.userInfoModel!.phone!.isNotEmpty) {
            _splitPhoneNumber(profileController.userInfoModel!.phone!);
          }
        }

        if (profileController.userInfoModel != null &&
            _nameController.text.isEmpty) {
          _nameController.text =
              '${profileController.userInfoModel?.fName ?? ''}';
        }
        if (profileController.userInfoModel != null &&
            _lastnameController.text.isEmpty) {
          _lastnameController.text =
              '${profileController.userInfoModel?.lName ?? ''}';
        }
        if (profileController.userInfoModel != null &&
            _emailController.text.isEmpty) {
          _emailController.text = profileController.userInfoModel?.email ?? '';
        }

        return isLoggedIn
            ? profileController.userInfoModel != null
                ? ResponsiveHelper.isDesktop(context)
                    ? webView(profileController, isLoggedIn)
                    : ProfileBgWidget(
                        backButton: true,
                        circularImage: Center(
                            child: Stack(children: [
                          ClipOval(
                              child: profileController.pickedFile != null
                                  ? GetPlatform.isWeb
                                      ? Image.network(
                                          profileController.pickedFile!.path,
                                          width: 100,
                                          height: 100,
                                          fit: BoxFit.cover)
                                      : Image.file(
                                          File(profileController
                                              .pickedFile!.path),
                                          width: 100,
                                          height: 100,
                                          fit: BoxFit.cover)
                                  : FadeInImage.assetNetwork(
                                      placeholder: Images.placeholder,
                                      image:
                                          '${profileController.userInfoModel!.imageFullUrl}',
                                      height: 100,
                                      width: 100,
                                      fit: BoxFit.cover,
                                      imageErrorBuilder: (c, o, s) =>
                                          Image.asset(Images.placeholder,
                                              height: 100,
                                              width: 100,
                                              fit: BoxFit.cover),
                                    )),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            top: 0,
                            left: 0,
                            child: InkWell(
                              onTap: () => profileController.pickImage(),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.3),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      width: 1,
                                      color: Theme.of(context).primaryColor),
                                ),
                                child: Container(
                                  margin: const EdgeInsets.all(25),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                        width: 2, color: Colors.white),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.camera_alt,
                                      color: Colors.white),
                                ),
                              ),
                            ),
                          ),
                        ])),
                        mainWidget: Column(children: [
                          Expanded(
                              child: SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.all(
                                Dimensions.paddingSizeSmall),
                            child: Center(
                                child: SizedBox(
                                    width: 1170,
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          SizedBox(
                                              height: 20, width: context.width),
                                          Text(
                                            "  First Name",
                                            style: TextStyle(
                                                color: Colors.grey.shade500),
                                          ),
                                          CustomTextField(
                                            titleText: ' Name',
                                            controller: _nameController,
                                            capitalization:
                                                TextCapitalization.words,
                                            inputType: TextInputType.name,
                                            focusNode: _nameFocus,
                                            nextFocus: _lastFocus,
                                            prefixIcon: CupertinoIcons
                                                .person_alt_circle_fill,
                                            // labelText: 'name'.tr,
                                            required: true,
                                            validator: (value) =>
                                                ValidateCheck.validateEmptyText(
                                                    value,
                                                    "please_enter_first_name"
                                                        .tr),
                                          ),
                                          SizedBox(
                                              height: 20, width: context.width),
                                          Text(
                                            "  Last Name",
                                            style: TextStyle(
                                                color: Colors.grey.shade500),
                                          ),
                                          CustomTextField(
                                            titleText: ' Last Name',
                                            controller: _lastnameController,
                                            capitalization:
                                                TextCapitalization.words,
                                            inputType: TextInputType.name,
                                            focusNode: _lastFocus,
                                            nextFocus: _emailFocus,
                                            prefixIcon: CupertinoIcons
                                                .person_alt_circle_fill,
                                            // labelText: 'name'.tr,
                                            required: true,
                                          ),
                                          const SizedBox(
                                              height: Dimensions
                                                  .paddingSizeExtraSmall),
                                          Text(
                                            "  Email",
                                            style: TextStyle(
                                                color: Colors.grey.shade500),
                                          ),
                                          CustomTextField(
                                            titleText: 'enter_email'.tr,
                                            controller: _emailController,
                                            isEnabled: false,
                                            focusNode: _emailFocus,
                                            inputType:
                                                TextInputType.emailAddress,
                                            prefixIcon:
                                                CupertinoIcons.mail_solid,
                                            // labelText: 'email'.tr,
                                            required: true,
                                            validator: (value) =>
                                                ValidateCheck.validateEmail(
                                                    value),
                                            // suffixImage: profileController
                                            //             .userInfoModel!
                                            //             .isEmailVerified! &&
                                            //         profileController
                                            //                 .userInfoModel!
                                            //                 .email ==
                                            //             _emailController.text
                                            // ? Images.verifiedIcon
                                            // : Get.find<SplashController>()
                                            //         .configModel!
                                            //         .centralizeLoginSetup!
                                            //         .emailVerificationStatus!
                                            //     ? Images.unverifiedIcon
                                            //     : null,
                                            suffixOnPressed: () async {
                                              if (!profileController
                                                      .userInfoModel!
                                                      .isEmailVerified! ||
                                                  profileController
                                                          .userInfoModel!
                                                          .email !=
                                                      _emailController.text) {
                                                Get.dialog(
                                                    const CustomLoaderWidget());
                                                await _updateProfile(
                                                    profileController:
                                                        profileController,
                                                    fromButton: false,
                                                    fromPhone: false);
                                              }
                                            },
                                          ),
                                          const SizedBox(
                                              height: Dimensions
                                                  .paddingSizeExtraSmall),
                                          Text(
                                            "  Phone Number",
                                            style: TextStyle(
                                                color: Colors.grey.shade500),
                                          ),
                                          Stack(children: [
                                            CustomTextField(
                                              titleText:
                                                  'write_phone_number'.tr,
                                              controller: _phoneController,
                                              focusNode: _phoneFocus,
                                              inputType: TextInputType.phone,
                                              prefixIcon:
                                                  CupertinoIcons.lock_fill,
                                              isEnabled: !profileController
                                                      .userInfoModel!
                                                      .isPhoneVerified! ||
                                                  profileController
                                                          .userInfoModel!
                                                          .phone ==
                                                      null,
                                              fromUpdateProfile: true,
                                              // labelText: 'phone Number'.tr,
                                              required: true,
                                              isPhone: true,
                                              onCountryChanged:
                                                  (CountryCode countryCode) =>
                                                      _countryDialCode =
                                                          countryCode.dialCode,
                                              countryDialCode: _countryDialCode ??
                                                  Get.find<
                                                          LocalizationController>()
                                                      .locale
                                                      .countryCode,
                                              suffixImage: profileController
                                                      .userInfoModel!
                                                      .isPhoneVerified!
                                                  ? Images.verifiedIcon
                                                  : null,
                                            ),
                                            Positioned(
                                              right: 15,
                                              top: 15,
                                              child: !profileController
                                                          .userInfoModel!
                                                          .isPhoneVerified! &&
                                                      Get.find<
                                                              SplashController>()
                                                          .configModel!
                                                          .centralizeLoginSetup!
                                                          .phoneVerificationStatus!
                                                  ? InkWell(
                                                      onTap: () async {
                                                        if (!profileController
                                                                .userInfoModel!
                                                                .isPhoneVerified! &&
                                                            Get.find<
                                                                    SplashController>()
                                                                .configModel!
                                                                .centralizeLoginSetup!
                                                                .phoneVerificationStatus!) {
                                                          Get.dialog(
                                                              const CustomLoaderWidget());
                                                          await _updateProfile(
                                                              profileController:
                                                                  profileController,
                                                              fromButton: false,
                                                              fromPhone: true);
                                                        }
                                                      },
                                                      child: Image.asset(
                                                          Images.unverifiedIcon,
                                                          height: 20,
                                                          width: 20,
                                                          fit: BoxFit.cover),
                                                    )
                                                  : const SizedBox(),
                                            ),
                                          ]),
                                        ]))),
                          )),
                          CustomButton(
                            isLoading: profileController.isLoading,
                            onPressed: () => _updateProfile(
                                profileController: profileController,
                                fromButton: true,
                                fromPhone: false),
                            margin: const EdgeInsets.all(
                                Dimensions.paddingSizeSmall),
                            buttonText: 'update'.tr,
                          ),
                        ]),
                      )
                : const Center(child: CircularProgressIndicator())
            : NotLoggedInScreen(callBack: (value) {
                _initCall();
                setState(() {});
              });
      }),
    );
  }

  Widget webView(ProfileController profileController, bool isLoggedIn) {
    return SingleChildScrollView(
      controller: scrollController,
      child: FooterView(
        child: Stack(children: [
          SizedBox(height: 520, width: context.width),
          Center(
            child: Container(
              height: 300,
              width: Dimensions.webMaxWidth,
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                image: const DecorationImage(
                    image: AssetImage(Images.profileBg), fit: BoxFit.fill),
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding:
                      const EdgeInsets.only(top: Dimensions.paddingSizeDefault),
                  child: Text('profile'.tr,
                      style: robotoMedium.copyWith(
                          fontSize: Dimensions.fontSizeLarge,
                          color: Theme.of(context).cardColor)),
                ),
              ),
            ),
          ),
          Positioned(
            top: 120,
            left: 0,
            right: 0,
            child: Center(
              child: Stack(clipBehavior: Clip.none, children: [
                Container(
                  alignment: Alignment.topCenter,
                  height: 400,
                  width: Dimensions.webMaxWidth,
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(Dimensions.radiusExtraLarge),
                        bottom: Radius.circular(Dimensions.radiusDefault)),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.grey.withOpacity(0.1),
                          spreadRadius: 1,
                          blurRadius: 10,
                          offset: const Offset(0, 1))
                    ],
                  ),
                ),
                Positioned(
                  top: -50,
                  left: 0,
                  right: 0,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Stack(children: [
                      ClipOval(
                          child: profileController.pickedFile != null
                              ? GetPlatform.isWeb
                                  ? Image.network(
                                      profileController.pickedFile!.path,
                                      width: 100,
                                      height: 100,
                                      fit: BoxFit.cover)
                                  : Image.file(
                                      File(profileController.pickedFile!.path),
                                      width: 100,
                                      height: 100,
                                      fit: BoxFit.cover)
                              : CustomImage(
                                  image:
                                      '${profileController.userInfoModel!.imageFullUrl}',
                                  height: 100,
                                  width: 100,
                                  fit: BoxFit.cover,
                                )),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        top: 0,
                        left: 0,
                        child: InkWell(
                          onTap: () => profileController.pickImage(),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.3),
                              shape: BoxShape.circle,
                            ),
                            child: Container(
                              margin: const EdgeInsets.all(25),
                              decoration: BoxDecoration(
                                border:
                                    Border.all(width: 2, color: Colors.white),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.camera_alt,
                                  color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ]),
                  ),
                ),
                Positioned(
                  top: 80,
                  left: 0,
                  right: 0,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 90),
                    child: Center(
                      child: SizedBox(
                        width: 500,
                        child: Column(children: [
                          CustomTextField(
                            titleText: 'enter_name'.tr,
                            controller: _nameController,
                            capitalization: TextCapitalization.words,
                            inputType: TextInputType.name,
                            focusNode: _nameFocus,
                            nextFocus: _emailFocus,
                            prefixIcon: CupertinoIcons.person_alt_circle_fill,
                            labelText: 'name'.tr,
                            required: true,
                            validator: (value) =>
                                ValidateCheck.validateEmptyText(
                                    value, "first_name_field_is_required".tr),
                          ),
                          const SizedBox(height: Dimensions.paddingSizeDefault),
                          CustomTextField(
                            titleText: 'Last Name',
                            controller: _lastnameController,
                            capitalization: TextCapitalization.words,
                            inputType: TextInputType.name,
                            focusNode: _lastFocus,
                            nextFocus: _emailFocus,
                            prefixIcon: CupertinoIcons.person_alt_circle_fill,
                            labelText: 'Last Name',
                            required: true,
                            // validator: (value) =>
                            //     ValidateCheck.validateEmptyText(
                            //         value, "first_name_field_is_required".tr),
                          ),
                          const SizedBox(height: Dimensions.paddingSizeDefault),
                          CustomTextField(
                            titleText: 'enter_email'.tr,
                            controller: _emailController,
                            focusNode: _emailFocus,
                            inputType: TextInputType.emailAddress,
                            isEnabled: false,
                            prefixIcon: CupertinoIcons.mail_solid,
                            labelText: 'email'.tr,
                            required: true,
                            validator: (value) =>
                                ValidateCheck.validateEmail(value),
                            onChanged: (value) {
                              profileController.update();
                            },
                            suffixImage: profileController
                                        .userInfoModel!.isEmailVerified! &&
                                    profileController.userInfoModel!.email ==
                                        _emailController.text
                                ? Images.verifiedIcon
                                : Get.find<SplashController>()
                                        .configModel!
                                        .centralizeLoginSetup!
                                        .emailVerificationStatus!
                                    ? Images.unverifiedIcon
                                    : null,
                            suffixOnPressed: () {
                              if (!profileController
                                      .userInfoModel!.isEmailVerified! ||
                                  profileController.userInfoModel!.email !=
                                      _emailController.text) {
                                _updateProfile(
                                    profileController: profileController,
                                    fromButton: false,
                                    fromPhone: false);
                              }
                            },
                          ),
                          const SizedBox(height: Dimensions.paddingSizeDefault),
                          Stack(children: [
                            CustomTextField(
                              titleText: 'phone'.tr,
                              controller: _phoneController,
                              focusNode: _phoneFocus,
                              inputType: TextInputType.phone,
                              isEnabled: !profileController
                                      .userInfoModel!.isPhoneVerified! ||
                                  profileController.userInfoModel!.phone ==
                                      null,
                              fromUpdateProfile: true,
                              labelText: 'phone'.tr,
                              required: true,
                              isPhone: true,
                              onCountryChanged: (CountryCode countryCode) =>
                                  _countryDialCode = countryCode.dialCode,
                              countryDialCode: _countryDialCode ??
                                  Get.find<LocalizationController>()
                                      .locale
                                      .countryCode,
                              suffixImage: profileController
                                      .userInfoModel!.isPhoneVerified!
                                  ? Images.verifiedIcon
                                  : null,
                            ),
                            Positioned(
                              right: 10,
                              top: 10,
                              child: !profileController
                                          .userInfoModel!.isPhoneVerified! &&
                                      Get.find<SplashController>()
                                          .configModel!
                                          .centralizeLoginSetup!
                                          .phoneVerificationStatus!
                                  ? InkWell(
                                      onTap: () {
                                        if (!profileController.userInfoModel!
                                                .isPhoneVerified! &&
                                            Get.find<SplashController>()
                                                .configModel!
                                                .centralizeLoginSetup!
                                                .phoneVerificationStatus!) {
                                          _updateProfile(
                                              profileController:
                                                  profileController,
                                              fromButton: false,
                                              fromPhone: true);
                                        }
                                      },
                                      child: Image.asset(Images.unverifiedIcon,
                                          height: 25,
                                          width: 25,
                                          fit: BoxFit.cover),
                                    )
                                  : const SizedBox(),
                            ),
                          ]),
                          const SizedBox(height: Dimensions.paddingSizeDefault),
                          CustomButton(
                            width: 500,
                            buttonText: 'update_profile'.tr,
                            fontSize: Dimensions.fontSizeDefault,
                            isBold: false,
                            radius: Dimensions.radiusSmall,
                            isLoading: profileController.isLoading,
                            onPressed: () => _updateProfile(
                                profileController: profileController,
                                fromButton: true,
                                fromPhone: false),
                          ),
                        ]),
                      ),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ]),
      ),
    );
  }

  Future<void> _updateProfile(
      {required ProfileController profileController,
      required bool fromButton,
      required bool fromPhone}) async {
    String name = _nameController.text.trim();
    String lastname = _lastnameController.text.trim();
    String email = _emailController.text.trim();
    String phoneNumber = _phoneController.text.trim();
    String numberWithCountryCode = _countryDialCode! + phoneNumber;
    PhoneValid phoneValid =
        await CustomValidator.isPhoneValid(numberWithCountryCode);
    numberWithCountryCode = phoneValid.phone;

    if (name.isEmpty) {
      showCustomSnackBar('enter_your_name'.tr);
    } else if (!phoneValid.isValid) {
      showCustomSnackBar('invalid_phone_number'.tr);
    } else if (email.isEmpty) {
      showCustomSnackBar('enter_email_address'.tr);
    } else if (!GetUtils.isEmail(email)) {
      showCustomSnackBar('enter_a_valid_email_address'.tr);
    } else if (phoneNumber.isEmpty) {
      showCustomSnackBar('enter_phone_number'.tr);
    } else if (phoneNumber.length < 6) {
      showCustomSnackBar('enter_a_valid_phone_number'.tr);
    } else {
      UpdateUserModel updatedUser = UpdateUserModel(
          name: name,
          email: email,
          phone: numberWithCountryCode,
          last_name: lastname,
          buttonType: fromButton
              ? ''
              : fromPhone
                  ? 'phone'
                  : 'email');
      await profileController.updateUserInfo(
          updatedUser, Get.find<AuthController>().getUserToken(),
          fromButton: fromButton);
    }
  }
}
