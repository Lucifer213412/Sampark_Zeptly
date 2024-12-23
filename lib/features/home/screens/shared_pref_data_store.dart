import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesHelpersavedata {
  // Function to save id and name to SharedPreferences
  Future<void> savenameid(String id, String name, String valuesave) async {
    // Get the SharedPreferences instance
    SharedPreferences prefs = await SharedPreferences.getInstance();

    // Save id and name
    await prefs.setString('id', id);
    await prefs.setString('valuesave', valuesave);
    await prefs.setString('name', name);
  }

  // Function to get id and name from SharedPreferences
  Future<Map<String, String?>> getData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    // Get id and name from SharedPreferences
    String? id = prefs.getString('id');
    String? name = prefs.getString('name');
    String? valuesave = prefs.getString('valuesave');

    return {'id': id, 'name': name, 'valuesave': valuesave};
  }

  Future<void> savelatlng(double latitude, double longitude) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('latitude', latitude.toString());
    await prefs.setString('longitude', longitude.toString());
  }
}
