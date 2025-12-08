



import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

enum VerificationStatus { notSubmitted, pending, verified, rejected }

class RiderVerificationController extends GetxController {
  /// Text controllers (form fields)
  final nidNumberController = TextEditingController();
  final fullNameController = TextEditingController();
  final addressController = TextEditingController();
  final cityController = TextEditingController();
  final districtController = TextEditingController();

  /// Status (default: not submitted)
  Rx<VerificationStatus> status = VerificationStatus.notSubmitted.obs;


  final ImagePicker _picker = ImagePicker();

  /// NID photos (front & back)
  Rxn<XFile> nidFront = Rxn<XFile>();
  Rxn<XFile> nidBack = Rxn<XFile>();

  // ...

  Future<void> pickNidFront() async {
    final picked = await _picker.pickImage(
      source: ImageSource.camera,   // চাইলে camera ও দিতে পারো
      imageQuality: 80,
    );
    if (picked != null) {
      nidFront.value = picked;
    }
  }

  Future<void> pickNidBack() async {
    final picked = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
    );
    if (picked != null) {
      nidBack.value = picked;
    }
  }

  /// Example: initial dummy data (later tumi API theke load korba)
  @override
  void onInit() {
    super.onInit();
    // TODO: API diye rider er saved data load korte paro
    // nidNumberController.text = fetched.nidNumber;
    // fullNameController.text  = fetched.fullName;
    // addressController.text   = fetched.address;
    // status.value             = fetched.status;
  }

  bool get isEditable =>
      status.value == VerificationStatus.notSubmitted ||
          status.value == VerificationStatus.rejected;

  String get statusText {
    switch (status.value) {
      case VerificationStatus.notSubmitted:
        return 'Not submitted';
      case VerificationStatus.pending:
        return 'Pending review';
      case VerificationStatus.verified:
        return 'Verified';
      case VerificationStatus.rejected:
        return 'Rejected';
    }
  }

  Color get statusColor {
    switch (status.value) {
      case VerificationStatus.pending:
        return Colors.orange;
      case VerificationStatus.verified:
        return Colors.green;
      case VerificationStatus.rejected:
        return Colors.red;
      case VerificationStatus.notSubmitted:
      default:
        return Colors.grey;
    }
  }

  /// User taps "Submit for verification"
  Future<void> submitForVerification() async {
    if (nidNumberController.text.trim().isEmpty ||
        fullNameController.text.trim().isEmpty ||
        addressController.text.trim().isEmpty) {
      Get.snackbar(
        'Missing info',
        'Please fill NID number, full name and address.',
      );
      return;
    }

    // locally status change
    status.value = VerificationStatus.pending;

    // TODO: ekhane API call korba:
    // await apiSubmitKyc({
    //   "nid_number": nidNumberController.text.trim(),
    //   "full_name": fullNameController.text.trim(),
    //   "address": addressController.text.trim(),
    //   "city": cityController.text.trim(),
    //   "district": districtController.text.trim(),
    //   "nid_front": ...,
    //   "nid_back": ...,
    // });

    Get.snackbar(
      'Submitted',
      'Your information has been sent for verification.',
    );
  }

  /// Company jodi backend theke status update kore, tumi ekta API diye reload korte paro
  Future<void> refreshStatusFromServer() async {
    // TODO: API theke latest status ene set korte paro
    // e.g. status.value = VerificationStatus.verified;
  }

  @override
  void onClose() {
    nidNumberController.dispose();
    fullNameController.dispose();
    addressController.dispose();
    cityController.dispose();
    districtController.dispose();
    super.onClose();
  }
}
