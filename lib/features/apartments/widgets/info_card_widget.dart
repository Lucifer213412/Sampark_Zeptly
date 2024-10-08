import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/features/address/domain/models/address_model.dart';
import 'package:grocery_app/features/apartments/controllers/apartment_list_controller.dart';
import 'package:grocery_app/features/apartments/domain/models/apartment_info_model.dart';
import 'package:grocery_app/features/apartments/screens/apartment_info_screen.dart';
import 'package:grocery_app/features/splash/controllers/splash_controller.dart';
import 'package:grocery_app/util/styles.dart';

import '../../../helper/route_helper.dart';

Widget infoCard(ApartmentListController controller, ApartmentInfo apartment,
    BuildContext context, Function onApartmentSelected) {
  return Padding(
    padding: const EdgeInsets.all(8.0),
    child: InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ApartmentInfoScreen(
              name: apartment.name,
              address: apartment.address ?? "",
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              Row(
                children: [
                  ClipRRect(
                    child: Image.network(
                      'https://prateekgroup.com/Views/lp_grandcity/images/about_img1.jpg',
                      height: 70,
                      width: 100,
                      fit: BoxFit.cover,
                    ),
                  ),
                  SizedBox(width: 16),
                  Text(
                    apartment.name,
                    style:
                        robotoMedium.copyWith(fontSize: 16, letterSpacing: 0.5),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
              SizedBox(
                child: Text(
                  apartment.address ?? "",
                  maxLines: 2,
                  style: TextStyle(fontWeight: FontWeight.w300, wordSpacing: 1),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    onTap: () {
                      Get.toNamed(RouteHelper.getMapRoute(
                        AddressModel(
                          id: apartment.id,
                          address: apartment.address,
                          latitude: apartment.latitude,
                          longitude: apartment.longitude,
                          contactPersonNumber: '',
                          contactPersonName: '',
                          addressType: '',
                        ),
                        'store',
                        Get.find<SplashController>()
                            .getModuleConfig(Get.find<SplashController>()
                                .module!
                                .moduleType!)
                            .newVariation!,
                        storeName: apartment.name,
                      ));
                    },
                    child: Container(
                      padding: EdgeInsets.fromLTRB(8, 4, 8, 4),
                      decoration: BoxDecoration(
                          border: Border.all(color: Colors.black45)),
                      child: Row(
                        children: [
                          Icon(
                            Icons.explore_outlined,
                            color: Theme.of(context).primaryColor,
                            size: 14,
                          ),
                          Text(
                            " Direction",
                            style: robotoMedium.copyWith(
                                color: Theme.of(context).primaryColor,
                                fontSize: 12),
                          )
                        ],
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      onApartmentSelected();
                    },
                    child: Container(
                      padding: EdgeInsets.fromLTRB(8, 4, 8, 4),
                      decoration: BoxDecoration(
                          border: Border.all(
                              color: Theme.of(context).primaryColor)),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            color: Theme.of(context).primaryColor,
                            size: 14,
                          ),
                          Text(" Select",
                              style: robotoMedium.copyWith(
                                  color: Theme.of(context).primaryColor,
                                  fontSize: 12))
                        ],
                      ),
                    ),
                  )
                ],
              )
            ],
          ),
        ),
      ),
    ),
  );
}
