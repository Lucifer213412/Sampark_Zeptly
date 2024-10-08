import 'package:grocery_app/features/apartments/screens/apartment_info_screen.dart';

import '../models/apartment_info_model.dart';

abstract class ApartmentServiceInterface {
  Future<List<ApartmentInfo>> getListOfApartments();
}
