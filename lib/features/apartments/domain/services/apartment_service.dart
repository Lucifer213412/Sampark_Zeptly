import 'dart:convert';
import 'package:grocery_app/api/api_client.dart';
import 'package:grocery_app/features/apartments/domain/models/apartment_info_model.dart';
import 'package:grocery_app/features/apartments/screens/apartment_info_screen.dart';
import 'package:grocery_app/helper/module_helper.dart';
import 'package:grocery_app/util/app_constants.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApartmentService {
  // Replace with actual base URL

  Future<List<ApartmentInfo>> fetchApartments(String lat, String lng) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    Map<String, String>? header = {
      'Content-Type': 'application/json; charset=UTF-8',
      AppConstants.localizationKey: AppConstants.languages[0].languageCode!,
      AppConstants.moduleId: '${ModuleHelper.getCacheModule()?.id}',
      'Authorization': 'Bearer ${prefs.getString(AppConstants.token)}'
    };
    try {
      //   Response response = await ApiClient.getData(
      //   '${AppConstants.getCartListUri}${!AuthHelper.isLoggedIn() ? '?guest_id=${AuthHelper.getGuestId()}' : ''}',
      //   headers: ModuleHelper.getModule()?.id == null ? header : null,
      // );
      print(lat);
      print(lng);
      final response = await http.get(
          Uri.parse(
              '${AppConstants.baseUrl}${AppConstants.listOfApartments}?lat=$lat&lng=$lng&radius=100'),
          headers: header);
      if (response.statusCode == 200) {
        print(response.body);
        return apartmentInfoFromJson(response.body);
      } else {
        throw Exception('Failed to load apartments');
      }
    } catch (e) {
      throw Exception('Error fetching apartments: $e');
    }
  }
}
