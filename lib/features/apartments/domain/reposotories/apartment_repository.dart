import 'package:grocery_app/features/apartments/domain/models/apartment_info_model.dart';
import 'package:grocery_app/features/apartments/domain/services/apartment_service.dart';

class ApartmentRepository {
  final ApartmentService _apartmentService = ApartmentService();

  Future<List<ApartmentInfo>> fetchApartments(String lat, String lng) async {
    try {
      return await _apartmentService.fetchApartments(lat, lng);
    } catch (e) {
      throw Exception('Failed to fetch apartments: $e');
    }
  }
}
