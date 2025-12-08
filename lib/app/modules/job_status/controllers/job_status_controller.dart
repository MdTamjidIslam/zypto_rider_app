



import 'package:get/get.dart';

class JobReview {
  final String orderId;
  final String customerName;
  final double rating;
  final String comment;
  final String date; // e.g. "Today • 11:35 AM"

  JobReview({
    required this.orderId,
    required this.customerName,
    required this.rating,
    required this.comment,
    required this.date,
  });
}

class JobStatusController extends GetxController {
  /// Total accepted & completed tasks
  RxInt totalAccepted = 132.obs;
  RxInt totalCompleted = 125.obs;

  /// Previous job reviews
  RxList<JobReview> reviews = <JobReview>[].obs;

  double get completionRate {
    if (totalAccepted.value == 0) return 0;
    return (totalCompleted.value / totalAccepted.value) * 100;
  }

  @override
  void onInit() {
    super.onInit();

    // TODO: ekhane real API call diye data load korba
    // loadJobStatusFromServer();

    // dummy data
    reviews.assignAll([
      JobReview(
        orderId: 'FD-2025-1045',
        customerName: 'Rahim Uddin',
        rating: 4.8,
        comment: 'Fast delivery, very polite rider. Thank you!',
        date: 'Today • 11:35 AM',
      ),
      JobReview(
        orderId: 'FD-2025-1039',
        customerName: 'Anika Chowdhury',
        rating: 5.0,
        comment: 'Food arrived hot and on time. Great service!',
        date: 'Yesterday • 8:20 PM',
      ),
      JobReview(
        orderId: 'FD-2025-1021',
        customerName: 'Sajid Hasan',
        rating: 4.2,
        comment: 'Slight delay due to traffic but rider was very kind.',
        date: '2 days ago • 6:05 PM',
      ),
    ]);
  }

  Future<void> refreshStatus() async {
    // TODO: server theke latest stats + reviews ene update korba
    // example:
    // final data = await apiGetJobStatus();
    // totalAccepted.value = data.accepted;
    // totalCompleted.value = data.completed;
    // reviews.assignAll(data.reviews);
  }
}
