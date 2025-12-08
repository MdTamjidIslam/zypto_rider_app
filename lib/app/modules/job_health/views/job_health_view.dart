





import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/job_health_controller.dart';



class JobHealthView extends GetView<JobHealthController> {
  const JobHealthView({super.key});

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF22C55E);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
        title: const Text(
          'Job health',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          IconButton(
            onPressed: () {
              controller.refreshHealth();
            },
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Obx(
            () => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              /// ---------- TIER CARD ----------
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    _TierBadge(tier: controller.currentTier.value),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Account tier',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            controller.tierText,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: controller.tierProgress,
                              minHeight: 6,
                              backgroundColor: const Color(0xFFE5E7EB),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _tierHint(controller.currentTier.value),
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              /// ---------- RISK CARD ----------
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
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
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: _riskColor(controller.riskLevel.value)
                            .withOpacity(0.12),
                      ),
                      child: Icon(
                        _riskIcon(controller.riskLevel.value),
                        size: 24,
                        color: _riskColor(controller.riskLevel.value),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Account risk',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            controller.riskText,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color:
                              _riskColor(controller.riskLevel.value),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            controller.riskDescription,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              /// ---------- SUMMARY ROW (orders / cancellations) ----------
              Row(
                children: [
                  Expanded(
                    child: _SmallStatCard(
                      label: 'Total orders',
                      value: controller.totalOrders.value.toString(),
                      icon: Icons.shopping_bag_rounded,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SmallStatCard(
                      label: 'Cancellations',
                      value: controller.cancellations.value.toString(),
                      icon: Icons.cancel_rounded,
                      color: Colors.redAccent,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SmallStatCard(
                      label: 'Complaints',
                      value: controller.complaints.value.toString(),
                      icon: Icons.report_problem_rounded,
                      color: Colors.orange,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              /// ---------- STAR DISTRIBUTION ----------
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Rating distribution',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[900],
                  ),
                ),
              ),
              const SizedBox(height: 8),

              if (controller.totalRatings == 0)
                Container(
                  width: double.infinity,
                  padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'No ratings yet. Once customers rate you, the distribution will appear here.',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                _StarRow(
                  star: 5,
                  count: controller.fiveStarCount.value,
                  percentage: controller
                      .starPercentage(controller.fiveStarCount.value),
                ),
                _StarRow(
                  star: 4,
                  count: controller.fourStarCount.value,
                  percentage: controller
                      .starPercentage(controller.fourStarCount.value),
                ),
                _StarRow(
                  star: 3,
                  count: controller.threeStarCount.value,
                  percentage: controller
                      .starPercentage(controller.threeStarCount.value),
                ),
                _StarRow(
                  star: 2,
                  count: controller.twoStarCount.value,
                  percentage: controller
                      .starPercentage(controller.twoStarCount.value),
                ),
                _StarRow(
                  star: 1,
                  count: controller.oneStarCount.value,
                  percentage: controller
                      .starPercentage(controller.oneStarCount.value),
                ),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'Total ratings: ${controller.totalRatings}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  String _tierHint(RiderTier tier) {
    switch (tier) {
      case RiderTier.bronze:
        return 'Complete more orders with good ratings to reach Silver tier.';
      case RiderTier.silver:
        return 'Keep up the good work to reach Gold tier.';
      case RiderTier.gold:
        return 'You are close to Platinum. Maintain high ratings and low cancellations.';
      case RiderTier.platinum:
        return 'Top level rider. Keep your excellent performance!';
    }
  }

  static Color _riskColor(RiskLevel level) {
    switch (level) {
      case RiskLevel.safe:
        return const Color(0xFF16A34A); // green
      case RiskLevel.warning:
        return const Color(0xFFF97316); // orange
      case RiskLevel.high:
        return const Color(0xFFDC2626); // red
    }
  }

  static IconData _riskIcon(RiskLevel level) {
    switch (level) {
      case RiskLevel.safe:
        return Icons.verified_rounded;
      case RiskLevel.warning:
        return Icons.warning_amber_rounded;
      case RiskLevel.high:
        return Icons.dangerous_rounded;
    }
  }
}

/// ---------- TIER BADGE WIDGET ----------

class _TierBadge extends StatelessWidget {
  final RiderTier tier;

  const _TierBadge({required this.tier});

  @override
  Widget build(BuildContext context) {
    final data = _tierStyle(tier);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: data.colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: data.colors.last.withOpacity(0.4),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(
        data.icon,
        size: 28,
        color: Colors.white,
      ),
    );
  }

  _TierStyle _tierStyle(RiderTier tier) {
    switch (tier) {
      case RiderTier.bronze:
        return _TierStyle(
          colors: const [Color(0xFFB45309), Color(0xFFF59E0B)],
          icon: Icons.military_tech_rounded,
        );
      case RiderTier.silver:
        return _TierStyle(
          colors: const [Color(0xFF6B7280), Color(0xFF9CA3AF)],
          icon: Icons.military_tech_rounded,
        );
      case RiderTier.gold:
        return _TierStyle(
          colors: const [Color(0xFFEAB308), Color(0xFFFACC15)],
          icon: Icons.workspace_premium_rounded,
        );
      case RiderTier.platinum:
        return _TierStyle(
          colors: const [Color(0xFF22C55E), Color(0xFF4ADE80)],
          icon: Icons.workspace_premium_rounded,
        );
    }
  }
}

class _TierStyle {
  final List<Color> colors;
  final IconData icon;

  _TierStyle({required this.colors, required this.icon});
}

/// ---------- SMALL STAT CARD ----------

class _SmallStatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _SmallStatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
      const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: const Color(0xFFE5E7EB),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: 18,
              color: color,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// ---------- STAR ROW (DISTRIBUTION) ----------

class _StarRow extends StatelessWidget {
  final int star;
  final int count;
  final double percentage;

  const _StarRow({
    required this.star,
    required this.count,
    required this.percentage,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
      const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 60,
            child: Row(
              children: [
                Text(
                  '$star',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 2),
                const Icon(
                  Icons.star_rounded,
                  size: 14,
                  color: Colors.amber,
                ),
              ],
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: (percentage / 100).clamp(0.0, 1.0),
                minHeight: 6,
                backgroundColor: const Color(0xFFE5E7EB),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFF22C55E),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 60,
            child: Text(
              'x$count',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
