import 'package:get/get.dart';
import 'package:grocery_app/features/address/domain/models/address_model.dart';
import 'package:grocery_app/features/apartments/domain/models/apartment_info_model.dart';
import 'package:grocery_app/features/location/controllers/location_controller.dart';
import 'package:grocery_app/features/location/domain/services/location_service_interface.dart';

import '../domain/reposotories/apartment_repository.dart';

class ApartmentListController extends GetxController {
  final ApartmentRepository _apartmentRepository = ApartmentRepository();
  List<ApartmentInfo> apartments = [];
  List<ApartmentInfo> filteredApartments = []; // New list to hold filtered data
  bool isLoading = true;

  // @override
  // void onInit() {
  //   super.onInit();
  //   // fetchApartmentList();
  // }

  Future<void> fetchApartmentList(String lat, String lng) async {
    try {
      isLoading = true;
      update(); // Notify listeners about loading state

      apartments = await _apartmentRepository.fetchApartments(lat, lng);
      filteredApartments = apartments; // Initialize with all apartments
    } catch (e) {
      print('Error fetching apartments: $e');
    } finally {
      isLoading = false;
      update(); // Notify listeners after data is fetched
    }
  }

  // New method to filter apartments by name
  void searchApartments(String query) {
    if (query.isEmpty) {
      // Reset to show all apartments when the query is empty
      filteredApartments = apartments;
    } else {
      // Filter apartments by partial name match
      filteredApartments = apartments
          .where((apartment) =>
              apartment.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
    update(); // Update the UI with filtered apartments
  }

  void onSkipPressed(
      AddressModel address,
      bool fromSignUp,
      String route,
      bool canRoute,
      bool isDesktop,
      LocationServiceInterface locationServiceInterface) {
    LocationController locationController =
        LocationController(locationServiceInterface: locationServiceInterface);
    locationController.saveAddressAndNavigate(
        address, fromSignUp, route, canRoute, isDesktop);
  }

  void onApartmentSelected(
      AddressModel address,
      bool fromSignUp,
      String route,
      bool canRoute,
      bool isDesktop,
      LocationServiceInterface locationServiceInterface,
      String latitude,
      String longitude,
      String completeAddress,
      String societyName) {
    LocationController locationController =
        LocationController(locationServiceInterface: locationServiceInterface);
    AddressModel updatedAddress = address.copyWith(
        latitude: latitude,
        longitude: longitude,
        address: completeAddress,
        societyName: societyName);

    locationController.saveAddressAndNavigate(
        updatedAddress, fromSignUp, route, canRoute, isDesktop);
  }
}
