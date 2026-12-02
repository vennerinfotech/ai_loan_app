import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

import '../controller/registration_controller.dart';
import '../theme/theme.dart';
import 'mpin_requirements_widget.dart';

/// Step 3: Create MPIN — 4-digit PIN setup with confirmation,
/// rule validation chips, light theme keypad, and primary "Set MPIN" CTA button.
/// Fully consistent with the light theme of previous registration steps.
class CreateMpinStep extends StatelessWidget {
  final RegistrationController controller;

  const CreateMpinStep({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Scrollable top portion
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 6),

                // Lock icon badge (light theme styled)
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.fieldUnfocusedBackground,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.backButtonBorder,
                      width: 1.2,
                    ),
                  ),
                  child: const Icon(
                    Icons.lock_outline_rounded,
                    color: AppColors.primaryPurple,
                    size: 22,
                  ),
                ),
                const SizedBox(height: 16),

                // Title
                Text(
                  'Create your MPIN',
                  style: GoogleFonts.poppins(
                    textStyle: TextStyle(
                      color: AppColors.textDark,
                      fontSize: 28,
                      fontWeight: FontWeight.w600,
                      height: 1.15,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // Subtitle
                Text(
                  'A 6-digit PIN for quick, secure sign-in.',
                  style: GoogleFonts.poppins(
                    textStyle: TextStyle(
                      color: AppColors.textDarkSecondary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // New MPIN entry row
                Obx(
                  () => _buildMpinFieldRow(
                    label: 'New MPIN',
                    pin: controller.newMpin.value,
                    isActive: controller.activeMpinField.value == 'new',
                    onTap: () => controller.selectMpinField('new'),
                  ),
                ),
                const SizedBox(height: 14),

                // Confirm MPIN entry row (disabled until New MPIN is complete & valid)
                Obx(() {
                  final canEnterConfirm = controller.isMpinValid;
                  return _buildMpinFieldRow(
                    label: 'Confirm MPIN',
                    pin: controller.confirmMpin.value,
                    isActive:
                        canEnterConfirm &&
                        controller.activeMpinField.value == 'confirm',
                    isDisabled: !canEnterConfirm,
                    onTap: canEnterConfirm
                        ? () => controller.selectMpinField('confirm')
                        : null,
                  );
                }),
                const SizedBox(height: 16),

                // Validation rule chips
                _buildValidationRules(),
              ],
            ),
          ),
        ),

        // Light Keypad & Set MPIN button (fixed at bottom)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 12),
              _buildLightKeypad(),
              const SizedBox(height: 16),
              _buildSetMpinButton(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ],
    );
  }

  /// MPIN row container displaying label on the left and 6 dots on the right
  Widget _buildMpinFieldRow({
    required String label,
    required String pin,
    required bool isActive,
    VoidCallback? onTap,
    bool isDisabled = false,
  }) {
    return GestureDetector(
      onTap: isDisabled ? null : onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: isDisabled ? 0.45 : 1.0,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.fieldFocusedBackground
                : AppColors.fieldUnfocusedBackground,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isActive
                  ? AppColors.fieldFocusedBorder
                  : AppColors.inputBorder,
              width: isActive ? 1.8 : 1.2,
            ),
          ),
          child: Row(
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                  textStyle: const TextStyle(
                    color: AppColors.textDark,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              // 6 Indicator dots (13px diameter)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(6, (index) {
                  final isFilled = index < pin.length;
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: 13,
                    height: 13,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isFilled
                          ? AppColors.primaryButtonBackground
                          : Colors.transparent,
                      border: Border.all(
                        color: isFilled
                            ? AppColors.primaryButtonBackground
                            : AppColors.inputHintIcon.withValues(alpha: 0.5),
                        width: 1.8,
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Point-wise MPIN requirements list
  Widget _buildValidationRules() {
    return Obx(() {
      return MpinRequirementsWidget(
        pin: controller.newMpin.value,
        confirmPin: controller.confirmMpin.value,
        hasLength: controller.has6Digits,
        hasNoSequence: controller.hasNoSequence,
        hasNoRepeats: controller.hasNoRepeats,
      );
    });
  }

  /// Light keypad matching the Verify OTP screen keypad (3x4 grid)
  Widget _buildLightKeypad() {
    final keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '', '0', '⌫'];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.8,
      ),
      itemCount: keys.length,
      itemBuilder: (context, index) {
        final key = keys[index];

        if (key.isEmpty) {
          return const SizedBox.shrink();
        }

        final isBackspace = key == '⌫';

        return GestureDetector(
          onTap: () {
            if (isBackspace) {
              controller.deleteMpinDigit();
            } else {
              controller.enterMpinDigit(key);
            }
          },
          child: Container(
            decoration: BoxDecoration(
              color: isBackspace
                  ? AppColors.numPadActionKeyBackground
                  : AppColors.numPadKeyBackground,
              borderRadius: BorderRadius.circular(14),
              border: isBackspace
                  ? null
                  : Border.all(color: AppColors.numPadKeyBorder, width: 1),
            ),
            alignment: Alignment.center,
            child: isBackspace
                ? const Icon(
                    Icons.backspace_outlined,
                    color: AppColors.numPadKeyText,
                    size: 22,
                  )
                : Text(
                    key,
                    style: GoogleFonts.poppins(
                      textStyle: const TextStyle(
                        color: AppColors.numPadKeyText,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
          ),
        );
      },
    );
  }

  /// Consistent Primary Elevated "Set MPIN" button (Navy button with white text)
  Widget _buildSetMpinButton() {
    return Obx(() {
      final enabled = controller.canSetMpin && !controller.isSettingMpin.value;
      final isSetting = controller.isSettingMpin.value;

      return InkWell(
        onTap: enabled ? controller.setMpin : null,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 54,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: enabled
                ? AppColors.primaryButtonBackground
                : AppColors.primaryButtonBackground.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(16),
          ),
          child: isSetting
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Text(
                  'Set MPIN',
                  style: GoogleFonts.poppins(
                    textStyle: TextStyle(
                      color: enabled
                          ? AppColors.primaryButtonText
                          : AppColors.primaryButtonText.withValues(alpha: 0.7),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
        ),
      );
    });
  }
}
