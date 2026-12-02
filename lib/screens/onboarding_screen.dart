import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

import '../controller/onboarding_controller.dart';
import '../theme/theme.dart';

/// Clean, responsive, and stateless Onboarding Screen for Finsphere AI using GetX.
/// Seamlessly proportioned without blank space, with swipeable top card & text,
/// stationary 3-dot indicator, and smooth taramandal celestial orbit animation.
/// All colors are sourced directly from AppColors for centralized theming.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Inject GetX OnboardingController (zero setState)
    final controller = Get.put(OnboardingController());

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final availableHeight = constraints.maxHeight;
            final screenWidth = constraints.maxWidth;

            // Fixed bottom buttons area: 56 (btn1) + 10 (gap) + 52 (btn2) + 12 (pad) = 130
            const buttonsAreaHeight = 130.0;
            final pageViewHeight = availableHeight - buttonsAreaHeight;

            // Proportional hero card height (~54% on spacious screens, ~46% on compact screens)
            final isCompact = availableHeight < 680;
            final heroFactor = isCompact ? 0.46 : 0.54;
            final heroCardHeight = (availableHeight * heroFactor).clamp(
              230.0,
              485.0,
            );

            final titleFontSize = isCompact ? 25.0 : 29.0;
            final descFontSize = isCompact ? 13.0 : 13.5;

            // Responsive vertical spacing below hero card:
            // Remaining space inside the page view area
            final textContentHeight = isCompact ? 116.0 : 130.0;
            final remainingSpace = math.max(
              0.0,
              pageViewHeight - heroCardHeight - textContentHeight,
            );

            final gapAboveIndicator = (remainingSpace * 0.28).clamp(8.0, 32.0);
            final gapAboveTitle = (remainingSpace * 0.20).clamp(6.0, 22.0);
            final gapBelowSubtitle = (remainingSpace * 0.52).clamp(6.0, 64.0);

            return Column(
              children: [
                // 1. SWIPEABLE CONTENT: PageView covers top card & text section;
                // Indicator is kept stationary in the Stack overlay.
                Expanded(
                  child: Stack(
                    children: [
                      PageView.builder(
                        controller: controller.pageController,
                        onPageChanged: controller.onPageChanged,
                        itemCount: controller.pages.length,
                        itemBuilder: (context, index) {
                          final data = controller.pages[index];
                          return SingleChildScrollView(
                            physics: const ClampingScrollPhysics(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16.0,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),

                                // Top hero container with taramandal celestial orbit animation
                                SizedBox(
                                  height: heroCardHeight,
                                  child: _OnboardingHeroCard(
                                    heroHeight: heroCardHeight,
                                    screenWidth: screenWidth,
                                    animation: controller.orbitAnimation,
                                  ),
                                ),

                                // Exact vertical placeholder for the stationary indicator
                                SizedBox(
                                  height:
                                      gapAboveIndicator + 5.5 + gapAboveTitle,
                                ),

                                // Heading (swipes with page)
                                Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: data.titlePrefix,
                                        style: GoogleFonts.poppins(
                                          textStyle: TextStyle(
                                            color: AppColors.textDark,
                                            fontSize: titleFontSize,
                                            fontWeight: FontWeight.w600,
                                            height: 1.15,
                                            letterSpacing: -0.6,
                                          ),
                                        ),
                                      ),
                                      TextSpan(
                                        text: data.titleHighlight,
                                        style: GoogleFonts.poppins(
                                          textStyle: TextStyle(
                                            color: AppColors.headingHighlight,
                                            fontSize: titleFontSize,
                                            fontWeight: FontWeight.w600,
                                            height: 1.15,
                                            letterSpacing: -0.6,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 8),

                                // Description subtitle (swipes with page)
                                Text(
                                  data.description,
                                  style: GoogleFonts.poppins(
                                    textStyle: TextStyle(
                                      color: AppColors.textDarkSecondary,
                                      fontSize: descFontSize,
                                      height: 1.45,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ),

                                SizedBox(height: gapBelowSubtitle),
                              ],
                            ),
                          );
                        },
                      ),

                      // Fixed 3-dot indicator: Remains stationary while cards & texts swipe
                      Positioned(
                        top: 4.0 + heroCardHeight + gapAboveIndicator,
                        left: 16.0,
                        child: _buildPageIndicator(controller),
                      ),
                    ],
                  ),
                ),

                // 2. FIXED BOTTOM BUTTONS: "Create free account" & "I already have an account"
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildPrimaryButton(
                        title: 'Create free account',
                        onTap: controller.createAccount,
                      ),
                      const SizedBox(height: 10),
                      _buildSecondaryButton(
                        title: 'I already have an account',
                        onTap: controller.alreadyHaveAccount,
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// GetX reactive Page Indicator: Stationary in position, animates active pill on page change
  Widget _buildPageIndicator(OnboardingController controller) {
    return Obx(
      () => Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(controller.pages.length, (index) {
          final isActive = index == controller.currentPage.value;
          return GestureDetector(
            onTap: () => controller.goToPage(index),
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.only(right: 6),
              width: isActive ? 24 : 5.5,
              height: 5.5,
              decoration: BoxDecoration(
                color: isActive
                    ? AppColors.indicatorActive
                    : AppColors.indicatorInactive,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          );
        }),
      ),
    );
  }

  /// Primary button: Deep royal blue container with golden amber circular arrow pill
  Widget _buildPrimaryButton({
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.primaryButtonBackground,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const SizedBox(width: 18),
            Text(
              title,
              style: GoogleFonts.poppins(
                textStyle: const TextStyle(
                  color: AppColors.primaryButtonText,
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.1,
                ),
              ),
            ),
            const Spacer(),
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primaryButtonArrowCircle,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.arrow_forward_rounded,
                color: AppColors.primaryButtonArrowIcon,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Secondary button: Light container with subtle border
  Widget _buildSecondaryButton({
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.lightButtonBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.lightButtonBorder, width: 1),
        ),
        child: Text(
          title,
          style: GoogleFonts.poppins(
            textStyle: const TextStyle(
              color: AppColors.secondaryButtonText,
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

/// The Top Hero Container without shadows matching reference image
class _OnboardingHeroCard extends StatelessWidget {
  final double heroHeight;
  final double screenWidth;
  final Animation<double> animation;

  const _OnboardingHeroCard({
    required this.heroHeight,
    required this.screenWidth,
    required this.animation,
  });

  @override
  Widget build(BuildContext context) {
    // Proportional, clearly visible center circle matching Figma reference
    final globeSize = (heroHeight * 0.22).clamp(72.0, 96.0);

    return Container(
      width: double.infinity,
      height: heroHeight,
      decoration: BoxDecoration(
        gradient: AppColors.dashboardCardGradient,
        borderRadius: BorderRadius.circular(28),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Background concentric circles & fixed cosmic orbit with orbiting light beam
          Positioned.fill(
            child: CustomPaint(
              painter: _HeroBackgroundPainter(animation: animation),
            ),
          ),

          // Central planetary globe (clean solid, zero shadow)
          Align(
            alignment: const Alignment(0, -0.04),
            child: Container(
              width: globeSize,
              height: globeSize,
              decoration: const BoxDecoration(
                color: AppColors.globeColor,
                shape: BoxShape.circle,
              ),
            ),
          ),

          // Top Header: Small Saturn icon + "Finsphere AI"
          Positioned(
            top: 18,
            left: 20,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildMiniSaturnLogo(),
                const SizedBox(width: 8),
                Text(
                  'Finsphere AI',
                  style: GoogleFonts.poppins(
                    textStyle: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Floating Card 1 (Top-Left): "Loan approved" (White card, -4.0° tilt, zero shadow)
          Positioned(
            top: (heroHeight * 0.17).clamp(48.0, 80.0),
            left: 16,
            child: _buildLoanApprovedCard(screenWidth),
          ),

          // Floating Card 2 (Bottom-Right): "CIBIL score" (Golden amber card, +4.0° tilt, zero shadow)
          Positioned(
            bottom: (heroHeight * 0.15).clamp(48.0, 78.0),
            right: 16,
            child: _buildCibilScoreCard(screenWidth),
          ),

          // Bottom Feature Badges (3 capsules)
          Positioned(
            bottom: 14,
            left: 12,
            right: 12,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: const [
                  _FeaturePill(title: 'Instant approval'),
                  SizedBox(width: 6),
                  _FeaturePill(title: '100% secure'),
                  SizedBox(width: 6),
                  _FeaturePill(title: 'Best rates'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Small Saturn logo in top header
  Widget _buildMiniSaturnLogo() {
    return SizedBox(
      width: 20,
      height: 20,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: const BoxDecoration(
              color: AppColors.saturnPlanetColor,
              shape: BoxShape.circle,
            ),
          ),
          Transform.rotate(
            angle: -30 * math.pi / 180,
            child: Container(
              width: 17,
              height: 7,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.all(
                  Radius.elliptical(8.5, 3.5),
                ),
                border: Border.all(
                  color: AppColors.saturnRingColor,
                  width: 1.6,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// White Floating Card: "Loan approved - ₹2,00,000" (-4.0° tilt matching Figma, zero shadow)
  Widget _buildLoanApprovedCard(double screenWidth) {
    final cardWidth = (screenWidth * 0.60).clamp(210.0, 245.0);

    return Transform.rotate(
      angle:
          -4.0 *
          math.pi /
          180, // Counter-clockwise tilt (-4.0°) matching Figma!
      child: Container(
        width: cardWidth,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.loanApprovedCardBackground,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: AppColors.checkmarkBox,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(
                    Icons.check,
                    size: 13,
                    color: AppColors.checkmarkIcon,
                  ),
                ),
                const SizedBox(width: 7),
                Flexible(
                  child: Text(
                    'Loan approved',
                    style: GoogleFonts.poppins(
                      textStyle: const TextStyle(
                        color: AppColors.cardTextDark,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '₹2,00,000',
              style: GoogleFonts.poppins(
                textStyle: const TextStyle(
                  color: AppColors.cardAmountText,
                  fontSize: 25,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.6,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Personal loan · sample',
              style: GoogleFonts.poppins(
                textStyle: const TextStyle(
                  color: AppColors.cardSubtitleText,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Golden Amber Floating Card: "CIBIL score - 762 / 900" (+4.0° clockwise tilt matching Figma!)
  Widget _buildCibilScoreCard(double screenWidth) {
    final cardWidth = (screenWidth * 0.50).clamp(180.0, 215.0);

    return Transform.rotate(
      angle: 4.0 * math.pi / 180, // Clockwise tilt (+4.0°) matching Figma!
      child: Container(
        width: cardWidth,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.cibilCardBackground,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'CIBIL score',
              style: GoogleFonts.poppins(
                textStyle: const TextStyle(
                  color: AppColors.cibilCardText,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '762 ',
                    style: GoogleFonts.poppins(
                      textStyle: const TextStyle(
                        color: AppColors.cibilCardText,
                        fontSize: 26,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  TextSpan(
                    text: '/ 900',
                    style: GoogleFonts.poppins(
                      textStyle: const TextStyle(
                        color: AppColors.cibilCardText,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 5),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: SizedBox(
                width: cardWidth * 0.78,
                height: 4,
                child: LinearProgressIndicator(
                  value: 0.80,
                  backgroundColor: AppColors.cibilProgressTrack,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.cibilProgressFill,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small capsule badge at the bottom of the hero card
class _FeaturePill extends StatelessWidget {
  final String title;

  const _FeaturePill({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.featurePillBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.featurePillBorder, width: 1),
      ),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          textStyle: const TextStyle(
            color: AppColors.featurePillText,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        ),
      ),
    );
  }
}

/// Painter for the subtle concentric circles and fixed orbit with smooth traveling celestial beam
class _HeroBackgroundPainter extends CustomPainter {
  final Animation<double> animation;

  _HeroBackgroundPainter({required this.animation}) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.46);
    final progress = animation.value;

    // Faint circular guide rings matching luminous violet in Figma
    final ringPaint = Paint()
      ..color = AppColors.heroConcentricRings.withValues(alpha: 0.30)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawCircle(center, size.height * 0.16, ringPaint);
    canvas.drawCircle(center, size.height * 0.30, ringPaint);
    canvas.drawCircle(center, size.height * 0.46, ringPaint);

    // Fixed elliptical orbit dimensions centered at the globe with reduced height
    final ovalWidth = size.width * 0.96;
    final ovalHeight = size.height * 0.25;
    const baseAngle = -20 * math.pi / 180;

    final ovalPath = Path()
      ..addOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: ovalWidth,
          height: ovalHeight,
        ),
      );

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(baseAngle);

    // Base track (always visible)
    final basePaint = Paint()
      ..color = AppColors.orbitViolet.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawPath(ovalPath, basePaint);

    // Luminous beam sweeping around the globe (like Earth revolving around Sun)
    final beamPaint = Paint()
      ..color = AppColors.orbitViolet
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.0;

    Offset? headPos;
    for (final metric in ovalPath.computeMetrics()) {
      final total = metric.length;
      final trailLen = total * 0.30;
      final head = progress * total;
      final tail = head - trailLen;

      if (tail >= 0) {
        canvas.drawPath(metric.extractPath(tail, head), beamPaint);
      } else {
        canvas.drawPath(metric.extractPath(tail + total, total), beamPaint);
        canvas.drawPath(metric.extractPath(0, head), beamPaint);
      }

      final tangent = metric.getTangentForOffset(head);
      if (tangent != null) {
        headPos = tangent.position;
      }
    }

    if (headPos != null) {
      canvas.drawCircle(
        headPos,
        4.5,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.5)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawCircle(headPos, 2.2, Paint()..color = Colors.white);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _HeroBackgroundPainter oldDelegate) => false;
}
