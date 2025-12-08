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
// import '../../../data/job.dart';
// import '../../../data/place_result.dart';
//
//
//
//
// class HomeController extends GetxController {
//   //TODO: Implement HomeController
//
//   /// Map controller (flutter_map)
//   final MapController mapController = MapController();
//
//   /// Initial center (Dhaka)
//   final Rx<LatLng> center = LatLng(23.7808, 90.2794).obs;
//   final RxDouble zoom = 13.0.obs;
//
//   /// ✅ Realtime "Me" location
//   final Rxn<LatLng> myLocation = Rxn<LatLng>();
//   StreamSubscription<Position>? _positionSub;
//   final RxBool followMe = true.obs;
//
//   /// 🔍 Search
//   final TextEditingController searchController = TextEditingController();
//   final RxBool searching = false.obs;
//   final RxnString errorText = RxnString();
//   final RxList<PlaceResult> searchResults = <PlaceResult>[].obs;
//   final Rxn<LatLng> searchedLocation = Rxn<LatLng>();
//
//   /// ➕ Route points: amar location theke destination porjonto (road-follow)
//   final RxList<LatLng> routePoints = <LatLng>[].obs;
//
//   /// ➕ Live movement trail: ami jekhane jekhane gesi oitar line
//   final RxList<LatLng> myTrail = <LatLng>[].obs;
//
//   // @override
//   // void onInit() {
//   //   super.onInit();
//   //   // initMyLocationStream();
//   // }
//
//   @override
//   void onClose() {
//     _positionSub?.cancel();
//     searchController.dispose();
//     super.onClose();
//   }
//
//   /// ---------- LOCATION PERMISSION HELPER ----------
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
//           "Add kore dao:\n"
//           "<uses-permission android:name=\"android.permission.ACCESS_FINE_LOCATION\" />\n"
//           "<uses-permission android:name=\"android.permission.ACCESS_COARSE_LOCATION\" />";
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
//   /// ---------- 🧠 ROUTE BUILD (OSRM diye) ----------
//   Future<void> _buildRoute() async {
//     if (myLocation.value == null || searchedLocation.value == null) {
//       routePoints.clear();
//       return;
//     }
//
//     final start = myLocation.value!;
//     final dest = searchedLocation.value!;
//
//     try {
//       // OSRM public demo server (driving)
//       final url = Uri.parse(
//         'https://router.project-osrm.org/route/v1/driving'
//             '/${start.longitude},${start.latitude};${dest.longitude},${dest.latitude}'
//             '?overview=full&geometries=geojson',
//       );
//
//       final resp = await http.get(url);
//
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
//       final List<LatLng> pts = coords.map<LatLng>((c) {
//         // c = [lon, lat]
//         final lon = (c[0] as num).toDouble();
//         final lat = (c[1] as num).toDouble();
//         return LatLng(lat, lon);
//       }).toList();
//
//       routePoints
//         ..clear()
//         ..addAll(pts);
//       errorText.value = null;
//     } catch (e) {
//       errorText.value = "Route build error: $e";
//       routePoints
//         ..clear()
//         ..addAll([start, dest]); // fallback: straight line
//     }
//   }
//
//   /// ---------- ✅ Realtime location stream ----------
//   Future<void> initMyLocationStream() async {
//     final ok = await _ensureLocationPermission();
//     if (!ok) return;
//
//     try {
//       // first current position
//       final pos = await Geolocator.getCurrentPosition(
//         desiredAccuracy: LocationAccuracy.high,
//       );
//       final current = LatLng(pos.latitude, pos.longitude);
//
//       myLocation.value = current;
//       center.value = current;
//       zoom.value = 16;
//       myTrail
//         ..clear()
//         ..add(current);
//
//       mapController.move(current, zoom.value);
//
//       // jodi already kono destination select kora thake -> route build
//       if (searchedLocation.value != null) {
//         _buildRoute();
//       }
//
//       // then stream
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
//
//               // ✅ realtime move holeo route পুনরায় হিসাব
//               if (searchedLocation.value != null) {
//                 await _buildRoute();
//               }
//
//               if (followMe.value) {
//                 center.value = curr;
//                 mapController.move(curr, zoom.value);
//               }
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
//   /// ---------- 🔍 Search API (Nominatim / OpenStreetMap) ----------
//   Future<void> searchLocation() async {
//     final rawQuery = searchController.text.trim();
//     if (rawQuery.isEmpty) return;
//
//     searching.value = true;
//     searchResults.clear();
//     errorText.value = null;
//
//     try {
//       final uri = Uri.https(
//         'nominatim.openstreetmap.org',
//         '/search',
//         <String, String>{
//           'q': rawQuery,
//           'format': 'json',
//           'limit': '5',
//         },
//       );
//
//       final resp = await http.get(
//         uri,
//         headers: {
//           'User-Agent': 'flutter_map_realtime_search_demo/1.0',
//         },
//       );
//
//       if (resp.statusCode != 200) {
//         throw Exception('HTTP ${resp.statusCode}');
//       }
//
//       final data = json.decode(resp.body);
//       if (data is! List || data.isEmpty) {
//         searchResults.clear();
//         searching.value = false;
//         errorText.value = "Kono result pai nai.";
//         return;
//       }
//
//       final List<PlaceResult> results = [];
//       for (final item in data) {
//         final lat = double.tryParse(item['lat']?.toString() ?? '');
//         final lon = double.tryParse(item['lon']?.toString() ?? '');
//         final disp = item['display_name']?.toString() ?? 'Unknown';
//         if (lat == null || lon == null) continue;
//         results.add(
//           PlaceResult(
//             name: disp,
//             coord: LatLng(lat, lon),
//           ),
//         );
//       }
//
//       if (results.isEmpty) {
//         searchResults.clear();
//         searching.value = false;
//         errorText.value = "Kono result pai nai.";
//         return;
//       }
//
//       // ✅ auto first result e camera + marker move korbo
//       final first = results.first;
//
//       searchResults
//         ..clear()
//         ..addAll(results);
//       searching.value = false;
//       searchedLocation.value = first.coord;
//       center.value = first.coord;
//       zoom.value = 16;
//
//       mapController.move(first.coord, zoom.value);
//
//       // 👉 amar location thakle route build
//       if (myLocation.value != null && searchedLocation.value != null) {
//         await _buildRoute();
//       } else {
//         routePoints.clear();
//       }
//     } catch (e) {
//       searching.value = false;
//       errorText.value = "Search error: $e";
//     }
//   }
//
//   /// ---------- Search result select (tap korle oikhane zoom) ----------
//   Future<void> selectSearchResult(PlaceResult r) async {
//     searchedLocation.value = r.coord;
//     center.value = r.coord;
//     zoom.value = 16;
//
//     mapController.move(r.coord, zoom.value);
//
//     // route rebuild
//     if (myLocation.value != null && searchedLocation.value != null) {
//       await _buildRoute();
//     } else {
//       routePoints.clear();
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
//     zoom.value = 16;
//     mapController.move(myLocation.value!, zoom.value);
//   }
//
//
//   RxInt jobno=20.obs;
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//   // final mapController = MapController();
//   //
//   // final center = const LatLng(23.7808, 90.4000).obs;
//   // final zoom = 14.0.obs;
//   //
//   // final myLocation = Rx<LatLng?>(null);
//   // final searchedLocation = Rx<LatLng?>(null);
//   // final myTrail = <LatLng>[].obs;
//   // final routePoints = <LatLng>[].obs;
//   //
//   // // 🔢 job count ager moto use korte chaile
//   // final jobno = 0.obs;
//
//   // 🆕 job list
//   final jobs = <Job>[].obs;
//
//   // 🆕 currently selected job’s pickup & delivery
//   final selectedPickup = Rx<LatLng?>(null);
//   final selectedDelivery = Rx<LatLng?>(null);
//
//   @override
//   void onInit() {
//     super.onInit();
//     initMyLocationStream();
//
//     // Demo data (porer dike API diye replace korba)
//     jobs.assignAll([
//       Job(
//         title: 'Nafim – Burger & Fries',
//         subtitle: 'Dhanmondi 5/A',
//         pickupLat: 23.7465,
//         pickupLng: 90.3760,
//         deliveryLat: 23.8045,
//         deliveryLng: 90.3667,
//       ),
//       Job(
//         title: 'Rahim – Pizza Place',
//         subtitle: 'Banani 11',
//         pickupLat: 23.7930,
//         pickupLng: 90.4043,
//         deliveryLat: 23.8103,
//         deliveryLng: 90.4125,
//       ),
//     ]);
//
//     jobno.value = jobs.length;
//   }
//
//   // 🆕 job select korar function
//   void selectJob(Job job) {
//     selectedPickup.value = job.pickup;
//     selectedDelivery.value = job.delivery;
//
//     // optional: map camera ke duita point er majhkhane niye jao
//     try {
//       final bounds = LatLngBounds.fromPoints([
//         job.pickup,
//         job.delivery,
//       ]);
//
//       mapController.fitCamera(
//         CameraFit.bounds(
//           bounds: bounds,
//           padding: const EdgeInsets.all(60),
//         ),
//       );
//     } catch (_) {
//       // ignore for now
//     }
//   }
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
// }












