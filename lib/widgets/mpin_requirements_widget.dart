import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Point-wise MPIN validation requirements list (with match/mismatch status)
/// shared across Create and Reset MPIN screens.
class MpinRequirementsWidget extends StatelessWidget {
  final String pin;
  final String confirmPin;
  final bool hasLength;
  final bool hasNoSequence;
  final bool hasNoRepeats;

  const MpinRequirementsWidget({
    super.key,
    required this.pin,
    required this.confirmPin,
    required this.hasLength,
    required this.hasNoSequence,
    required this.hasNoRepeats,
  });

  static const Color _validColor = Color(0xFF15803D);

  @override
  Widget build(BuildContext context) {
    final hasInput = pin.isNotEmpty;
    final hasPair = pin.length >= 2;
    final isNewMpinValid = hasLength && hasNoSequence && hasNoRepeats;
    final showConfirmStatus = isNewMpinValid && confirmPin.length == 6;
    final isMatch = showConfirmStatus && confirmPin == pin;

    final Color lengthColor = !hasInput
        ? AppColors.textDarkSecondary
        : (hasLength ? _validColor : AppColors.errorRed);
    final Color seqColor = !hasPair
        ? AppColors.textDarkSecondary
        : (hasNoSequence ? _validColor : AppColors.errorRed);
    final Color repColor = !hasPair
        ? AppColors.textDarkSecondary
        : (hasNoRepeats ? _validColor : AppColors.errorRed);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showConfirmStatus) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isMatch
                  ? const Color(0xFFECFDF5)
                  : AppColors.errorRedBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isMatch
                    ? const Color(0xFFA7F3D0)
                    : AppColors.errorRed.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  isMatch
                      ? Icons.check_circle_rounded
                      : Icons.error_outline_rounded,
                  size: 16,
                  color: isMatch ? _validColor : AppColors.errorRed,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isMatch
                        ? 'MPINs match'
                        : 'New MPIN and Confirm MPIN does not match',
                    style: GoogleFonts.poppins(
                      textStyle: TextStyle(
                        color: isMatch ? _validColor : AppColors.errorRed,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        Text(
          'MPIN Requirements',
          style: GoogleFonts.poppins(
            textStyle: const TextStyle(
              color: AppColors.textDark,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPoint(
                text: 'Must be exactly 6 digits',
                color: lengthColor,
              ),
              const SizedBox(height: 4),
              _buildPoint(
                text: 'Avoid sequential numbers (123456)',
                color: seqColor,
              ),
              const SizedBox(height: 4),
              _buildPoint(
                text: 'Avoid repeated digits (111111)',
                color: repColor,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPoint({required String text, required Color color}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.poppins(
              textStyle: TextStyle(
                color: color,
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                height: 1.35,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
