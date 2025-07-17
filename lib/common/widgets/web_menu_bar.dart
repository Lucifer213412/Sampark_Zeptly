import 'dart:convert';
import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_snackbar.dart';
import 'package:zapitly_store_at_door/common/widgets/hover/text_hover.dart';
import 'package:zapitly_store_at_door/features/address/domain/models/address_model.dart';
import 'package:zapitly_store_at_door/features/auth/controllers/auth_controller.dart';
import 'package:zapitly_store_at_door/features/auth/widgets/auth_dialog_widget.dart';
import 'package:zapitly_store_at_door/features/cart/controllers/cart_controller.dart';
import 'package:zapitly_store_at_door/features/home/screens/es.dart';
import 'package:zapitly_store_at_door/features/home/screens/list_of_scoiety_all.dart';
import 'package:zapitly_store_at_door/features/home/screens/user_subscription.dart';
import 'package:zapitly_store_at_door/features/language/controllers/language_controller.dart';
import 'package:zapitly_store_at_door/features/location/controllers/location_controller.dart';
import 'package:zapitly_store_at_door/common/controllers/theme_controller.dart';
import 'package:zapitly_store_at_door/helper/address_helper.dart';
import 'package:zapitly_store_at_door/helper/auth_helper.dart';
import 'package:zapitly_store_at_door/helper/route_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/util/styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_dropdown.dart';

