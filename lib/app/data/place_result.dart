import 'package:latlong2/latlong.dart';

class PlaceResult {
  final String name;
  final LatLng coord;
  const PlaceResult({required this.name, required this.coord});
}