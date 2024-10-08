import 'package:grocery_app/features/apartments/domain/models/apartment_info_model.dart';

abstract class ApartmentRepository {
  Future<List<ApartmentInfo>> getApartments();
}