import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../../../data/job.dart';
import '../../../data/place_result.dart';

class HomeController extends GetxController {
  /// Map controller (flutter_map)
  final MapController mapController = MapController();

  /// Initial center (Dhaka)
  final Rx<LatLng> center = LatLng(23.7808, 90.2794).obs;
  final RxDouble zoom = 13.0.obs;

  /// ✅ Realtime "Me" location
  final Rxn<LatLng> myLocation = Rxn<LatLng>();
  StreamSubscription<Position>? _positionSub;
  final RxBool followMe = true.obs;

  /// 🔍 Search
  final TextEditingController searchController = TextEditingController();
  final RxBool searching = false.obs;
  final RxnString errorText = RxnString();
  final RxList<PlaceResult> searchResults = <PlaceResult>[].obs;
  final Rxn<LatLng> searchedLocation = Rxn<LatLng>();

  /// ➕ Route points
  final RxList<LatLng> routePoints = <LatLng>[].obs;

  /// ➕ Live movement trail
  final RxList<LatLng> myTrail = <LatLng>[].obs;

  /// Jobs
  final RxInt jobno = 0.obs;
  final RxList<Job> jobs = <Job>[].obs;

  /// Selected job coords
  final Rxn<LatLng> selectedPickup = Rxn<LatLng>();
  final Rxn<LatLng> selectedDelivery = Rxn<LatLng>();

