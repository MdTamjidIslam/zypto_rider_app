import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../../../components/info_tile.dart';
import '../../../components/section_header.dart';
import '../../../components/star_card.dart';
import '../controllers/rider_profile_controller.dart';

class RiderProfileView extends GetView<RiderProfileController> {
  const RiderProfileView({super.key});


  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF22C55E); // rider app er moto green

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
        title: const Text(
          "My Profile",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// -------- TOP CARD : AVATAR + NAME + ONLINE SWITCH ----------
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // avatar
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: primary.withOpacity(0.1),
                    ),
                    child: const Icon(
                      Icons.delivery_dining_rounded,
                      size: 34,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(width: 16),
                  // name + phone + rating
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Md. Naimul Islam", // TODO: dynamic data
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          "+880 1XXX-XXXXXX", // TODO: dynamic data
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: const [
                            Icon(Icons.star_rounded,
                                size: 18, color: Colors.amber),
                            SizedBox(width: 4),
                            Text(
                              "4.8",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            SizedBox(width: 4),
                            Text(
                              "• 324 deliveries",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // online switch
                  const SizedBox(height: 4),


                  // Switch.adaptive(
                  //   value: true, // TODO: bind with state
                  //   activeColor: Colors.white,
                  //   activeTrackColor: primary,
                  //   onChanged: (v) {
                  //
                  //
                  //     // TODO: handle online/offline toggle
                  //   },
                  // ),


                  Obx(
                        () => Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          controller.isOnline.value ? "Online" : "Offline",
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Switch.adaptive(
                          value: controller.isOnline.value,
                          activeColor: Colors.white,
                          activeTrackColor: primary,
                          onChanged: (v) {
                            controller.toggleOnline(v);
                          },
                        ),
                      ],
                    ),
                  ),


                  const SizedBox(height: 16)
                ],
              ),
            ),

            const SizedBox(height: 16),

            /// -------- STATS ROW : TODAY ----------
            Row(
              children: [
                StatCard(
                  title: "Today Orders",
                  value: "12",
                  icon: Icons.receipt_long_rounded,
                  color: primary,
                ),
                const SizedBox(width: 12),
                StatCard(
                  title: "Today Earnings",
                  value: "৳ 1,250",
                  icon: Icons.payments_rounded,
                  color: Colors.orange,
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                StatCard(
                  title: "Total Withdraw",
                  value: "৳ 1,000",
                  icon: Icons.payments_rounded,
                  color: Colors.green,
                ),
                const SizedBox(width: 12),
                StatCard(
                  title: "Acceptance",
                  value: "92%",
                  icon: Icons.check_circle_rounded,
                  color: Colors.purple,
                ),
              ],
            ),

            const SizedBox(height: 24),

            /// -------- INFO SECTION ----------
            SectionHeader(title: "Personal info"),
            const SizedBox(height: 8),
            InfoTile(
              icon: Icons.phone_rounded,
              title: "Phone number",
              value: "+880 1XXX-XXXXXX",
              onTap: () {},
            ),
            InfoTile(
              icon: Icons.email_rounded,
              title: "Email",
              value: "rider@example.com",
              onTap: () {},
            ),
            InfoTile(
              icon: Icons.motorcycle_rounded,
              title: "Vehicle",
              value: "Bike • DHA-12-3456",
              onTap: () {},
            ),

            const SizedBox(height: 24),

            /// -------- ACCOUNT SECTION ----------
            SectionHeader(title: "Account"),
            const SizedBox(height: 8),
            InfoTile(
              icon: Icons.account_balance_wallet_rounded,
              title: "Payout method",
              value: "bKash • **** 1234",
              onTap: () {},
            ),
            InfoTile(
              icon: Icons.lock_rounded,
              title: "Change password",
              value: "",
              onTap: () {},
            ),
            InfoTile(
              icon: Icons.language_rounded,
              title: "App language",
              value: "English",
              onTap: () {},
            ),

            const SizedBox(height: 32),

            /// -------- LOGOUT BUTTON ----------
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // TODO: logout action
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "Logout",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

}