class WebMenuBar extends StatelessWidget implements PreferredSizeWidget {
  final String? address;
  final String? lat;
  final String? num;
  final String? lang;
  final String? store;
  final String? subs;
  final String? token;
  final String? zones;
  final GlobalKey? globalkey;
  const WebMenuBar(
      {super.key,
      this.num,
      this.address,
      this.subs,
      this.globalkey,
      this.zones,
      this.token,
      this.lat,
      this.lang,
      this.store});
  void _scrollToSection(GlobalKey key) {
    final context = key.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(context,
          duration: Duration(seconds: 1), curve: Curves.easeInOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Container(
            height: 40,
            width: double.infinity,
            color: Theme.of(context).primaryColor.withOpacity(0.05),
            child: Center(
              child: SizedBox(
                width: Dimensions.webMaxWidth,
                child: Row(children: [
                  SizedBox(
                      width: 500,
                      child:
                          // AddressHelper.getUserAddressFromSharedPref() != null
                          //     ?
                          Padding(
                        padding:
                            const EdgeInsets.all(Dimensions.paddingSizeSmall),
                        child: GetBuilder<LocationController>(
                            builder: (locationController) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              InkWell(
                                onTap: () {
                                  // AddressModel? getUserAddressFromSharedPref() {
                                  SharedPreferences sharedPreferences =
                                      Get.find<SharedPreferences>();
                                  AddressModel? addressModel;
                                  try {
                                    addressModel = AddressModel.fromJson(
                                        jsonDecode(sharedPreferences.getString(
                                            AppConstants.userAddress)!));
                                    log('Address Catch exception kalu ram : ${addressModel.latitude}');
                                    // if (ResponsiveHelper.isMobile(context)) {
                                    log('Address Catch exception kalu ram gihsaram : ${addressModel.latitude} ${addressModel.longitude}');
                                    log("the latitude and longitude Address Catch exception kalu ram : --------- ${addressModel.latitude}   ${addressModel.longitude}");

                                    // }
                                  } catch (e) {
                                    if (!GetPlatform.isWeb) {
                                      log('Address Catch exception : $e');
                                    }
                                  }
                                  // }

                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => Listofthesociety(
                                          lat:
                                              addressModel?.latitude.toString(),
                                          long: addressModel?.longitude
                                              .toString(),
                                        ),
                                      ));
                                },
                                child: Text(
                                  '${address ?? "choose your location"}',
                                  style: robotoMedium.copyWith(
                                    color: Theme.of(context).primaryColor,
                                    fontSize: Dimensions.fontSizeExtraSmall,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              num == '1'
                                  ? InkWell(
                                      onTap: () {
                                        if (store ==
                                            'Choose Your Store Before Proceeding') {
                                          if (AddressHelper
                                                  .getUserAddressFromSharedPref() !=
                                              null) {
                                            Get.toNamed(
                                                RouteHelper.getAllStoreRoute(
                                                    'All'));
                                          } else {
                                            showCustomSnackBar(
                                              'please_select_address_first'.tr,
                                            );
                                          }
                                        }
                                      },
                                      child: Text("    ${store ?? ""}"),
                                    )
                                  : SizedBox()
                            ],
                          );
                        }),
                      )
                      // : const SizedBox(),
                      ),
                  const Spacer(),
                  // GetBuilder<LocalizationController>(
                  //     builder: (localizationController) {
                  //   List<DropdownItem<int>> languageList = [];
                  //   List<DropdownItem<int>> joinUsList = [];

                  //   for (int index = 0;
                  //       index < AppConstants.languages.length;
                  //       index++) {
                  //     languageList.add(DropdownItem<int>(
                  //         value: index,
                  //         child: Row(
                  //           children: [
                  //             SizedBox(
                  //                 height: 15,
                  //                 width: 15,
                  //                 child: Image.asset(
                  //                     AppConstants.languages[index].imageUrl!)),
                  //             Padding(
                  //               padding: const EdgeInsets.symmetric(
                  //                   horizontal: 8.0, vertical: 5),
                  //               child: Text(
                  //                 AppConstants.languages[index].languageName!,
                  //                 style: robotoRegular.copyWith(
                  //                     fontSize: Dimensions.fontSizeExtraSmall),
                  //               ),
                  //             ),
                  //           ],
                  //         )));
                  //   }

                  //   for (int index = 0;
                  //       index < AppConstants.joinDropdown.length;
                  //       index++) {
                  //     if (index != 0) {
                  //       joinUsList.add(DropdownItem<int>(
                  //           value: index,
                  //           child: Padding(
                  //             padding: const EdgeInsets.symmetric(
                  //                 horizontal: 5.0, vertical: 5),
                  //             child: Text(AppConstants.joinDropdown[index].tr,
                  //                 style: robotoRegular.copyWith(
                  //                     fontSize: Dimensions.fontSizeExtraSmall,
                  //                     fontWeight: FontWeight.w100,
                  //                     color:
                  //                         Get.find<ThemeController>().darkTheme
                  //                             ? Colors.white
                  //                             : Colors.black)),
                  //           )));
                  //     }
                  //   }
                  //   return Row(children: [
                  //     SizedBox(
                  //       width: 120,
                  //       child: CustomDropdown<int>(
                  //         onChange: (int? value, int index) {
                  //           localizationController.setLanguage(Locale(
                  //             AppConstants.languages[index].languageCode!,
                  //             AppConstants.languages[index].countryCode,
                  //           ));
                  //           localizationController
                  //               .setSelectLanguageIndex(index);
                  //         },
                  //         dropdownButtonStyle: DropdownButtonStyle(
                  //           height: 50,
                  //           padding: const EdgeInsets.symmetric(
                  //             vertical: Dimensions.paddingSizeExtraSmall,
                  //             horizontal: Dimensions.paddingSizeExtraSmall,
                  //           ),
                  //           primaryColor:
                  //               Theme.of(context).textTheme.bodyLarge!.color,
                  //         ),
                  //         dropdownStyle: DropdownStyle(
                  //           elevation: 10,
                  //           borderRadius:
                  //               BorderRadius.circular(Dimensions.radiusDefault),
                  //           padding: const EdgeInsets.all(
                  //               Dimensions.paddingSizeExtraSmall),
                  //         ),
                  //         items: languageList,
                  //         child: Row(
                  //           children: [
                  //             SizedBox(
                  //                 height: 15,
                  //                 width: 15,
                  //                 child: Image.asset(AppConstants
                  //                     .languages[localizationController
                  //                         .selectedLanguageIndex]
                  //                     .imageUrl!)),
                  //             Padding(
                  //               padding:
                  //                   const EdgeInsets.symmetric(horizontal: 8.0),
                  //               child: Text(
                  //                 AppConstants
                  //                     .languages[localizationController
                  //                         .selectedLanguageIndex]
                  //                     .languageName!,
                  //                 style: robotoMedium.copyWith(
                  //                     fontSize: Dimensions.fontSizeExtraSmall),
                  //               ),
                  //             ),
                  //           ],
                  //         ),
                  //       ),
                  //     ),
                  //     // ConstrainedBox(
                  //     //   constraints:
                  //     //       const BoxConstraints(minWidth: 100, maxWidth: 170),
                  //     //   child: CustomDropdown<int>(
                  //     //     onChange: (int? value, int index) {
                  //     //       if (index == 0) {
                  //     //         Get.toNamed(
                  //     //             RouteHelper.getRestaurantRegistrationRoute());
                  //     //       } else if (index == 1) {
                  //     //         Get.toNamed(
                  //     //             RouteHelper.getDeliverymanRegistrationRoute());
                  //     //       }
                  //     //     },
                  //     //     canAddValue: false,
                  //     //     dropdownButtonStyle: DropdownButtonStyle(
                  //     //       height: 50,
                  //     //       padding: const EdgeInsets.symmetric(
                  //     //         vertical: Dimensions.paddingSizeExtraSmall,
                  //     //         horizontal: Dimensions.paddingSizeExtraSmall,
                  //     //       ),
                  //     //       primaryColor:
                  //     //           Theme.of(context).textTheme.bodyLarge!.color,
                  //     //     ),
                  //     //     dropdownStyle: DropdownStyle(
                  //     //       elevation: 10,
                  //     //       borderRadius:
                  //     //           BorderRadius.circular(Dimensions.radiusDefault),
                  //     //       padding: const EdgeInsets.all(
                  //     //           Dimensions.paddingSizeExtraSmall),
                  //     //     ),
                  //     //     items: joinUsList,
                  //     //     child: Row(
                  //     //       mainAxisAlignment: MainAxisAlignment.center,
                  //     //       children: [
                  //     //         Icon(
                  //     //           CupertinoIcons.person,
                  //     //           color: Get.find<ThemeController>().darkTheme
                  //     //               ? Colors.white
                  //     //               : Colors.black,
                  //     //           size: 16,
                  //     //         ),
                  //     //         const SizedBox(width: Dimensions.paddingSizeSmall),
                  //     //         Text(AppConstants.joinDropdown[0].tr,
                  //     //             style: robotoRegular.copyWith(
                  //     //                 fontSize: Dimensions.fontSizeExtraSmall,
                  //     //                 fontWeight: FontWeight.w100,
                  //     //                 color: Get.find<ThemeController>().darkTheme
                  //     //                     ? Colors.white
                  //     //                     : Colors.black)),
                  //     //       ],
                  //     //     ),
                  //     //   ),
                  //     // ),
                  //   ]);
                  // }),
                  // // GetBuilder<ThemeController>(builder: (themeController) {
                  //   return InkWell(
                  //     onTap: () => themeController.toggleTheme(),
                  //     child: Container(
                  //       decoration: BoxDecoration(
                  //         color: Theme.of(context).cardColor,
                  //         shape: BoxShape.circle,
                  //         border: Border.all(
                  //             color: Theme.of(context).primaryColor, width: 0.5),
                  //       ),
                  //       padding: const EdgeInsets.all(3),
                  //       child: Icon(
                  //           themeController.darkTheme
                  //               ? CupertinoIcons.moon_stars_fill
                  //               : CupertinoIcons.sun_min_fill,
                  //           size: 18,
                  //           color: Theme.of(context).primaryColor),
                  //     ),
                  //   );
                  // }),

                  const SizedBox(width: Dimensions.paddingSizeSmall),
                ]),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            color: Theme.of(context).cardColor,
            padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
            child: Center(
                child: SizedBox(
                    width: Dimensions.webMaxWidth,
                    child: Row(children: [
                      InkWell(
                        onTap: () => Get.toNamed(RouteHelper.getInitialRoute()),
                        child: Image.asset(Images.logo, width: 100, height: 50),
                      ),
                      const SizedBox(width: 20),
                      Row(children: [
                        MenuButton(
                            title: 'home'.tr,
                            onTap: () {
                              if (AddressHelper
                                      .getUserAddressFromSharedPref() !=
                                  null) {
                                Get.toNamed(RouteHelper.getInitialRoute());
                              } else {
                                showCustomSnackBar(
                                  'please_select_address_first'.tr,
                                );
                              }
                            }),
                        const SizedBox(width: 20),
                        MenuButton(
                            title: 'categories'.tr,
                            onTap: () {
                              if (AddressHelper
                                      .getUserAddressFromSharedPref() !=
                                  null) {
                                Get.toNamed(RouteHelper.getCategoryRoute());
                              } else {
                                showCustomSnackBar(
                                  'please_select_address_first'.tr,
                                );
                              }
                            }),
                        const SizedBox(width: 20),
                        MenuButton(
                            title: 'favourite'.tr,
                            onTap: () {
                              if (AddressHelper
                                      .getUserAddressFromSharedPref() !=
                                  null) {
                                Get.toNamed(RouteHelper.getFavouriteScreen());
                              } else {
                                showCustomSnackBar(
                                  'please_select_address_first'.tr,
                                );
                              }
                            }),
                        const SizedBox(width: 20),
                        MenuButton(
                            title: 'stores'.tr,
                            onTap: () {
                              if (AddressHelper
                                      .getUserAddressFromSharedPref() !=
                                  null) {
                                Get.toNamed(
                                    RouteHelper.getAllStoreRoute('popular'));
                              } else {
                                showCustomSnackBar(
                                  'please_select_address_first'.tr,
                                );
                              }
                            }),
                        const SizedBox(width: 20),
                        AuthHelper.isLoggedIn()
                            ? MenuButton(
                                title: 'Subscription',
                                onTap: () {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              UserSubscriptions(
                                                initialTabIndex: 0,
                                                latitude: lat,
                                                longitude: lang,
                                                zoneid: zones,
                                                token: token,
                                              )));
                                })
                            : SizedBox(),
                        const SizedBox(width: 20),
                      ]),
                      const Expanded(child: SizedBox()),
                      MenuIconButton(
                          icon: CupertinoIcons.search,
                          onTap: () {
                            if (AddressHelper.getUserAddressFromSharedPref() !=
                                null) {
                              Get.toNamed(RouteHelper.getSearchRoute());
                            } else {
                              showCustomSnackBar(
                                'please_select_address_first'.tr,
                              );
                            }
                          }),
                      const SizedBox(width: 20),
                      MenuIconButton(
                          icon: CupertinoIcons.bell_fill,
                          onTap: () {
                            if (AddressHelper.getUserAddressFromSharedPref() !=
                                null) {
                              Get.toNamed(RouteHelper.getNotificationRoute());
                            } else {
                              showCustomSnackBar(
                                'please_select_address_first'.tr,
                              );
                            }
                          }),
                      const SizedBox(width: 20),
                      MenuIconButton(
                          icon: Icons.shopping_cart,
                          isCart: true,
                          onTap: () {
                            if (AddressHelper.getUserAddressFromSharedPref() !=
                                null) {
                              Get.toNamed(RouteHelper.getCartRoute());
                            } else {
                              showCustomSnackBar(
                                'please_select_address_first'.tr,
                              );
                            }
                          }),
                      const SizedBox(width: 20),
                      GetBuilder<AuthController>(builder: (authController) {
                        return InkWell(
                          onTap: () {
                            if (authController.isLoggedIn()) {
                              Get.toNamed(RouteHelper.getProfileRoute());
                            } else {
                              Get.dialog(
                                const Center(
                                    child: AuthDialogWidget(
                                        exitFromApp: false,
                                        backFromThis: false)),
                                barrierDismissible: false,
                              );
                            }
                          },
                          child: Container(
                            height: 40,
                            padding: const EdgeInsets.symmetric(
                                horizontal: Dimensions.paddingSizeLarge),
                            decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.circular(Dimensions.radiusSmall),
                            ),
                            child: Row(children: [
                              Icon(
                                  authController.isLoggedIn()
                                      ? Icons.person_pin_rounded
                                      : Icons.lock_outline,
                                  size: 18,
                                  color: Get.find<ThemeController>().darkTheme
                                      ? Colors.white
                                      : Colors.black),
                              const SizedBox(
                                  width: Dimensions.paddingSizeSmall),
                              Text(
                                  authController.isLoggedIn()
                                      ? 'profile'.tr
                                      : 'sign_in'.tr,
                                  style: robotoRegular.copyWith(
                                      fontSize: Dimensions.fontSizeSmall,
                                      fontWeight: FontWeight.w100)),
                            ]),
                          ),
                        );
                      }),
                      MenuIconButton(
                          icon: Icons.menu,
                          onTap: () {
                            Scaffold.of(context).openEndDrawer();
                          }),
                    ]))),
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size(Dimensions.webMaxWidth, 100);
}

