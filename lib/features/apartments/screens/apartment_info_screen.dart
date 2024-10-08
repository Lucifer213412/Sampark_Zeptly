import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import 'package:grocery_app/common/widgets/menu_drawer.dart';
import 'package:grocery_app/features/address/domain/models/address_model.dart';
import 'package:grocery_app/features/apartments/controllers/apartment_list_controller.dart';
import 'package:grocery_app/features/search/widgets/search_field_widget.dart';
import 'package:grocery_app/helper/responsive_helper.dart';
import 'package:grocery_app/util/dimensions.dart';
import 'package:grocery_app/util/styles.dart';

class ApartmentInfoScreen extends StatefulWidget {
  final String name;
  final String address;
  const ApartmentInfoScreen({
    super.key,
    required this.name,
    required this.address,
  });

  @override
  State<ApartmentInfoScreen> createState() => _ApartmentInfoState();
}

class _ApartmentInfoState extends State<ApartmentInfoScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: ResponsiveHelper.isDesktop(context)
            ? Colors.transparent
            : Theme.of(context).cardColor,
        endDrawer: const MenuDrawer(),
        endDrawerEnableOpenDragGesture: false,
        body: SafeArea(
          child: Center(
              child: Container(
                  height: ResponsiveHelper.isDesktop(context) ? 600 : null,
                  width: ResponsiveHelper.isDesktop(context)
                      ? 700
                      : Dimensions.webMaxWidth,
                  decoration: MediaQuery.of(context).size.width > 700
                      ? BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius:
                              BorderRadius.circular(Dimensions.radiusSmall),
                        )
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      children: [
                        SizedBox(height: Dimensions.paddingSizeDefault),
                        Text(widget.name, style: robotoMedium),
                        const SizedBox(height: Dimensions.paddingSizeDefault),
                        Container(
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8)),
                          child: ClipRRect(
                            child: Image.network(
                              'https://prateekgroup.com/Views/lp_grandcity/images/about_img1.jpg',
                              height: 400,
                              width: 400,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Text(widget.address,
                            style: robotoBold.copyWith(fontSize: 20)),
                        SizedBox(
                          height: 30,
                        ),
                      ],
                    ),
                  )
                  //  GetBuilder<ApartmentListController>(
                  //   builder: (apartmentListController) {
                  //     return ResponsiveHelper.isDesktop(context)
                  //         ? SizedBox.shrink()
                  //         : Column(
                  //             children: [],
                  //           );
                  //   },
                  // ),
                  )),
        ));
  }
}
