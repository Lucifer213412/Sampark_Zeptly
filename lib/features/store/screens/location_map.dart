import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class OpenAppsScreen extends StatelessWidget {
  const OpenAppsScreen({Key? key}) : super(key: key);

  // Function to open Google Maps
  Future<void> openGoogleMaps(double latitude, double longitude) async {
    final googleMapsUrl =
        'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude';
    if (await canLaunch(googleMapsUrl)) {
      await launch(googleMapsUrl);
    } else {
      throw 'Could not launch $googleMapsUrl';
    }
  }

  // Function to open WhatsApp
  Future<void> openWhatsApp(String phoneNumber) async {
    final whatsappUrl =
        'https://wa.me/$phoneNumber'; // Phone number in international format without '+'
    if (await canLaunch(whatsappUrl)) {
      await launch(whatsappUrl);
    } else {
      throw 'Could not launch $whatsappUrl';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Open External Apps'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () => openGoogleMaps(
                  28.7041, 77.1025), // Example coordinates for Delhi
              child: const Text('Open Google Maps'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () =>
                  openWhatsApp('1234567890'), // Example phone number
              child: const Text('Open WhatsApp'),
            ),
          ],
        ),
      ),
    );
  }
}