class MenuButton extends StatelessWidget {
  final String title;
  final Function onTap;
  const MenuButton({super.key, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return TextHover(builder: (hovered) {
      return InkWell(
        onTap: onTap as void Function()?,
        child: Text(title,
            style: robotoRegular.copyWith(
                color: hovered ? Theme.of(context).primaryColor : null)),
      );
    });
  }
}

class MenuIconButton extends StatelessWidget {
  final IconData icon;
  final bool isCart;
  final Function onTap;
  const MenuIconButton(
      {super.key,
      required this.icon,
      this.isCart = false,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return TextHover(builder: (hovered) {
      return IconButton(
        onPressed: onTap as void Function()?,
        icon: GetBuilder<CartController>(builder: (cartController) {
          return Stack(clipBehavior: Clip.none, children: [
            Icon(
              icon,
              color: hovered
                  ? Theme.of(context).primaryColor
                  : Theme.of(context).textTheme.bodyLarge!.color,
            ),
            (isCart && cartController.cartList.isNotEmpty)
                ? Positioned(
                    top: -5,
                    right: -5,
                    child: Container(
                      height: 15,
                      width: 15,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Theme.of(context).primaryColor),
                      child: Text(
                        cartController.cartList.length.toString(),
                        style: robotoRegular.copyWith(
                            fontSize: 12, color: Theme.of(context).cardColor),
                      ),
                    ),
                  )
                : const SizedBox()
          ]);
        }),
      );
    });
  }
}
