import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import 'package:grocery_app/common/widgets/menu_drawer.dart';
import 'package:grocery_app/features/address/domain/models/address_model.dart';
import 'package:grocery_app/features/apartments/screens/apartment_info_screen.dart';
import 'package:grocery_app/features/apartments/controllers/apartment_list_controller.dart';
import 'package:grocery_app/features/apartments/widgets/info_card_widget.dart';
import 'package:grocery_app/features/location/domain/services/location_service_interface.dart';
import 'package:grocery_app/features/search/widgets/search_field_widget.dart';
import 'package:grocery_app/helper/responsive_helper.dart';
import 'package:grocery_app/util/dimensions.dart';
import 'package:grocery_app/util/styles.dart';

class ListOfApartments extends StatefulWidget {
  final AddressModel? address;
  final bool fromSignUp;
  final String? route;
  final bool canRoute;
  final bool isDesktop;
  final LocationServiceInterface locationServiceInterface;

  const ListOfApartments({
    super.key,
    this.address,
    required this.fromSignUp,
    this.route,
    required this.canRoute,
    required this.isDesktop,
    required this.locationServiceInterface,
  });

  @override
  State<ListOfApartments> createState() => _ListOfApartmentsState();
}

class _ListOfApartmentsState extends State<ListOfApartments> {
  TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final ApartmentListController controller =
        Get.put(ApartmentListController());
    print('init callled');
    controller.fetchApartmentList(
        widget.address!.latitude ?? "", widget.address!.longitude ?? "");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ResponsiveHelper.isDesktop(context)
          ? Colors.transparent
          : Theme.of(context).primaryColorLight,
      endDrawer: const MenuDrawer(),
      endDrawerEnableOpenDragGesture: false,
      // appBar: PreferredSize(preferredSize: , child: child),
      body: SafeArea(
        child: GetBuilder<ApartmentListController>(
          builder: (apartmentListController) {
            return ResponsiveHelper.isDesktop(context)
                ? SizedBox.shrink()
                : Center(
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
                      child: Column(
                        children: [
                          Container(
                            padding: EdgeInsets.all(16),
                            color: Theme.of(context).primaryColor,
                            child: SizedBox(
                              width: Dimensions.webMaxWidth,
                              child: SearchFieldWidget(
                                controller: _searchController,
                                radius: 0,
                                hint: 'Search for your apartment',
                                suffixIcon: _searchController.text.isNotEmpty
                                    ? Icons.cancel
                                    : Icons.arrow_forward,
                                prefixIcon: Icons.location_on_outlined,
                                iconColor: Theme.of(context).disabledColor,
                                filledColor:
                                    Theme.of(context).colorScheme.surface,
                                onChanged: (text) {
                                  apartmentListController
                                      .searchApartments(text);
                                },
                                iconPressed: () {
                                  _searchController.clear();
                                  apartmentListController.searchApartments('');
                                },
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              IconButton(
                                icon: Icon(Icons.arrow_back),
                                onPressed: () {
                                  Get.back();
                                },
                              ),
                              Text('Near by 10 KM Socialities',
                                  style: robotoBold.copyWith(fontSize: 16)),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Expanded(
                            child: ListView.builder(
                              itemCount: apartmentListController
                                  .filteredApartments.length,
                              itemBuilder: (BuildContext context, int index) {
                                final apartment = apartmentListController
                                    .filteredApartments[index];
                                return infoCard(
                                    apartmentListController, apartment, context,
                                    () {
                                  apartmentListController.onApartmentSelected(
                                    widget.address!,
                                    widget.fromSignUp,
                                    widget.route!,
                                    widget.canRoute,
                                    widget.isDesktop,
                                    widget.locationServiceInterface,
                                    apartment.latitude,
                                    apartment.longitude,
                                    apartment.address ?? "",
                                    apartment.name,
                                  );
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
          },
        ),
      ),
    );
  }
}
