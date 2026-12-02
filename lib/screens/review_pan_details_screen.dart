import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

import '../theme/app_colors.dart';
import '../controller/pan_kyc_controller.dart';
import '../controller/kyc_flow_controller.dart';
import '../widgets/kyc_stepper.dart';

/// Screen 4: "Review PAN details" (Reference Image 4)
class ReviewPanDetailsScreen extends StatelessWidget {
  const ReviewPanDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: Column(
          children: const [
            KycHeaderWithStepper(activeStep: 2),
            SizedBox(height: 12),
            Expanded(child: ReviewPanDetailsBody()),
          ],
        ),
      ),
    );
  }
}

/// Content body of "Review PAN details" (used within sticky-header KYC flow)
class ReviewPanDetailsBody extends StatelessWidget {
  const ReviewPanDetailsBody({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<PanKycController>()
        ? Get.find<PanKycController>()
        : Get.put(PanKycController());

    if ((controller.panNumber.value.trim().isEmpty ||
            controller.nameAsPerPan.value.trim().isEmpty) &&
        !controller.isFetchingPanDetails.value &&
        !controller.hasAttemptedSavedPanFetch.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.fetchSavedPanDetailsIfEmpty();
      });
    }

    return Column(
      children: [
        // Scrollable Content
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Main Heading
                Text(
                  'Review PAN details',
                  style: GoogleFonts.poppins(
                    textStyle: TextStyle(
                      color: AppColors.textDark,
                      fontSize: 21,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.4,
                    ),
                  ),
                ),
                const SizedBox(height: 5),

                // Subtitle
                Text(
                  'Read from your PAN card. Edit anything that looks off.',
                  style: GoogleFonts.poppins(
                    textStyle: TextStyle(
                      color: AppColors.textDarkSecondary,
                      fontSize: 13,
                      height: 1.35,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Golden Amber PAN Card Display
                _buildGoldenPanCard(controller),
                const SizedBox(height: 14),

                // Extracted Details White Card
                _buildExtractedDetailsCard(controller),
                const SizedBox(height: 14),

                // Match Notice Box: "Name on PAN matches your Aadhaar..."
                _buildMatchNoticeBox(),
              ],
            ),
          ),
        ),

        // Bottom Actions: "Edit" & "Confirm & submit ->"
        _buildBottomSection(controller),
      ],
    );
  }

  /// Golden Amber PAN Card with orbit curves, PAN number, and "Format valid" badge
  Widget _buildGoldenPanCard(PanKycController controller) {
    return Container(
      width: double.infinity,
      height: 130,
      decoration: BoxDecoration(
        color: AppColors.accentGold,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentGold.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Background orbit ring painter
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: const CustomPaint(painter: _PanCardOrbitPainter()),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Permanent Account Number',
                  style: GoogleFonts.poppins(
                    textStyle: TextStyle(
                      color: AppColors.navy,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                Obx(() {
                  final pan = controller.panNumber.value.trim();
                  return Text(
                    pan.isNotEmpty ? pan : 'N/A',
                    style: GoogleFonts.poppins(
                      textStyle: const TextStyle(
                        color: AppColors.navy,
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 2.0,
                      ),
                    ),
                  );
                }),

                // "Format valid" pill badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3.5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.navy,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_rounded,
                        color: AppColors.accentGold,
                        size: 13,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Format valid',
                        style: GoogleFonts.poppins(
                          textStyle: TextStyle(
                            color: AppColors.accentGold,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Extracted Details Card (Name on PAN, Father's name, Date of birth)
  Widget _buildExtractedDetailsCard(PanKycController controller) {
    return Obx(
      () => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.dashboardCardBorder, width: 1.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            // 1: Name on PAN
            _buildDetailRow(
              icon: Icons.person_outline_rounded,
              label: 'Name on PAN',
              value: controller.nameAsPerPan.value.trim().isNotEmpty
                  ? controller.nameAsPerPan.value.trim()
                  : 'N/A',
            ),
            const Divider(color: AppColors.line, height: 14, thickness: 1),

            // 2: Father's name
            _buildDetailRow(
              icon: Icons.person_outline_rounded,
              label: 'Father\'s name',
              value: controller.fathersName.value.trim().isNotEmpty
                  ? controller.fathersName.value.trim()
                  : 'N/A',
            ),
            const Divider(color: AppColors.line, height: 14, thickness: 1),

            // 3: Date of birth
            _buildDetailRow(
              icon: Icons.calendar_today_rounded,
              label: 'Date of birth',
              value: controller.dob.value.trim().isNotEmpty
                  ? controller.dob.value.trim()
                  : 'N/A',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Soft purple icon square
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.indigoTint,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Icon(icon, color: AppColors.primaryPurple, size: 16),
            ),
          ),
          const SizedBox(width: 12),

          // Label & Value
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    textStyle: const TextStyle(
                      color: AppColors.textDarkSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    textStyle: const TextStyle(
                      color: AppColors.textDark,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Match notice container
  Widget _buildMatchNoticeBox() {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: AppColors.indigoTint,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.shield_outlined, color: AppColors.primaryPurple, size: 18),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Name on PAN matches your Aadhaar. You\'re good to go.',
              style: GoogleFonts.poppins(
                textStyle: TextStyle(
                  color: AppColors.navy,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Bottom Cancel & Confirm & submit buttons
  Widget _buildBottomSection(PanKycController controller) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
      child: Row(
        children: [
          // Cancel Button
          GestureDetector(
            onTap: () {
              if (Get.isRegistered<KycFlowController>()) {
                Get.find<KycFlowController>().setStep(KycSubStep.panUpload);
              } else {
                Get.back();
              }
            },
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.line, width: 1.2),
              ),
              child: Center(
                child: Text(
                  'Cancel',
                  style: GoogleFonts.poppins(
                    textStyle: TextStyle(
                      color: AppColors.textDark,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),

          // Confirm & submit Button
          Expanded(
            child: SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: controller.submitPanDetails,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryButtonBackground,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Confirm & submit',
                      style: GoogleFonts.poppins(
                        textStyle: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: AppColors.accentGold,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom painter for tilted elliptical cosmic orbit loop on PAN card matching Figma
class _PanCardOrbitPainter extends CustomPainter {
  const _PanCardOrbitPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width - 50, size.height * 0.44);
    canvas.rotate(-23 * math.pi / 180);

    final paint = Paint()
      ..color = AppColors.navy.withValues(alpha: 0.24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25;

    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 170, height: 68),
      paint,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
