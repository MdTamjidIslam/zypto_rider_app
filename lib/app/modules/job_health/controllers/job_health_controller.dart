




import 'package:get/get.dart';

enum RiderTier { bronze, silver, gold, platinum }
enum RiskLevel { safe, warning, high }

class JobHealthController extends GetxController {
  /// current tier
  Rx<RiderTier> currentTier = RiderTier.silver.obs;

  /// account risk level
  Rx<RiskLevel> riskLevel = RiskLevel.safe.obs;

  /// star-wise review counts
  RxInt oneStarCount = 3.obs;
  RxInt twoStarCount = 7.obs;
  RxInt threeStarCount = 21.obs;
  RxInt fourStarCount = 56.obs;
  RxInt fiveStarCount = 142.obs;

  /// extra info jodi dekhate chao
  RxInt totalOrders = 260.obs;
  RxInt cancellations = 5.obs;
  RxInt complaints = 2.obs;

  int get totalRatings =>
      oneStarCount.value +
          twoStarCount.value +
          threeStarCount.value +
          fourStarCount.value +
          fiveStarCount.value;

  double starPercentage(int count) {
    if (totalRatings == 0) return 0;
    return (count / totalRatings) * 100;
  }

  String get tierText {
    switch (currentTier.value) {
      case RiderTier.bronze:
        return 'Bronze';
      case RiderTier.silver:
        return 'Silver';
      case RiderTier.gold:
        return 'Gold';
      case RiderTier.platinum:
        return 'Platinum';
    }
  }

  String get riskText {
    switch (riskLevel.value) {
      case RiskLevel.safe:
        return 'Safe';
      case RiskLevel.warning:
        return 'At risk';
      case RiskLevel.high:
        return 'High risk';
    }
  }

  String get riskDescription {
    switch (riskLevel.value) {
      case RiskLevel.safe:
        return 'Your account is in good standing. Keep providing great service.';
      case RiskLevel.warning:
        return 'Some issues detected (low ratings / cancellations). Improve performance to avoid penalties.';
      case RiskLevel.high:
        return 'Your account is close to suspension. Contact support and improve your service immediately.';
    }
  }

  /// Tier er progress (UI progress bar er jonno)
  double get tierProgress {
    switch (currentTier.value) {
      case RiderTier.bronze:
        return 0.25;
      case RiderTier.silver:
        return 0.5;
      case RiderTier.gold:
        return 0.75;
      case RiderTier.platinum:
        return 1.0;
    }
  }

  /// example: server theke data reload
  Future<void> refreshHealth() async {
    // TODO: ekhane API hit diye latest data ene update korba
    // final data = await apiGetJobHealth();
    // currentTier.value = data.tier;
    // riskLevel.value = data.risk;
    // oneStarCount.value = data.oneStar;
    // ...
  }
}
