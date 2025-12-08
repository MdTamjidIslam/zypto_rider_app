








// import 'dart:async';
// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_map/flutter_map.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:get/get.dart';
// import 'package:http/http.dart' as http;
// import 'package:latlong2/latlong.dart';
//
// import '../../../data/place_result.dart';
// import '../../../data/job.dart';
//
// enum JobStage {
//   awaitingAccept,
//   pickingUp,
//   delivering,
// }
//
// class JobDetailController extends GetxController {
//   final MapController mapController = MapController();
//
//   final Rx<LatLng> center = LatLng(23.7808, 90.2794).obs;
//   final RxDouble zoom = 13.0.obs;
//
//   final Rxn<LatLng> myLocation = Rxn<LatLng>();
//   StreamSubscription<Position>? _positionSub;
//   final RxBool followMe = true.obs;
//
//   final TextEditingController searchController = TextEditingController();
//   final RxBool searching = false.obs;
//   final RxnString errorText = RxnString();
//   final RxList<PlaceResult> searchResults = <PlaceResult>[].obs;
//   final Rxn<LatLng> searchedLocation = Rxn<LatLng>();
//
//   /// ⬇️ Ei list e OSRM theke asha full road geometry thakbe
//   final RxList<LatLng> routePoints = <LatLng>[].obs;
//
//   final RxList<LatLng> myTrail = <LatLng>[].obs;
//
//   /// Job theke asha pickup & delivery
//   final Rxn<LatLng> pickupLocation = Rxn<LatLng>();
//   final Rxn<LatLng> deliveryLocation = Rxn<LatLng>();
//
//   Job? job;
//
//   final currentStage = JobStage.awaitingAccept.obs;
//
//   @override
//   void onInit() {
//     super.onInit();
//
//     initMyLocationStream();
//
//     // 1) Home theke pathano job read
//     final args = Get.arguments;
//     if (args is Job) {
//       job = args;
//
//       final pick = LatLng(job!.pickupLat, job!.pickupLng);
//       final del  = LatLng(job!.deliveryLat, job!.deliveryLng);
//
//       pickupLocation.value   = pick;
//       deliveryLocation.value = del;
//
//       // map center pickup e
//       center.value = pick;
//       zoom.value   = 14;
//       mapController.move(pick, zoom.value);
//
//       // 2) OSRM diye pickup→delivery route build
//       _buildRoutePickupToDelivery();
//     }
//   }
//
//   @override
//   void onClose() {
//     _positionSub?.cancel();
//     searchController.dispose();
//     super.onClose();
//   }
//
//   Future<bool> _ensureLocationPermission() async {
//     try {
//       final serviceEnabled = await Geolocator.isLocationServiceEnabled();
//       if (!serviceEnabled) {
//         errorText.value =
//         "Location service off ache.\nPlease GPS on kore abar try korun.";
//         return false;
//       }
//
//       LocationPermission permission = await Geolocator.checkPermission();
//       if (permission == LocationPermission.denied) {
//         permission = await Geolocator.requestPermission();
//       }
//
//       if (permission == LocationPermission.denied ||
//           permission == LocationPermission.deniedForever) {
//         errorText.value =
//         "Location permission deny kora.\nApp setting theke allow korun.";
//         return false;
//       }
//
//       errorText.value = null;
//       return true;
//     } on PermissionDefinitionsNotFoundException {
//       errorText.value =
//       "AndroidManifest.xml e location permissions define kora nai.\n"
//           "<uses-permission android:name=\"android.permission.ACCESS_FINE_LOCATION\" />\n"
//           "<uses-permission android:name=\"android.permission.ACCESS_COARSE_LOCATION\" /> add korte hobe.";
//       return false;
//     } on LocationServiceDisabledException {
//       errorText.value = "Location service disabled.\nGPS on kore abar try korun.";
//       return false;
//     } catch (e) {
//       errorText.value = "Location permission error: $e";
//       return false;
//     }
//   }
//
//   /// 🔵 MAIN: Pickup → Delivery route (road follow kore)
//   Future<void> _buildRoutePickupToDelivery() async {
//     if (pickupLocation.value == null || deliveryLocation.value == null) {
//       routePoints.clear();
//       return;
//     }
//
//     final start = pickupLocation.value!;
//     final dest  = deliveryLocation.value!;
//
//     try {
//       final url = Uri.parse(
//         'https://router.project-osrm.org/route/v1/driving'
//             '/${start.longitude},${start.latitude};${dest.longitude},${dest.latitude}'
//             '?overview=full&geometries=geojson',
//       );
//
//       final resp = await http.get(url);
//       if (resp.statusCode != 200) {
//         throw Exception('OSRM HTTP ${resp.statusCode}');
//       }
//
//       final body = json.decode(resp.body);
//       if (body['routes'] == null ||
//           (body['routes'] as List).isEmpty ||
//           body['routes'][0]['geometry'] == null) {
//         throw Exception('No route found');
//       }
//
//       final geometry = body['routes'][0]['geometry'];
//       final coords = geometry['coordinates'] as List;
//
//       final pts = coords.map<LatLng>((c) {
//         final lon = (c[0] as num).toDouble();
//         final lat = (c[1] as num).toDouble();
//         return LatLng(lat, lon);
//       }).toList();
//
//       routePoints
//         ..clear()
//         ..addAll(pts);
//       errorText.value = null;
//
//       // camera ke duita point cover kore fit kore dei
//       try {
//         final bounds = LatLngBounds.fromPoints([start, dest]);
//         mapController.fitCamera(
//           CameraFit.bounds(
//             bounds: bounds,
//             padding: const EdgeInsets.all(60),
//           ),
//         );
//       } catch (_) {}
//     } catch (e) {
//       // Jodi API fail kore, fallback: straight line (tui chaile ei part o bad dite paros)
//       errorText.value = "Route build error: $e";
//       routePoints
//         ..clear()
//         ..addAll([start, dest]);
//     }
//   }
//
//   Future<void> initMyLocationStream() async {
//     final ok = await _ensureLocationPermission();
//     if (!ok) return;
//
//     try {
//       final pos = await Geolocator.getCurrentPosition(
//         desiredAccuracy: LocationAccuracy.high,
//       );
//       final current = LatLng(pos.latitude, pos.longitude);
//
//       myLocation.value = current;
//       myTrail
//         ..clear()
//         ..add(current);
//
//       if (followMe.value) {
//         center.value = current;
//         zoom.value   = 16;
//         mapController.move(current, zoom.value);
//       }
//
//       const settings = LocationSettings(
//         accuracy: LocationAccuracy.high,
//         distanceFilter: 5,
//       );
//
//       _positionSub?.cancel();
//       _positionSub =
//           Geolocator.getPositionStream(locationSettings: settings).listen(
//                 (pos) async {
//               final curr = LatLng(pos.latitude, pos.longitude);
//               myLocation.value = curr;
//               myTrail.add(curr);
//             },
//             onError: (e) {
//               errorText.value = "Realtime location stream error: $e";
//             },
//           );
//     } catch (e) {
//       errorText.value = "Current location nite problem: $e";
//     }
//   }
//
//   void toggleFollowMe() {
//     followMe.value = !followMe.value;
//   }
//
//   void goToMyLocation() {
//     if (myLocation.value == null) return;
//     center.value = myLocation.value!;
//     zoom.value   = 16;
//     mapController.move(myLocation.value!, zoom.value);
//   }
//
//   // === actions ===
//   void onDecline() {
//     Get.back();
//   }
//
//   void onAccept() {
//     currentStage.value = JobStage.pickingUp;
//   }
//
//   void onPickedUp() {
//     currentStage.value = JobStage.delivering;
//   }
//
//   void onDelivered() {
//     Get.snackbar('Done', 'Order has been delivered');
//     Get.back();
//   }
// }











