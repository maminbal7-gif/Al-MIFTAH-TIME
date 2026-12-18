import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class GlobalLocationResult {
  final double lat;
  final double lng;
  final String city;
  final String country;
  final bool isAuto;

  const GlobalLocationResult({
    required this.lat,
    required this.lng,
    required this.city,
    required this.country,
    required this.isAuto,
  });
}

class GlobalLocationService {
  static const List<GlobalLocationResult> offlineCities = [
    GlobalLocationResult(lat: 29.98, lng: 66.84, city: 'مستونگ / کوئٹہ', country: 'پاکستان', isAuto: false),
    GlobalLocationResult(lat: 24.8607, lng: 67.0011, city: 'کراچی', country: 'پاکستان', isAuto: false),
    GlobalLocationResult(lat: 31.5204, lng: 74.3587, city: 'لاہور', country: 'پاکستان', isAuto: false),
    GlobalLocationResult(lat: 21.4225, lng: 39.8262, city: 'مکہ مکرمہ', country: 'سعودی عرب', isAuto: false),
    GlobalLocationResult(lat: 24.4672, lng: 39.6112, city: 'مدینہ منورہ', country: 'سعودی عرب', isAuto: false),
    GlobalLocationResult(lat: 41.0082, lng: 28.9784, city: 'استنبول', country: 'ترکی', isAuto: false),
    GlobalLocationResult(lat: 51.5072, lng: -0.1276, city: 'لندن', country: 'برطانیہ', isAuto: false),
    GlobalLocationResult(lat: 40.7128, lng: -74.0060, city: 'نیویارک', country: 'امریکا', isAuto: false),
  ];

  Future<GlobalLocationResult> detectAutoLocation() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) return offlineCities.first;

    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
      return offlineCities.first;
    }

    final pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.medium,
    );

    String city = 'موجودہ مقام';
    String country = '';
    try {
      final places = await placemarkFromCoordinates(pos.latitude, pos.longitude);
      if (places.isNotEmpty) {
        city = places.first.locality ?? places.first.subAdministrativeArea ?? city;
        country = places.first.country ?? '';
      }
    } catch (_) {}

    return GlobalLocationResult(
      lat: pos.latitude,
      lng: pos.longitude,
      city: city,
      country: country,
      isAuto: true,
    );
  }
}
