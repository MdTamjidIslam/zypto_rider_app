




import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/rider_verification_controller.dart';



class RiderVerificationView extends GetView<RiderVerificationController> {
  const RiderVerificationView({super.key});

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
          'ID Verification',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          IconButton(
            onPressed: () {
              controller.refreshStatusFromServer();
            },
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh status',
          ),
        ],
      ),
      body: Obx(
            () => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              /// ---------- STATUS CARD ----------
              Container(
                width: double.infinity,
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
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: primary.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.verified_user_rounded,
                        size: 26,
                        color: primary,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Verification status',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            controller.statusText,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _statusHint(controller.status.value),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: controller.statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: controller.statusColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            controller.statusText,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: controller.statusColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              /// ---------- INFO BANNER ----------
              Container(
                width: double.infinity,
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: const [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 20,
                      color: Color(0xFF92400E),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Please provide your NID details as shown on your card. '
                            'Our team will manually review and verify your identity.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF92400E),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              /// ---------- FORM ----------
              _SectionTitle('NID information'),
              const SizedBox(height: 8),
              _AppTextField(
                label: 'NID number',
                hint: 'Enter your NID number',
                controller: controller.nidNumberController,
                enabled: controller.isEditable,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              _AppTextField(
                label: 'Full name (as per NID)',
                hint: 'Enter your full name',
                controller: controller.fullNameController,
                enabled: controller.isEditable,
              ),

              const SizedBox(height: 20),

              _SectionTitle('Address'),
              const SizedBox(height: 8),
              _AppTextField(
                label: 'Full address',
                hint: 'House / Road / Area',
                controller: controller.addressController,
                enabled: controller.isEditable,
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _AppTextField(
                      label: 'City',
                      hint: 'e.g. Dhaka',
                      controller: controller.cityController,
                      enabled: controller.isEditable,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _AppTextField(
                      label: 'District',
                      hint: 'e.g. Dhaka',
                      controller: controller.districtController,
                      enabled: controller.isEditable,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              _SectionTitle('NID photos'),
              const SizedBox(height: 8),

              Row(
                children: [
                  Expanded(
                    child: _UploadBox(
                      label: 'NID front',
                      enabled: controller.isEditable,
                      onTap: controller.isEditable
                          ? () {
                        controller.pickNidFront();
                      }
                          : null,
                      filePath: controller.nidFront.value?.path,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _UploadBox(
                      label: 'NID back',
                      enabled: controller.isEditable,
                      onTap: controller.isEditable
                          ? () {
                        controller.pickNidBack();
                      }
                          : null,
                      filePath: controller.nidBack.value?.path,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              /// ---------- SUBMIT BUTTON ----------
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: controller.isEditable
                      ? () {
                    controller.submitForVerification();
                  }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    disabledBackgroundColor: Colors.grey[300],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    controller.status.value == VerificationStatus.notSubmitted ||
                        controller.status.value ==
                            VerificationStatus.rejected
                        ? 'Submit for verification'
                        : 'Awaiting review',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),
              if (!controller.isEditable)
                const Text(
                  'You can\'t edit details while verification is pending or completed.',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                  textAlign: TextAlign.center,
                ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  String _statusHint(VerificationStatus status) {
    switch (status) {
      case VerificationStatus.notSubmitted:
        return 'Please submit your NID details for verification.';
      case VerificationStatus.pending:
        return 'Your information is under review. This may take some time.';
      case VerificationStatus.verified:
        return 'Your identity has been verified successfully.';
      case VerificationStatus.rejected:
        return 'Your previous submission was rejected. Please correct and resubmit.';
    }
  }
}

/// ---------- UI Helpers ----------

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
    );
  }
}

class _AppTextField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final bool enabled;
  final int maxLines;
  final TextInputType? keyboardType;

  const _AppTextField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    required this.enabled,
    this.maxLines = 1,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          enabled: enabled,
          maxLines: maxLines,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 13, color: Colors.grey),
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Colors.grey[300]!,
              ),
            ),
          ),
        ),
      ],
    );
  }
}







class _UploadBox extends StatelessWidget {
  final String label;
  final bool enabled;
  final VoidCallback? onTap;
  final String? filePath; // <<=== new

  const _UploadBox({
    super.key,
    required this.label,
    required this.enabled,
    this.onTap,
    this.filePath,
  });

  @override
  Widget build(BuildContext context) {
    final hasImage = filePath != null && filePath!.isNotEmpty;

    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: enabled ? Colors.white : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: enabled ? const Color(0xFFD1D5DB) : const Color(0xFFE5E7EB),
          ),
          boxShadow: enabled
              ? [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ]
              : [],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hasImage) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.file(
                  File(filePath!),
                  height: 70,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 8),
            ] else ...[
              Icon(
                Icons.upload_file_rounded,
                size: 24,
                color: enabled ? Colors.grey[800] : Colors.grey[500],
              ),
              const SizedBox(height: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: enabled ? Colors.black87 : Colors.grey,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              hasImage ? 'Selected' : 'Tap to upload',
              style: TextStyle(
                fontSize: 11,
                color: enabled ? Colors.grey[600] : Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