import 'dart:async';
import 'dart:convert';

import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../../../data/job.dart';

enum JobStage {
  awaitingAccept, // initial: accept / decline
  pickingUp,      // accepted: call/chat + picked up button
  delivering,     // picked up: only "Delivered" button
}

class JobDetailController extends GetxController {
  final MapController mapController = MapController();

  /// Map center & zoom
  final Rx<LatLng> center = LatLng(23.7808, 90.2794).obs;
  final RxDouble zoom = 13.0.obs;

  /// Rider live location (optional)
  final Rxn<LatLng> myLocation = Rxn<LatLng>();
  StreamSubscription<Position>? _positionSub;
  final RxBool followMe = true.obs;

  /// Job pickup & delivery
  final Rxn<LatLng> pickupLocation = Rxn<LatLng>();
  final Rxn<LatLng> deliveryLocation = Rxn<LatLng>();

  /// OSRM / fallback polyline
  final RxList<LatLng> routePoints = <LatLng>[].obs;

  Job? job;

  /// UI stage
  final currentStage = JobStage.awaitingAccept.obs;

  @override
  void onInit() {
    super.onInit();

    // 1) Home → Get.toNamed('/job-detail', arguments: job);
    final args = Get.arguments;
    if (args is Job) {
      job = args;
      pickupLocation.value   = LatLng(job!.pickupLat, job!.pickupLng);
      deliveryLocation.value = LatLng(job!.deliveryLat, job!.deliveryLng);
    } else {
      // fallback dummy points
      pickupLocation.value   = const LatLng(23.7808, 90.2794);
      deliveryLocation.value = const LatLng(23.7960, 90.4070);
    }

    // Map initial center/zoom (FlutterMap e MapOptions theke use hobe)
    if (pickupLocation.value != null) {
      center.value = pickupLocation.value!;
      zoom.value   = 14;
    }

    // 2) Rider location (optional, chaile comment-out korte paro)
    _initMyLocationStream();

    // 3) OSRM diye pickup → delivery route build
    _buildRoutePickupToDelivery();
  }

