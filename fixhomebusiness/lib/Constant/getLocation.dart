import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class LocationServices {
    static Future<Position?> getLocation(BuildContext context) async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      _showAlert(context : context, message: "Location services are disabled. Please enable them.",  onTap: () => Navigator.pop(context));
      return null;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _showAlert(context : context, message:  "Location permission denied.", onTap: () => Navigator.pop(context),);
        return null;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      _showAlert(context : context,message: "Location permissions are permanently denied.",  onTap: () => Navigator.pop(context));
      return null;
    }

    return await Geolocator.getCurrentPosition();
  }

   static void _showAlert({required BuildContext context, required String message, required VoidCallback onTap}) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Permission Required"),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: onTap,
              child: const Text("OK"),
            ),
          ],
        ),
      );
    }
}