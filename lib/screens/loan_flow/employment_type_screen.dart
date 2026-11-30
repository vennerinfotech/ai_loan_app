import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

import 'package:get/get.dart';

import '../../controller/apply_loan_controller.dart';
import 'apply_loan_flow_screen.dart';

/// Screen 3 of Apply Loan Flow: "Employment type" (Step 3 of 4)
class EmploymentTypeScreen extends StatelessWidget {
  const EmploymentTypeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ApplyLoanFlowScreen(initialStep: 3);
  }
}

/// Content body of "Employment type" (used within sticky-header Loan Flow)
class EmploymentTypeBody extends StatelessWidget {
  const EmploymentTypeBody({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ApplyLoanController>();

    return Column(
      children: [
        // Scrollable Content
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Heading & Subtitle
                Text(
                  'How do you earn?',
                  style: GoogleFonts.poppins(
                    textStyle: TextStyle(
                      color: AppColors.textDark,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'This decides which documents we\'ll ask for.',
                  style: GoogleFonts.poppins(
                    textStyle: TextStyle(
                      color: AppColors.muted,
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // 4 Employment Options Cards
                _buildEmploymentCardsList(controller),
                const SizedBox(height: 16),

                // Co-applicant Tip / Hint Card
                _buildCoApplicantHintCard(),
              ],
            ),
          ),
        ),

        // Bottom CTA Buttons: Back & Continue
        _buildBottomButtons(context, controller),
      ],
    );
  }

  Widget _buildEmploymentCardsList(ApplyLoanController controller) {
    return Obx(() {
      if (controller.isLoadingEmploymentTypes.value &&
          controller.apiEmploymentTypes.isEmpty) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 32),
          child: Center(
            child: CircularProgressIndicator(color: AppColors.navy),
          ),
        );
      }

      // If API returned employment types, use them dynamically
      if (controller.apiEmploymentTypes.isNotEmpty) {
        return Column(
          children: controller.apiEmploymentTypes.map((item) {
            final title = item.label ?? item.key ?? '';
            final subtitle = item.description ?? '';
            final iconKey = item.icon ?? 'briefcase';

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Obx(() {
                final isSelected =
                    controller.selectedEmploymentType.value.toLowerCase() ==
                        title.toLowerCase() ||
                    controller.selectedEmploymentType.value.toLowerCase() ==
                        (item.key ?? '').toLowerCase();

                return GestureDetector(
                  onTap: () => controller.selectEmploymentType(title),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.navy : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected ? AppColors.navy : AppColors.line,
                        width: 1.4,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: isSelected
                              ? AppColors.navy.withValues(alpha: 0.22)
                              : Colors.black.withValues(alpha: 0.02),
                          blurRadius: isSelected ? 10 : 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // Icon Container
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.amber
                                : AppColors.indigoTint,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Center(
                            child: Icon(
                              _getIconForEmployment(iconKey),
                              size: 21,
                              color: isSelected
                                  ? AppColors.navy
                                  : AppColors.indigo,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),

                        // Title & Subtitle
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: GoogleFonts.poppins(
                                  textStyle: TextStyle(
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.textDark,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              if (subtitle.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(
                                  subtitle,
                                  style: GoogleFonts.poppins(
                                    textStyle: TextStyle(
                                      color: isSelected
                                          ? Colors.white.withValues(alpha: 0.75)
                                          : AppColors.muted,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w400,
                                      height: 1.25,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),

                        // Radio Button Indicator
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.amber
                                  : AppColors.line,
                              width: 2.0,
                            ),
                          ),
                          child: isSelected
                              ? Center(
                                  child: Container(
                                    width: 10,
                                    height: 10,
                                    decoration: const BoxDecoration(
                                      color: AppColors.amber,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                )
                              : null,
                        ),
                      ],
                    ),
                  ),
                );
              }),
            );
          }).toList(),
        );
      }

      // Fallback to static employment types if needed
      return Column(
        children: controller.employmentTypes.map((item) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Obx(() {
              final isSelected =
                  controller.selectedEmploymentType.value == item.title;

              return GestureDetector(
                onTap: () => controller.selectEmploymentType(item.title),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.navy : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected ? AppColors.navy : AppColors.line,
                      width: 1.4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: isSelected
                            ? AppColors.navy.withValues(alpha: 0.22)
                            : Colors.black.withValues(alpha: 0.02),
                        blurRadius: isSelected ? 10 : 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Icon Container
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.amber
                              : AppColors.indigoTint,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Center(
                          child: Icon(
                            _getIconForEmployment(item.iconKey),
                            size: 21,
                            color: isSelected
                                ? AppColors.navy
                                : AppColors.indigo,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),

                      // Title & Subtitle
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: GoogleFonts.poppins(
                                textStyle: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.textDark,
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.subtitle,
                              style: GoogleFonts.poppins(
                                textStyle: TextStyle(
                                  color: isSelected
                                      ? AppColors.muted
                                      : AppColors.muted,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w400,
                                  height: 1.25,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Radio Button Indicator
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? AppColors.amber
                                : AppColors.line,
                            width: 2.0,
                          ),
                        ),
                        child: isSelected
                            ? Center(
                                child: Container(
                                  width: 10,
                                  height: 10,
                                  decoration: const BoxDecoration(
                                    color: AppColors.amber,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              )
                            : null,
                      ),
                    ],
                  ),
                ),
              );
            }),
          );
        }).toList(),
      );
    });
  }

  /// Light purple hint container explaining co-applicant benefits
  Widget _buildCoApplicantHintCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.indigoTint,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.indigoTint, width: 1.0),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(Icons.auto_awesome, size: 16, color: AppColors.indigo),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Adding a co-applicant with income can improve your eligibility. You can add one on the next step.',
              style: GoogleFonts.poppins(
                textStyle: TextStyle(
                  color: AppColors.textDark,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  height: 1.35,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButtons(
    BuildContext context,
    ApplyLoanController controller,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
      child: Row(
        children: [
          // Back Button
          GestureDetector(
            onTap: () => controller.handleBack(),
            child: Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.line, width: 1.2),
              ),
              child: Center(
                child: Text(
                  'Back',
                  style: GoogleFonts.poppins(
                    textStyle: TextStyle(
                      color: AppColors.textDark,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Continue Button
          Expanded(
            child: SizedBox(
              height: 52,
              child: Obx(
                () => ElevatedButton(
                  onPressed: controller.isSelectingEmploymentType.value
                      ? null
                      : () => controller.submitEmploymentTypeSelection(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.navy,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: controller.isSelectingEmploymentType.value
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.2,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Continue',
                              style: GoogleFonts.poppins(
                                textStyle: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(
                              Icons.arrow_forward_rounded,
                              color: AppColors.amber,
                              size: 18,
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIconForEmployment(String iconKey) {
    switch (iconKey) {
      case 'briefcase':
        return Icons.work_outline_rounded;
      case 'user':
        return Icons.person_outline_rounded;
      case 'home_office':
        return Icons.storefront_outlined;
      case 'laptop':
        return Icons.laptop_mac_rounded;
      case 'pension':
      case 'person-cane':
        return Icons.elderly_rounded;
      default:
        return Icons.person_outline_rounded;
    }
  }
}