  @override
  void onClose() {
    _positionSub?.cancel();
    super.onClose();
  }

  // ---------- Realtime rider location ----------
  Future<void> _initMyLocationStream() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      myLocation.value = LatLng(pos.latitude, pos.longitude);

      const settings = LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      );

      _positionSub =
          Geolocator.getPositionStream(locationSettings: settings).listen(
                (pos) {
              myLocation.value = LatLng(pos.latitude, pos.longitude);
            },
          );
    } catch (_) {
      // ignore
    }
  }

  // ---------- OSRM: pickup → delivery road polyline ----------
  Future<void> _buildRoutePickupToDelivery() async {
    final start = pickupLocation.value;
    final dest  = deliveryLocation.value;

    if (start == null || dest == null) {
      routePoints.clear();
      return;
    }

    try {
      final url = Uri.parse(
        'https://router.project-osrm.org/route/v1/driving'
            '/${start.longitude},${start.latitude};${dest.longitude},${dest.latitude}'
            '?overview=full&geometries=geojson',
      );

      final resp = await http.get(url);

      if (resp.statusCode != 200) {
        // server error → straight line
        routePoints
          ..clear()
          ..addAll([start, dest]);
        return;
      }

      final body = json.decode(resp.body);
      final routes = body['routes'] as List?;
      if (routes == null || routes.isEmpty) {
        routePoints
          ..clear()
          ..addAll([start, dest]);
        return;
      }

      final coords = routes[0]['geometry']['coordinates'] as List;

      final pts = coords.map<LatLng>((c) {
        final lon = (c[0] as num).toDouble(); // [lon, lat]
        final lat = (c[1] as num).toDouble();
        return LatLng(lat, lon);
      }).toList();

      if (pts.length < 2) {
        routePoints
          ..clear()
          ..addAll([start, dest]);
        return;
      }

      routePoints
        ..clear()
        ..addAll(pts);
    } catch (_) {
      // network / parse fail → straight fallback
      routePoints
        ..clear()
        ..addAll([start, dest]);
    }
  }

  // ===== Stage actions =====
  void onDecline() {
    Get.back();
  }

  void onAccept() {
    currentStage.value = JobStage.pickingUp;
  }

  void onPickedUp() {
    currentStage.value = JobStage.delivering;
  }

  void onDelivered() {
    Get.snackbar('Done', 'Order has been delivered');
    Get.back();
  }
}





