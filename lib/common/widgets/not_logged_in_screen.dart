import 'dart:developer';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:zapitly_store_at_door/features/auth/screens/sign_in_screen.dart';
import 'package:zapitly_store_at_door/features/auth/widgets/auth_dialog_widget.dart';
import 'package:zapitly_store_at_door/features/order/controllers/order_controller.dart';
import 'package:zapitly_store_at_door/helper/responsive_helper.dart';
import 'package:zapitly_store_at_door/helper/route_helper.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/util/styles.dart';
import 'package:zapitly_store_at_door/common/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zapitly_store_at_door/common/widgets/footer_view.dart';

class NotLoggedInScreen extends StatefulWidget {
  final String? routesall;
  final Function(bool success) callBack;
  const NotLoggedInScreen({super.key, this.routesall, required this.callBack});

  @override
  State<NotLoggedInScreen> createState() => _NotLoggedInScreenState();
}

class _NotLoggedInScreenState extends State<NotLoggedInScreen> {
  Future<void> saveStringToPrefs(String key, String value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
    print("Value saved: $key = $value");
  }

  @override
  void initState() {
    super.initState();
    saveStringToPrefs(
        'routesnamesvariable', '${widget.routesall}'); // init ke time call karo
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: FooterView(
        child: Center(
          child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  Images.guest,
                  width: MediaQuery.of(context).size.height * 0.25,
                  height: MediaQuery.of(context).size.height * 0.25,
                ),
                SizedBox(height: MediaQuery.of(context).size.height * 0.01),
                Text(
                  'you_are_not_logged_in'.tr,
                  style: robotoBold.copyWith(
                      fontSize: MediaQuery.of(context).size.height * 0.023),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: MediaQuery.of(context).size.height * 0.01),
                Text(
                  'please_login_to_continue'.tr,
                  style: robotoRegular.copyWith(
                      fontSize: MediaQuery.of(context).size.height * 0.0175,
                      color: Theme.of(context).disabledColor),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: MediaQuery.of(context).size.height * 0.04),
                SizedBox(
                  width: 200,
                  child: CustomButton(
                      buttonText: 'login'.tr,
                      height: 40,
                      onPressed: () async {
                        if (!ResponsiveHelper.isDesktop(context)) {
                          log("numberdaar hai bhai hmbe ${Get.currentRoute} ${widget.routesall}");

                          if (widget.routesall == 'cart') {
                            await Get.toNamed(RouteHelper.getSignInRoute(
                                Get.currentRoute,
                                newscreen: widget.routesall));
                          } else {
                            await Get.toNamed(RouteHelper.getSignInRoute(
                                Get.currentRoute,
                                newscreen: widget.routesall));
                          }

                          // await Get.offNamed(RouteHelper.getSignInRoute(
                          //     Get.currentRoute,
                          //     newscreen: widget.routesall));
                        } else {
                          Get.dialog(
                                  const Center(
                                      child: AuthDialogWidget(
                                          exitFromApp: false,
                                          backFromThis: true)),
                                  barrierDismissible: false)
                              .then((value) => widget.callBack(true));
                        }
                        if (Get.find<OrderController>().showBottomSheet) {
                          Get.find<OrderController>().showRunningOrders();
                        }
                        widget.callBack(true);
                      }),
                ),
              ]),
        ),
      ),
    );
  }
}
