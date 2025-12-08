

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';


import '../controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  List<Marker> _buildMarkers() {
    final markers = <Marker>[];

    // ✅ realtime "me" marker
    if (controller.myLocation.value != null) {
      markers.add(
        Marker(
          width: 36,
          height: 36,
          point: controller.myLocation.value!,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.9),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: const Icon(
              Icons.person_pin_circle,
              size: 50,
              color: Colors.white,
            ),
          ),
        ),
      );
    }

    // 🔍 searched location marker
    if (controller.searchedLocation.value != null) {
      markers.add(
        Marker(
          width: 40,
          height: 40,
          point: controller.searchedLocation.value!,
          child: const Icon(
            Icons.location_on,
            color: Colors.red,
            size: 32,
          ),
        ),
      );
    }

    // 🟠 selected pickup marker (restaurant)
    if (controller.selectedPickup.value != null) {
      print('Drawing pickup marker at ${controller.selectedPickup.value}');
      markers.add(
        Marker(
          width: 40,
          height: 40,
          point: controller.selectedPickup.value!,
          child: const Icon(
            Icons.store_sharp,
            color: Colors.red,
            size: 50,
          ),
        ),
      );
    }

    // 🔵 selected delivery marker (customer)
    if (controller.selectedDelivery.value != null) {
      print('Drawing delivery marker at ${controller.selectedDelivery.value}');
      markers.add(
        Marker(
          width: 40,
          height: 40,
          point: controller.selectedDelivery.value!,
          child: const Icon(
            Icons.location_history,
            color: Colors.indigo,
            size: 50,
          ),
        ),
      );
    }

    return markers;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      drawer: Drawer(
        // Add a ListView to the drawer. This ensures the user can scroll
        // through the options in the drawer if there isn't enough vertical
        // space to fit everything.
        child: ListView(
          // Important: Remove any padding from the ListView.
          padding: EdgeInsets.zero,
          children: [

            SizedBox(height: 20,),
            // const DrawerHeader(
            //   decoration: BoxDecoration(color: Colors.blue),
            //   child: Text('Drawer Header'),
            // ),
            ListTile(
              leading: Icon(Icons.account_circle_outlined),
              title: const Text('profile'),
              onTap: () {

                Get.toNamed('/rider-profile');
                // Update the state of the app.
                // ...
              },
            ),
            ListTile(
              leading: Icon(Icons.fingerprint),
              title: const Text('verify'),
              onTap: () {

                Get.toNamed('/rider-verification');

                // Update the state of the app.
                // ...
              },
            ),
            ListTile(
              leading: Icon(Icons.bar_chart_sharp),
              title: const Text('Job Status'),
              onTap: () {

                Get.toNamed('/job-status');
                // Update the state of the app.
                // ...
              },
            ),
            ListTile(
              leading: Icon(Icons.wallet),
              title: const Text('Earning'),
              onTap: () {


                Get.toNamed('/rider-earning');
                // Update the state of the app.
                // ...
              },
            ),

            ListTile(
              leading: Icon(Icons.monitor_heart_outlined),
              title: const Text('Job Health'),
              onTap: () {

                Get.toNamed('/job-health');
                // Update the state of the app.
                // ...
              },
            ),



          ],
        ),
      ),

      body: Stack(
        children: [
          /// ================= MAP =================
          Obx(
                () {
              final markers = _buildMarkers();

              return FlutterMap(
                mapController: controller.mapController,
                options: MapOptions(
                  // Obx e center/zoom use korchi
                  initialCenter: controller.center.value,
                  initialZoom: controller.zoom.value,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.realtime_location',
                  ),

                  if (controller.myTrail.length > 1)
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: controller.myTrail.toList(),
                          strokeWidth: 3,
                          color: Colors.green.withOpacity(0.7),
                        ),
                      ],
                    ),

                  if (controller.routePoints.isNotEmpty)
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: controller.routePoints.toList(),
                          strokeWidth: 4,
                          color: Colors.blue,
                        ),
                      ],
                    ),

                  MarkerLayer(
                    markers: markers,
                  ),
                ],
              );
            },
          ),

          /// --- Small debug text (upore chhoto overlay) ---
          Positioned(
            top: 40,
            left: 16,
            right: 16,
            child: Obx(
                  () {
                final p = controller.selectedPickup.value;
                final d = controller.selectedDelivery.value;
                return Text(
                  'Pickup: ${p?.latitude.toStringAsFixed(4) ?? '-'}, '
                      '${p?.longitude.toStringAsFixed(4) ?? '-'} | '
                      'Delivery: ${d?.latitude.toStringAsFixed(4) ?? '-'}, '
                      '${d?.longitude.toStringAsFixed(4) ?? '-'}',
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 12,
                    backgroundColor: Colors.white70,
                  ),
                );
              },
            ),
          ),

          /// =============== ERROR BANNER ===============
          Obx(
                () => controller.errorText.value != null
                ? Positioned(
              left: 10,
              right: 10,
              bottom: 16,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  controller.errorText.value!,
                  style:
                  const TextStyle(color: Colors.white, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ),
            )
                : const SizedBox.shrink(),
          ),

          /// =============== JOB LIST SHEET ===============
          DraggableScrollableSheet(
            initialChildSize: 0.3,
            minChildSize: 0.15,
            maxChildSize: 0.95,
            builder: (context, scrollController) {
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(18),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 18,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: Obx(
                      () => ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.all(12),
                    itemCount: controller.jobs.length,
                    itemBuilder: (BuildContext context, int index) {
                      final job = controller.jobs[index];

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          onTap: () {
                            print('Job tapped: ${job.title}');
                            controller.selectJob(job);
                          },
                          title: Text(
                            job.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(job.subtitle),
                              const SizedBox(height: 4),
                              Text(
                                'Pickup: ${job.pickupLat.toStringAsFixed(5)}, ${job.pickupLng.toStringAsFixed(5)}',
                                style: const TextStyle(fontSize: 11),
                              ),
                              Text(
                                'Delivery: ${job.deliveryLat.toStringAsFixed(5)}, ${job.deliveryLng.toStringAsFixed(5)}',
                                style: const TextStyle(fontSize: 11),
                              ),
                            ],
                          ),
                          trailing:  ElevatedButton(onPressed: () {

                            // Get.toNamed('/job-detail');

                            Get.toNamed(
                              '/job-detail',
                              arguments: controller.jobs[index], // Job instance
                            );

                          },
                          child: Icon(Icons.chevron_right)),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ],
      ),




      floatingActionButton: Builder(
        builder: (context) {
          return FloatingActionButton(
            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
            tooltip: 'Open menu',
            child: const Icon(Icons.menu),
          );
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.startTop,
    );
  }
}





