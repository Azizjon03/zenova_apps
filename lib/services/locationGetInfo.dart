import 'package:geocoding/geocoding.dart';

class LocationService {
  /// Kiritilgan koordinatalar uchun manzilni qaytaradi
  Future<String> getAddressFromCoordinates(double latitude, double longitude) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isNotEmpty) {
        Placemark placemark = placemarks.first;
        return '${placemark.subLocality}, ${placemark.locality}';
      } else {
        return 'No address found for these coordinates.';
      }
    } catch (e) {
      return 'Error occurred: $e';
    }
  }

}