  @override
  void onInit() {
    super.onInit();

    initMyLocationStream();

    // Demo jobs
    jobs.assignAll([
      Job(
        title: 'Nafim – Burger & Fries',
        subtitle: 'Dhanmondi 5/A',
        pickupLat: 23.7465,
        pickupLng: 90.3760,
        deliveryLat: 23.8045,
        deliveryLng: 90.3667,
      ),
      Job(
        title: 'Rahim – Pizza Place',
        subtitle: 'Banani 11',
        pickupLat: 23.7930,
        pickupLng: 90.4043,
        deliveryLat: 23.8103,
        deliveryLng: 90.4125,
      ),
    ]);

    jobno.value = jobs.length;

    // চাইলে open e auto 1st job select korte paro:
    // if (jobs.isNotEmpty) selectJob(jobs.first);
  }

  @override
  void onClose() {
    _positionSub?.cancel();
    searchController.dispose();
    super.onClose();
  }

  /// ---------- LOCATION PERMISSION HELPER ----------
  Future<bool> _ensureLocationPermission() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        errorText.value =
        "Location service off ache.\nPlease GPS on kore abar try korun.";
        return false;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        errorText.value =
        "Location permission deny kora.\nApp setting theke allow korun.";
        return false;
      }

      errorText.value = null;
      return true;
    } on PermissionDefinitionsNotFoundException {
      errorText.value =
      "AndroidManifest.xml e location permissions define kora nai.\n"
          "Add kore dao:\n"
          "<uses-permission android:name=\"android.permission.ACCESS_FINE_LOCATION\" />\n"
          "<uses-permission android:name=\"android.permission.ACCESS_COARSE_LOCATION\" />";
      return false;
    } on LocationServiceDisabledException {
      errorText.value = "Location service disabled.\nGPS on kore abar try korun.";
      return false;
    } catch (e) {
      errorText.value = "Location permission error: $e";
      return false;
    }
  }

  /// ---------- ROUTE BUILD (OSRM) ----------
  Future<void> _buildRoute() async {
    if (myLocation.value == null || searchedLocation.value == null) {
      routePoints.clear();
      return;
    }

    final start = myLocation.value!;
    final dest = searchedLocation.value!;

    try {
      final url = Uri.parse(
        'https://router.project-osrm.org/route/v1/driving'
            '/${start.longitude},${start.latitude};${dest.longitude},${dest.latitude}'
            '?overview=full&geometries=geojson',
      );

      final resp = await http.get(url);

      if (resp.statusCode != 200) {
        throw Exception('OSRM HTTP ${resp.statusCode}');
      }

      final body = json.decode(resp.body);
      if (body['routes'] == null ||
          (body['routes'] as List).isEmpty ||
          body['routes'][0]['geometry'] == null) {
        throw Exception('No route found');
      }

      final geometry = body['routes'][0]['geometry'];
      final coords = geometry['coordinates'] as List;

      final List<LatLng> pts = coords.map<LatLng>((c) {
        final lon = (c[0] as num).toDouble();
        final lat = (c[1] as num).toDouble();
        return LatLng(lat, lon);
      }).toList();

      routePoints
        ..clear()
        ..addAll(pts);
      errorText.value = null;
    } catch (e) {
      errorText.value = "Route build error: $e";
      routePoints
        ..clear()
        ..addAll([start, dest]);
    }
  }

  /// ---------- Realtime location ----------
  Future<void> initMyLocationStream() async {
    final ok = await _ensureLocationPermission();
    if (!ok) return;

    try {
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      final current = LatLng(pos.latitude, pos.longitude);

      myLocation.value = current;
      center.value = current;
      zoom.value = 16;
      myTrail
        ..clear()
        ..add(current);

      mapController.move(current, zoom.value);

      if (searchedLocation.value != null) {
        _buildRoute();
      }

      const settings = LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      );

      _positionSub?.cancel();
      _positionSub =
          Geolocator.getPositionStream(locationSettings: settings).listen(
                (pos) async {
              final curr = LatLng(pos.latitude, pos.longitude);
              myLocation.value = curr;
              myTrail.add(curr);

              if (searchedLocation.value != null) {
                await _buildRoute();
              }

              if (followMe.value) {
                center.value = curr;
                mapController.move(curr, zoom.value);
              }
            },
            onError: (e) {
              errorText.value = "Realtime location stream error: $e";
            },
          );
    } catch (e) {
      errorText.value = "Current location nite problem: $e";
    }
  }

  /// ---------- Search API ----------
  Future<void> searchLocation() async {
    final rawQuery = searchController.text.trim();
    if (rawQuery.isEmpty) return;

    searching.value = true;
    searchResults.clear();
    errorText.value = null;

    try {
      final uri = Uri.https(
        'nominatim.openstreetmap.org',
        '/search',
        <String, String>{
          'q': rawQuery,
          'format': 'json',
          'limit': '5',
        },
      );

      final resp = await http.get(
        uri,
        headers: {
          'User-Agent': 'flutter_map_realtime_search_demo/1.0',
        },
      );

      if (resp.statusCode != 200) {
        throw Exception('HTTP ${resp.statusCode}');
      }

      final data = json.decode(resp.body);
      if (data is! List || data.isEmpty) {
        searchResults.clear();
        searching.value = false;
        errorText.value = "Kono result pai nai.";
        return;
      }

      final List<PlaceResult> results = [];
      for (final item in data) {
        final lat = double.tryParse(item['lat']?.toString() ?? '');
        final lon = double.tryParse(item['lon']?.toString() ?? '');
        final disp = item['display_name']?.toString() ?? 'Unknown';
        if (lat == null || lon == null) continue;
        results.add(
          PlaceResult(
            name: disp,
            coord: LatLng(lat, lon),
          ),
        );
      }

      if (results.isEmpty) {
        searchResults.clear();
        searching.value = false;
        errorText.value = "Kono result pai nai.";
        return;
      }

      final first = results.first;

      searchResults
        ..clear()
        ..addAll(results);
      searching.value = false;
      searchedLocation.value = first.coord;
      center.value = first.coord;
      zoom.value = 16;

      mapController.move(first.coord, zoom.value);

      if (myLocation.value != null && searchedLocation.value != null) {
        await _buildRoute();
      } else {
        routePoints.clear();
      }
    } catch (e) {
      searching.value = false;
      errorText.value = "Search error: $e";
    }
  }

  Future<void> selectSearchResult(PlaceResult r) async {
    searchedLocation.value = r.coord;
    center.value = r.coord;
    zoom.value = 16;

    mapController.move(r.coord, zoom.value);

    if (myLocation.value != null && searchedLocation.value != null) {
      await _buildRoute();
    } else {
      routePoints.clear();
    }
  }

  void toggleFollowMe() {
    followMe.value = !followMe.value;
  }

  void goToMyLocation() {
    if (myLocation.value == null) return;
    center.value = myLocation.value!;
    zoom.value = 16;
    mapController.move(myLocation.value!, zoom.value);
  }

  /// ---------- 🆕 Job select ----------
  void selectJob(Job job) {
    final pick = LatLng(job.pickupLat, job.pickupLng);
    final del = LatLng(job.deliveryLat, job.deliveryLng);

    selectedPickup.value = pick;
    selectedDelivery.value = del;

    print('selectJob() -> pickup=$pick, delivery=$del');

    // ultra simple: just center on pickup
    center.value = pick;
    zoom.value = 16;
    mapController.move(center.value, zoom.value);
  }
}




