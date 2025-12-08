import 'package:latlong2/latlong.dart';

class Job {
  final String title;
  final String subtitle;
  final double pickupLat;
  final double pickupLng;
  final double deliveryLat;
  final double deliveryLng;

  Job({
    required this.title,
    required this.subtitle,
    required this.pickupLat,
    required this.pickupLng,
    required this.deliveryLat,
    required this.deliveryLng,
  });

  LatLng get pickup => LatLng(pickupLat, pickupLng);
  LatLng get delivery => LatLng(deliveryLat, deliveryLng);
}