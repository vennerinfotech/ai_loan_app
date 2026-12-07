import 'dart:math' as math;

import 'package:skeletonizer/skeletonizer.dart';

import '../../theme/app_colors.dart';

import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

import '../../controller/application_status_controller.dart';
import '../../models/application_journey_model.dart';
import '../../services/support_service.dart';

/// Screen: "Application status" (Matching attached reference design)
/// Features:
/// - Deep royal blue hero card with application ID pill
/// - Dynamic user loan amount, verification status segments, and active status step
/// - Intersecting cosmic orbit curves in the top right corner of the card
/// - "Your progress" vertical stepper dynamically driven by GET /loan/status
/// - Shimmer skeleton loader state while fetching application status
/// - Bottom support chat button and "Continue application →" CTA
class ApplicationStatusScreen extends StatefulWidget {
  const ApplicationStatusScreen({super.key});

  @override
  State<ApplicationStatusScreen> createState() =>
      _ApplicationStatusScreenState();
}

class _ApplicationStatusScreenState extends State<ApplicationStatusScreen> {
  late final ApplicationStatusController _statusController;

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<ApplicationStatusController>()) {
      _statusController = Get.find<ApplicationStatusController>();
      _statusController.fetchApplicationJourney();
    } else {
      _statusController = Get.put(ApplicationStatusController());
      // onInit() in ApplicationStatusController already calls fetchApplicationJourney() once
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Column(
          children: [
            // Scrollable Content (Top Hero Card + Stepper)
            Expanded(
              child: Obx(() {
                final isLoading =
                    _statusController.isLoading.value &&
                    _statusController.applicationJourney.value == null;

                if (isLoading) {
                  return _buildSkeletonLoader();
                }

                final journey = _statusController.applicationJourney.value;
                if (journey == null) {
                  return _buildErrorState();
                }

                return RefreshIndicator(
                  onRefresh: _statusController.fetchApplicationJourney,
                  color: AppColors.primaryPurple,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Top Hero Card (Loan / Progress Summary, Segments, Cosmic Orbits)
                        _buildTopHeroCard(_statusController),
                        const SizedBox(height: 22),

                        if (_statusController.shouldShowLoanSteps) ...[
                          // Journey Section Header
                          Text(
                            journey.header?.tag?.isNotEmpty == true
                                ? journey.header!.tag!
                                : 'Application Journey',
                            style: GoogleFonts.poppins(
                              textStyle: const TextStyle(
                                color: AppColors.textDark,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.3,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Vertical Progress Stepper List
                          _buildVerticalStepper(_statusController),
                        ],

                        // Footer Status Banner (if returned by API)
                        if (journey.footer?.message?.isNotEmpty == true) ...[
                          const SizedBox(height: 18),
                          _buildFooterBanner(journey.footer!),
                        ],
                      ],
                    ),
                  ),
                );
              }),
            ),

            // Bottom Actions: Support Icon + Dynamic Next Action / "Continue application →"
            _buildBottomBar(context),
          ],
        ),
      ),
    );
  }

  /// Top Deep Royal Blue Hero Card with cosmic orbits in the top-right corner
  Widget _buildTopHeroCard(ApplicationStatusController statusController) {
    final journey = statusController.applicationJourney.value;
    final idText = statusController.leadBadgeText;
    final subtitle = statusController.heroSubtitle;
    final amount = statusController.formattedLoanAmount;
    final heroHeadline = amount.isNotEmpty
        ? amount
        : (journey?.header?.progressLabel?.isNotEmpty == true
              ? journey!.header!.progressLabel!
              : (journey?.header?.title ?? ''));

    final completed = statusController.completedStepsCount;
    final total = statusController.totalSteps;
    final label = statusController.activeStepLabel;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.35),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Background Cosmic Orbit Curve Painter (Matching reference image)
          const Positioned.fill(
            child: CustomPaint(painter: _ApplicationStatusOrbitPainter()),
          ),

          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Back button & Application ID badge
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () => Get.back(),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 15,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    if (idText.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.15),
                            width: 1.0,
                          ),
                        ),
                        child: Text(
                          idText,
                          style: GoogleFonts.poppins(
                            textStyle: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      textStyle: TextStyle(
                        color: Colors.white.withValues(alpha: 0.78),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                ] else ...[
                  const SizedBox(height: 18),
                ],

                // Large Amount or Progress Display
                if (heroHeadline.isNotEmpty)
                  Text(
                    heroHeadline,
                    style: GoogleFonts.poppins(
                      textStyle: TextStyle(
                        color: Colors.white,
                        fontSize: amount.isNotEmpty ? 30 : 24,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                if (total > 0) ...[
                  const SizedBox(height: 18),

                  // Horizontal Progress Bar
                  _buildSegmentedProgressBar(
                    activeSegments: completed,
                    totalSegments: total,
                  ),
                  const SizedBox(height: 8),

                  // Sub-row: "X of Y complete" & "Now: ..."
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$completed of $total complete',
                        style: GoogleFonts.poppins(
                          textStyle: TextStyle(
                            color: Colors.white.withValues(alpha: 0.75),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if (label.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.end,
                            style: GoogleFonts.poppins(
                              textStyle: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Pure neutral grey Skeletonizer loader matching application status layout
  Widget _buildSkeletonLoader() {
    return Skeletonizer(
      enabled: true,
      effect: const ShimmerEffect(
        baseColor: Color(0xFFE5E7EB),
        highlightColor: Color(0xFFF3F4F6),
      ),
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Hero Card Skeleton
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Bone.square(
                        size: 38,
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      Bone(
                        width: 100,
                        height: 26,
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Bone.text(words: 2, fontSize: 13),
                  const SizedBox(height: 8),
                  const Bone.text(words: 1, fontSize: 30),
                  const SizedBox(height: 18),
                  const Bone(width: double.infinity, height: 5),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Bone.text(words: 3, fontSize: 11),
                      Bone.text(words: 2, fontSize: 11),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // "Your progress" Header skeleton
            const Bone.text(words: 2, fontSize: 18),
            const SizedBox(height: 16),

            // Vertical Progress Stepper Skeleton (4 steps)
            ...List.generate(4, (index) {
              final isLast = index == 3;
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        const Bone.circle(size: 28),
                        if (!isLast)
                          Expanded(
                            child: Container(
                              width: 2.0,
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              color: const Color(0xFFE5E7EB),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(bottom: isLast ? 0 : 22),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Bone.text(words: 2, fontSize: 14),
                                SizedBox(height: 4),
                                Bone.text(words: 3, fontSize: 12),
                              ],
                            ),
                            const Bone(
                              width: 60,
                              height: 22,
                              borderRadius: BorderRadius.all(
                                Radius.circular(12),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  /// Clean Error / Retry State if fetch fails
  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                color: AppColors.indigoTint,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                color: AppColors.navy,
                size: 30,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Unable to load status',
              style: GoogleFonts.poppins(
                textStyle: TextStyle(
                  color: AppColors.textDark,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Please check your connection and try again.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                textStyle: TextStyle(color: AppColors.muted, fontSize: 13),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _statusController.fetchApplicationJourney,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.navy,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: Text(
                'Retry',
                style: GoogleFonts.poppins(
                  textStyle: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 6-Segment Progress Bar
  Widget _buildSegmentedProgressBar({
    required int activeSegments,
    required int totalSegments,
  }) {
    return Row(
      children: List.generate(totalSegments, (index) {
        final isActive = index < activeSegments;

        return Expanded(
          child: Container(
            height: 4.5,
            margin: EdgeInsets.only(
              right: index < totalSegments - 1 ? 5.0 : 0.0,
            ),
            decoration: BoxDecoration(
              color: isActive
                  ? AppColors.amber
                  : Colors.white.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        );
      }),
    );
  }

  /// Vertical Progress Stepper driven by GET /application-journey
  Widget _buildVerticalStepper(ApplicationStatusController controller) {
    final steps = controller.steps;
    return Column(
      children: List.generate(steps.length, (index) {
        final step = steps[index];
        final isLast = index == steps.length - 1;
        return _buildStepRow(controller, step, isLast);
      }),
    );
  }

  Widget _buildStepRow(
    ApplicationStatusController controller,
    ApplicationJourneyStep step,
    bool isLast,
  ) {
    final status = controller.stepStatusFor(step);
    final Color lineColor;
    switch (status) {
      case ApplicationStepStatus.done:
        lineColor = AppColors.amber;
      case ApplicationStepStatus.inProgress:
        lineColor = AppColors.indigo.withValues(alpha: 0.45);
      case ApplicationStepStatus.rejected:
        lineColor = AppColors.errorRed.withValues(alpha: 0.45);
      case ApplicationStepStatus.pending:
        lineColor = AppColors.line;
    }

    String subtitle = step.description?.trim() ?? '';
    if (step.coApplicant?.name?.isNotEmpty == true) {
      final rel = step.coApplicant!.relationship;
      subtitle = rel?.isNotEmpty == true
          ? '${step.coApplicant!.name} ($rel)'
          : step.coApplicant!.name!;
    } else if (step.lead != null) {
      final leadRef = step.lead!.loanApplicationNumber?.isNotEmpty == true
          ? step.lead!.loanApplicationNumber!
          : (step.lead!.id != null ? '#${step.lead!.id}' : '');
      final leadStatus = step.lead!.statusLabel;
      if (leadRef.isNotEmpty && leadStatus?.isNotEmpty == true) {
        subtitle = '$leadRef • $leadStatus';
      } else if (leadRef.isNotEmpty) {
        subtitle = leadRef;
      } else if (leadStatus?.isNotEmpty == true) {
        subtitle = leadStatus!;
      }
    }

    final stepLabel = step.stepLabel?.trim() ?? '';
    final hasSubStepProgress =
        (step.totalSubSteps ?? 0) > 0 && !step.completed;
    final metaText = [
      if (stepLabel.isNotEmpty) stepLabel.toUpperCase(),
      if (hasSubStepProgress)
        '${step.completedSubSteps ?? 0}/${step.totalSubSteps}',
    ].join(' • ');

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left Column: Step Icon Indicator + Vertical Connecting Line
          Column(
            children: [
              _buildStepIndicator(status),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2.0,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: lineColor,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),

          // Right Column: Meta Label, Title, Subtitle, and Trailing Status Badge
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 22),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (metaText.isNotEmpty) ...[
                          Text(
                            metaText,
                            style: GoogleFonts.poppins(
                              textStyle: TextStyle(
                                color: status == ApplicationStepStatus.inProgress
                                    ? AppColors.indigo
                                    : AppColors.muted,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                          const SizedBox(height: 1),
                        ],
                        Text(
                          step.title ?? '',
                          style: GoogleFonts.poppins(
                            textStyle: TextStyle(
                              color: status == ApplicationStepStatus.pending
                                  ? AppColors.muted
                                  : AppColors.textDark,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (subtitle.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            subtitle,
                            style: GoogleFonts.poppins(
                              textStyle: const TextStyle(
                                color: AppColors.muted,
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Status Pill Tag (Done / In Progress / Rejected / Pending)
                  _buildStatusPillBadge(status),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Step Circle Indicator
  Widget _buildStepIndicator(ApplicationStepStatus status) {
    if (status == ApplicationStepStatus.done) {
      return Container(
        width: 28,
        height: 28,
        decoration: const BoxDecoration(
          color: AppColors.amber,
          shape: BoxShape.circle,
        ),
        child: const Center(
          child: Icon(Icons.check_rounded, color: AppColors.navy, size: 16),
        ),
      );
    }

    if (status == ApplicationStepStatus.inProgress) {
      return Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: AppColors.indigoTint,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.indigo, width: 1.8),
        ),
        child: const Center(
          child: Icon(
            Icons.timelapse_rounded,
            color: AppColors.indigo,
            size: 15,
          ),
        ),
      );
    }

    if (status == ApplicationStepStatus.rejected) {
      return Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: AppColors.errorRedBg,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.errorRed, width: 1.5),
        ),
        child: const Center(
          child: Icon(
            Icons.close_rounded,
            color: AppColors.errorRed,
            size: 15,
          ),
        ),
      );
    }

    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.line, width: 1.5),
      ),
    );
  }

  /// Status Pill Badge
  Widget _buildStatusPillBadge(ApplicationStepStatus status) {
    final String text;
    final Color bgColor;
    final Color textColor;
    switch (status) {
      case ApplicationStepStatus.done:
        text = 'Done';
        bgColor = AppColors.successGreenBg;
        textColor = AppColors.successGreen;
      case ApplicationStepStatus.inProgress:
        text = 'In Progress';
        bgColor = AppColors.indigoTint;
        textColor = AppColors.indigo;
      case ApplicationStepStatus.rejected:
        text = 'Rejected';
        bgColor = AppColors.errorRedBg;
        textColor = AppColors.errorRed;
      case ApplicationStepStatus.pending:
        text = 'Pending';
        bgColor = const Color(0xFFF1F5F9);
        textColor = AppColors.muted;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          textStyle: TextStyle(
            color: textColor,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildFooterBanner(ApplicationJourneyFooter footer) {
    final footerType = footer.type?.toLowerCase() ?? '';
    final isSuccess = footerType == 'success';
    final isRejected = footerType == 'error' || footerType == 'rejected';

    final Color bg = isRejected
        ? AppColors.errorRedBg
        : (isSuccess ? const Color(0xFFECFDF5) : AppColors.indigoTint);
    final Color border = isRejected
        ? const Color(0xFFFECACA)
        : (isSuccess
              ? const Color(0xFFA7F3D0)
              : AppColors.indigo.withValues(alpha: 0.25));
    final Color accent = isRejected
        ? AppColors.errorRed
        : (isSuccess ? const Color(0xFF059669) : AppColors.indigo);
    final IconData icon = isRejected
        ? Icons.error_outline_rounded
        : (isSuccess ? Icons.check_rounded : Icons.info_outline_rounded);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
            child: Center(child: Icon(icon, color: Colors.white, size: 17)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              footer.message ?? '',
              style: GoogleFonts.poppins(
                textStyle: const TextStyle(
                  color: AppColors.textDark,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Bottom Actions: Support Icon + Dynamic Next Action / "Continue application →"
  Widget _buildBottomBar(BuildContext context) {
    return Obx(() {
      final ctaLabel =
          _statusController.applicationJourney.value?.nextAction?.label
              ?.trim() ??
          '';
      final showLoanSteps =
          _statusController.applicationJourney.value?.showLoanSteps;
      final buttonText = ctaLabel.isNotEmpty
          ? ctaLabel
          : (showLoanSteps == false
                ? 'Apply for loan'
                : 'Continue application');

      return Padding(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
        child: Row(
          children: [
            // Left: Support Chat Button
            GestureDetector(
              onTap: () => SupportService.openWhatsApp(),
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.line, width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(
                    Icons.chat_bubble_outline_rounded,
                    color: AppColors.textDark,
                    size: 20,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Right: Primary CTA Button
            Expanded(
              child: SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _statusController.handleBottomCta,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.navy,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          buttonText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            textStyle: const TextStyle(
                              color: Colors.white,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        color: AppColors.amber,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}

/// Custom painter for intersecting cosmic orbit curves in the top right corner
/// of the application status card, matching reference image.
class _ApplicationStatusOrbitPainter extends CustomPainter {
  const _ApplicationStatusOrbitPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Anchor aligned with the top-right #FS-2611-0042 badge region
    final anchor = Offset(size.width - 65, 38);

    final orbitPaint = Paint()
      ..color = AppColors.indigo.withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15;

    final faintPaint = Paint()
      ..color = AppColors.indigo.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // 1. Concentric circular guide rings
    canvas.drawCircle(anchor, 65, orbitPaint);
    canvas.drawCircle(anchor, 115, orbitPaint);
    canvas.drawCircle(anchor, 175, faintPaint);

    // 2. Wide flat tilted cosmic orbit ellipse
    canvas.save();
    canvas.translate(anchor.dx, anchor.dy);
    canvas.rotate(-25 * math.pi / 180);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 290, height: 78),
      orbitPaint..color = AppColors.indigo.withValues(alpha: 0.32),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
