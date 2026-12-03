import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../controller/aadhaar_kyc_controller.dart';
import '../theme/app_colors.dart';
import '../widgets/kyc_help_bottom_sheet.dart';
import '../widgets/kyc_stepper.dart';
import 'kyc_success_screen.dart';

/// Standalone screen shown after confirming extracted Aadhaar details.
/// Styled identically to [KycSuccessScreen].
class AadhaarSuccessScreen extends StatelessWidget {
  const AadhaarSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: Column(
          children: [
            KycHeaderWithStepper(activeStep: 1),
            SizedBox(height: 8),
            Expanded(child: AadhaarSuccessBody()),
          ],
        ),
      ),
    );
  }
}

/// Content body for Aadhaar Verification Successful screen,
/// matching the layout and theme of [KycSuccessBody].
class AadhaarSuccessBody extends StatelessWidget {
  const AadhaarSuccessBody({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<AadhaarKycController>()
        ? Get.find<AadhaarKycController>()
        : Get.put(AadhaarKycController());

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        children: [
          // 1. Animated Golden Hero Card matching KycSuccessScreen
          const KycSuccessHeroCard(
            title: 'Aadhaar Verified!',
            subtitle:
                'Your Aadhaar details have been verified and saved securely.',
          ),
          const SizedBox(height: 16),

          // 2. Summary Details Card
          Obx(() {
            final rawName = controller.userName.value.trim();
            final name = rawName.isNotEmpty ? rawName : 'N/A';

            final rawAadhaar = controller.maskedAadhaarDisplay.value.trim();
            final aadhaar = rawAadhaar.isNotEmpty ? rawAadhaar : 'N/A';

            final rawDob = controller.dob.value.trim();
            final dob = rawDob.isNotEmpty ? rawDob : 'N/A';

            final rawAddress = controller.address.value.trim();
            final address = rawAddress.isNotEmpty ? rawAddress : 'N/A';

            return _buildSummaryDetailsCard(
              name: name,
              aadhaar: aadhaar,
              dob: dob,
              address: address,
            );
          }),
          const SizedBox(height: 14),

          // 3. Privacy & Encryption Note
          _buildPrivacyNote(),
          const SizedBox(height: 20),

          // 4. Action Buttons: Continue & Download Verification Receipt
          _buildActionButtons(context, controller),
          const SizedBox(height: 16),

          // 5. Need help? Contact Support
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Need help? ',
                style: GoogleFonts.poppins(
                  textStyle: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 12.5,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => KycHelpBottomSheet.show(context),
                child: Text(
                  'Contact Support',
                  style: GoogleFonts.poppins(
                    textStyle: const TextStyle(
                      color: AppColors.linkText,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildSummaryDetailsCard({
    required String name,
    required String aadhaar,
    required String dob,
    required String address,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildInfoRow(label: 'Resident name', value: name),
          const Divider(color: AppColors.line, height: 18, thickness: 1),
          _buildAadhaarVerifiedRow(aadhaar: aadhaar),
          const Divider(color: AppColors.line, height: 18, thickness: 1),
          _buildInfoRow(label: 'Date of birth', value: dob),
          const Divider(color: AppColors.line, height: 18, thickness: 1),
          _buildInfoRow(label: 'Address', value: address),
        ],
      ),
    );
  }

  Widget _buildInfoRow({required String label, required String value}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            textStyle: const TextStyle(
              color: AppColors.muted,
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            softWrap: true,
            style: GoogleFonts.poppins(
              textStyle: const TextStyle(
                color: AppColors.textDark,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAadhaarVerifiedRow({required String aadhaar}) {
    return Row(
      children: [
        Text(
          'Aadhaar',
          style: GoogleFonts.poppins(
            textStyle: const TextStyle(
              color: AppColors.muted,
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Flexible(
                child: Text(
                  aadhaar,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    textStyle: const TextStyle(
                      color: AppColors.textDark,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.successGreenBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Verified',
                  style: GoogleFonts.poppins(
                    textStyle: const TextStyle(
                      color: AppColors.successGreen,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPrivacyNote() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.shield_outlined,
            color: AppColors.primaryPurple,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Your information is encrypted and stored securely in compliance with data protection regulations.',
              style: GoogleFonts.poppins(
                textStyle: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 11,
                  height: 1.35,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    AadhaarKycController controller,
  ) {
    return Column(
      children: [
        // 1. Primary Button: Continue
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: controller.proceedToPanAfterSuccess,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryButtonBackground,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Continue',
                  style: GoogleFonts.poppins(
                    textStyle: const TextStyle(
                      color: Colors.white,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward_rounded,
                  color: AppColors.accentGold,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),

        // 2. Secondary Button: Download Verification Receipt
        Obx(() {
          final isGenerating = controller.isGeneratingReceiptPdf.value;
          return SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton(
              onPressed: isGenerating
                  ? null
                  : controller.downloadAadhaarReceiptPdf,
              style: OutlinedButton.styleFrom(
                backgroundColor: AppColors.inputFill,
                side: const BorderSide(color: AppColors.line, width: 1.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: isGenerating
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: AppColors.navy,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.file_download_outlined,
                          color: AppColors.navy,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Download Verification Receipt',
                          style: GoogleFonts.poppins(
                            textStyle: const TextStyle(
                              color: AppColors.navy,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          );
        }),
      ],
    );
  }
}
