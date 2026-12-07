import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

import '../theme/app_colors.dart';

import '../models/application_journey_model.dart';
import '../models/dashboard_response_model.dart';
import '../services/api_service.dart';
import '../services/session_manager.dart';
import 'aadhaar_kyc_controller.dart';
import 'pan_kyc_controller.dart';
import 'kyc_flow_controller.dart';
import '../screens/kyc_flow_screen.dart';
import '../screens/feature_placeholder_screen.dart';
import '../screens/cibil_score_screen.dart';
import '../screens/loan_flow/choose_loan_type_screen.dart';
import '../screens/loan_flow/add_co_applicant_screen.dart';
import '../screens/loan_flow/applicant_details_screen.dart';
import '../screens/loan_flow/recommended_loan_offers_screen.dart';
import '../screens/loan_flow/application_status_screen.dart';
import '../screens/active_applications_screen.dart';
import 'apply_loan_controller.dart';

/// GetX controller for Dashboard screen and bottom navigation bar.
class DashboardController extends GetxController {
  // Active bottom nav tab index (0: Home, 1: Cards, 2: Apply/Add, 3: Reports/Docs, 4: Profile)
  final currentNavIndex = 0.obs;

  // Active user data (strictly dynamic, zero static fallback data)
  final userName = ''.obs;
  final userInitials = ''.obs;
  final greeting = ''.obs;
  final cibilScore = 0.obs;
  final cibilStatus = ''.obs;

  // Loading and full dashboard data
  final isLoading = false.obs;
  final dashboardData = Rxn<DashboardData>();

  // Application journey state (GET /application-journey)
  final isJourneyLoading = false.obs;
  final applicationJourney = Rxn<ApplicationJourneyData>();

  // Aadhaar KYC Controller instance
  AadhaarKycController get kycController => Get.put(AadhaarKycController());
  PanKycController get panController => Get.put(PanKycController());

  bool get isAadhaarCompleted {
    final journeyStep = _findJourneyStep('aadhaar');
    if (journeyStep != null) {
      return journeyStep.completed;
    }
    if (kycController.isAadhaarVerified.value) return true;
    final d = dashboardData.value;
    if (d != null) {
      final status = d.aiInsights
          ?.getVerificationStatus('aadhaar')
          ?.toLowerCase();
      if (status == 'verified' || status == 'completed' || status == 'accepted')
        return true;
      if (d.applicationStatus?.steps.any(
            (s) =>
                s.key == 'aadhaar' &&
                (s.isCompleted == true ||
                    s.status?.toLowerCase() == 'completed' ||
                    s.status?.toLowerCase() == 'verified'),
          ) ==
          true) {
        return true;
      }
    }
    return false;
  }

  bool get isPanCompleted {
    final journeyStep = _findJourneyStep('pan');
    if (journeyStep != null) {
      return journeyStep.completed;
    }
    if (panController.isPanCompleted.value) return true;
    final d = dashboardData.value;
    if (d != null) {
      final status = d.aiInsights?.getVerificationStatus('pan')?.toLowerCase();
      if (status == 'verified' || status == 'completed' || status == 'accepted')
        return true;
      if (d.applicationStatus?.steps.any(
            (s) =>
                s.key == 'pan' &&
                (s.isCompleted == true ||
                    s.status?.toLowerCase() == 'completed' ||
                    s.status?.toLowerCase() == 'verified'),
          ) ==
          true) {
        return true;
      }
    }
    return false;
  }

  ApplicationJourneyStep? _findJourneyStep(String key) {
    final steps = applicationJourney.value?.steps;
    if (steps == null || steps.isEmpty) return null;
    for (final step in steps) {
      if (step.key?.toLowerCase() == key.toLowerCase()) {
        return step;
      }
    }
    return null;
  }

  bool get isKycCompleted => isAadhaarCompleted && isPanCompleted;

  @override
  void onInit() {
    super.onInit();
    _loadLocalUserData();
    fetchDashboardData();
  }

  /// Initial load from local session if available to avoid any UI flash
  Future<void> _loadLocalUserData() async {
    final localName = await SessionManager.getUserName();
    if (localName.isNotEmpty && userName.value.isEmpty) {
      userName.value = localName;
      userInitials.value = _computeInitials(localName);
    }
  }

  /// Derives 2-letter uppercase initials from full name
  String _computeInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts[0].isEmpty) return 'U';
    if (parts.length == 1) {
      return parts[0].substring(0, math.min(2, parts[0].length)).toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  /// Calls GET /dashboard and GET /application-journey in parallel
  Future<void> fetchDashboardData() async {
    isLoading.value = true;
    try {
      await Future.wait([_fetchDashboardOnly(), fetchApplicationJourney()]);
    } finally {
      isLoading.value = false;
    }
  }

  /// Calls GET /dashboard and synchronizes dashboard state
  Future<void> _fetchDashboardOnly() async {
    try {
      final res = await ApiService.getDashboardData();
      if (res['status_code'] == 200 || res['success'] == true) {
        final model = DashboardResponseModel.fromJson(res);
        if (model.data != null) {
          dashboardData.value = model.data;
          final d = model.data!;

          // 1. Sync User Name & Initials
          if (d.user != null) {
            final name = d.user!.name ?? d.user!.firstName ?? userName.value;
            if (name.isNotEmpty) {
              userName.value = name;
              userInitials.value = _computeInitials(name);
            }
          }

          // 2. Sync Greeting
          if (d.greeting != null && d.greeting!.trim().isNotEmpty) {
            greeting.value = d.greeting!.trim();
          }

          // 3. Sync Credit Score
          if (d.creditScore != null) {
            if (d.creditScore!.score != null) {
              cibilScore.value = d.creditScore!.score!;
            }
            if (d.creditScore!.band != null &&
                d.creditScore!.band!.trim().isNotEmpty) {
              cibilStatus.value = d.creditScore!.band!.trim();
            }
          }

          // 4. Sync KYC Document Verifications
          final insights = d.aiInsights;
          if (insights != null) {
            final aadhaarStatus = insights.getVerificationStatus('aadhaar');
            if (aadhaarStatus?.toLowerCase() == 'verified') {
              kycController.isAadhaarVerified.value = true;
            }
            final panStatus = insights.getVerificationStatus('pan');
            if (panStatus?.toLowerCase() == 'verified') {
              panController.isPanCompleted.value = true;
            }
          }

          // 5. Sync from Application Status steps if present
          if (d.applicationStatus?.steps.isNotEmpty == true) {
            for (final step in d.applicationStatus!.steps) {
              if (step.key == 'aadhaar' &&
                  (step.isCompleted == true ||
                      step.status?.toLowerCase() == 'completed')) {
                kycController.isAadhaarVerified.value = true;
              }
              if (step.key == 'pan' &&
                  (step.isCompleted == true ||
                      step.status?.toLowerCase() == 'completed')) {
                panController.isPanCompleted.value = true;
              }
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Error fetching dashboard data: $e');
    }
  }

  /// Calls GET /application-journey and updates dynamic journey card state
  Future<void> fetchApplicationJourney() async {
    isJourneyLoading.value = true;
    try {
      final res = await ApiService.getApplicationJourney();
      if (res['status_code'] == 200 || res['success'] == true) {
        final model = ApplicationJourneyResponseModel.fromJson(res);
        if (model.data != null) {
          applicationJourney.value = model.data;
          for (final step in model.data!.steps) {
            if (step.key == 'aadhaar') {
              kycController.isAadhaarVerified.value = step.completed;
            }
            if (step.key == 'pan') {
              panController.isPanCompleted.value = step.completed;
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Error fetching application journey: $e');
    } finally {
      isJourneyLoading.value = false;
    }
  }

  void changeNavIndex(int index) {
    currentNavIndex.value = index;
    if (index != 0) {
      final tabTitles = [
        'Home',
        'My Cards',
        'New Loan',
        'Documents',
        'Profile',
      ];
      onDashboardOptionSelected(tabTitles[index]);
    }
  }

  /// Checks whether KYC is fully completed (Aadhaar & PAN) from application-journey, dashboard API, or controller state.
  bool get checkIsKycCompleted {
    final aadhaarStep = _findJourneyStep('aadhaar');
    final panStep = _findJourneyStep('pan');
    if (aadhaarStep != null && panStep != null) {
      return aadhaarStep.completed && panStep.completed;
    }

    final d = dashboardData.value;
    if (d != null) {
      // 1. Check AI insights document verifications
      final insights = d.aiInsights;
      if (insights != null) {
        final aadhaarStatus = insights
            .getVerificationStatus('aadhaar')
            ?.toLowerCase();
        final panStatus = insights.getVerificationStatus('pan')?.toLowerCase();
        final aadhaarOk =
            aadhaarStatus == 'verified' ||
            aadhaarStatus == 'completed' ||
            aadhaarStatus == 'accepted';
        final panOk =
            panStatus == 'verified' ||
            panStatus == 'completed' ||
            panStatus == 'accepted';
        if (!aadhaarOk || !panOk) return false;
      }

      // 2. Check application_status steps
      if (d.applicationStatus?.steps.isNotEmpty == true) {
        for (final step in d.applicationStatus!.steps) {
          final isDone =
              step.isCompleted == true ||
              step.status?.toLowerCase() == 'completed';
          if (step.key == 'aadhaar' && !isDone) return false;
          if (step.key == 'pan' && !isDone) return false;
        }
      }
    }

    return isAadhaarCompleted && isPanCompleted;
  }

  /// Determines the exact remaining KYC sub-step from GET /application-journey
  /// (falling back to /dashboard verification state when journey data isn't loaded).
  KycSubStep get pendingKycStep {
    final journey = applicationJourney.value;
    if (journey != null && journey.steps.isNotEmpty) {
      final aadhaarStep = _findJourneyStep('aadhaar');
      if (aadhaarStep != null && !aadhaarStep.completed) {
        return _resolveAadhaarPendingSubStep(
          aadhaarStep,
          currentStep: journey.currentStep,
        );
      }

      final panStep = _findJourneyStep('pan');
      if (panStep != null && !panStep.completed) {
        return _resolvePanPendingSubStep(panStep);
      }
    }

    final d = dashboardData.value;
    if (d != null) {
      final insights = d.aiInsights;
      if (insights != null) {
        final aadhaarStatus = insights
            .getVerificationStatus('aadhaar')
            ?.toLowerCase();
        final aadhaarOk =
            aadhaarStatus == 'verified' ||
            aadhaarStatus == 'completed' ||
            aadhaarStatus == 'accepted';
        if (!aadhaarOk) return KycSubStep.aadhaarInput;
        final panStatus = insights.getVerificationStatus('pan')?.toLowerCase();
        final panOk =
            panStatus == 'verified' ||
            panStatus == 'completed' ||
            panStatus == 'accepted';
        if (!panOk) return KycSubStep.panInput;
      }
      if (d.applicationStatus?.steps.isNotEmpty == true) {
        for (final step in d.applicationStatus!.steps) {
          final isDone =
              step.isCompleted == true ||
              step.status?.toLowerCase() == 'completed';
          if (step.key == 'aadhaar' && !isDone) return KycSubStep.aadhaarInput;
          if (step.key == 'pan' && !isDone) return KycSubStep.panInput;
        }
      }
    }

    if (!isAadhaarCompleted) return KycSubStep.aadhaarInput;
    if (!isPanCompleted) return KycSubStep.panInput;
    return KycSubStep.aadhaarInput;
  }

  KycSubStep _resolveAadhaarPendingSubStep(
    ApplicationJourneyStep aadhaarStep, {
    int? currentStep,
  }) {
    if (aadhaarStep.subSteps.isNotEmpty) {
      for (final sub in aadhaarStep.subSteps) {
        if (sub.completed) continue;
        final key = sub.key?.toLowerCase().trim() ?? '';
        switch (key) {
          case 'enter_aadhaar':
            return KycSubStep.aadhaarInput;
          case 'verify_otp':
            // OTP verification needs an active documentId + Aadhaar in session;
            // otherwise start cleanly from Aadhaar input to request a fresh OTP.
            if (kycController.documentId.value != null &&
                kycController.aadhaarNumber.value.isNotEmpty) {
              return KycSubStep.aadhaarOtp;
            }
            return KycSubStep.aadhaarInput;
          case 'upload_aadhaar':
            return KycSubStep.aadhaarUpload;
          case 'review_aadhaar':
            return KycSubStep.aadhaarReview;
        }
      }
    }
    if (currentStep == 3) {
      return KycSubStep.aadhaarUpload;
    }
    return KycSubStep.aadhaarInput;
  }

  KycSubStep _resolvePanPendingSubStep(ApplicationJourneyStep panStep) {
    if (panStep.subSteps.isNotEmpty) {
      for (final sub in panStep.subSteps) {
        if (sub.completed) continue;
        final key = sub.key?.toLowerCase().trim() ?? '';
        switch (key) {
          case 'enter_pan':
            return KycSubStep.panInput;
          case 'upload_pan':
            return KycSubStep.panUpload;
          case 'review_pan':
            return KycSubStep.panReview;
        }
      }
    }
    return KycSubStep.panInput;
  }

  bool _isPanSubStep(KycSubStep step) {
    return step == KycSubStep.panInput ||
        step == KycSubStep.panNotVerified ||
        step == KycSubStep.panUpload ||
        step == KycSubStep.panReview;
  }

  void _openKycFlowAtStep(KycSubStep step, {String featureName = 'Apply for loan'}) {
    if (_isPanSubStep(step)) {
      panController.setTargetFeature(featureName);
    } else {
      kycController.setTargetFeature(featureName);
    }
    Get.to(
      () => KycFlowScreen(initialStep: step),
    )?.then((_) => fetchDashboardData());
  }

  /// Navigates to the screen suggested by GET /application-journey `next_action`
  Future<void> handleJourneyNextAction(
    ApplicationJourneyNextAction? action,
  ) async {
    final screen = action?.screen?.toLowerCase().trim() ?? '';
    final coAppId = action?.coApplicantId;

    if (screen.contains('co_applicant') && coAppId != null) {
      String role = 'Co-Applicant';
      final items = applicationJourney.value?.coApplicants?.items ?? const [];
      for (final item in items) {
        if (item.id == coAppId &&
            (item.applicantType?.toLowerCase() == 'guarantor' ||
                item.relationship?.toLowerCase() == 'guarantor')) {
          role = 'Guarantor';
          break;
        }
      }
      await Get.to(
        () => AddCoApplicantScreen(
          role: role,
          isEdit: true,
          coApplicantId: coAppId,
        ),
      );
      await fetchDashboardData();
      return;
    }

    if (screen.contains('aadhaar')) {
      final step = screen.contains('upload')
          ? KycSubStep.aadhaarUpload
          : (screen.contains('review')
                ? KycSubStep.aadhaarReview
                : pendingKycStep);
      final isPan = _isPanSubStep(step);
      if (isPan) {
        panController.setTargetFeature('Apply for loan');
      } else {
        kycController.setTargetFeature('Apply for loan');
      }
      await Get.to(() => KycFlowScreen(initialStep: step));
      await fetchDashboardData();
      return;
    }

    if (screen.contains('pan')) {
      final step = screen.contains('upload')
          ? KycSubStep.panUpload
          : (screen.contains('review')
                ? KycSubStep.panReview
                : pendingKycStep);
      if (_isPanSubStep(step)) {
        panController.setTargetFeature('Apply for loan');
      } else {
        kycController.setTargetFeature('Apply for loan');
      }
      await Get.to(() => KycFlowScreen(initialStep: step));
      await fetchDashboardData();
      return;
    }

    if (screen.contains('credit') || screen.contains('cibil')) {
      if (screen.contains('fetch') ||
          screen.contains('check') ||
          dashboardData.value?.creditScore?.locked == true) {
        kycController.setTargetFeature('Credit Score');
        await Get.to(
          () => const KycFlowScreen(initialStep: KycSubStep.creditCheck),
        );
      } else {
        await Get.to(() => const CibilScoreScreen());
      }
      await fetchDashboardData();
      return;
    }

    if (screen.contains('offer') || screen.contains('recommend')) {
      await Get.to(() => const RecommendedLoanOffersScreen());
      await fetchDashboardData();
      return;
    }

    if (screen.contains('applicant') ||
        screen.contains('detail') ||
        screen.contains('submitted') ||
        screen.contains('lead') ||
        (action?.label?.toLowerCase().contains('submitted') ?? false)) {
      await Get.to(() => const ApplicantDetailsScreen());
      await fetchDashboardData();
      return;
    }

    if (screen.contains('loan') ||
        screen.contains('employment') ||
        screen.contains('doc')) {
      await Get.to(() => const ChooseLoanTypeScreen());
      await fetchDashboardData();
      return;
    }

    if (applicationJourney.value?.isSubmitted == true &&
        !screen.contains('status')) {
      await Get.to(() => const ApplicantDetailsScreen());
      await fetchDashboardData();
      return;
    }

    await Get.to(() => const ApplicationStatusScreen());
    await fetchDashboardData();
  }

  /// Handles "Apply for loan" action: checks KYC status first, routing to KYC flow if incomplete
  void handleApplyLoan({String featureName = 'Apply for loan'}) {
    if (!checkIsKycCompleted) {
      _openKycFlowAtStep(pendingKycStep, featureName: featureName);
    } else {
      Get.to(() => const ChooseLoanTypeScreen())
          ?.then((_) => fetchDashboardData());
    }
  }

  /// Triggered whenever any option or feature is tapped from the dashboard
  void onDashboardOptionSelected(String featureName) {
    if (featureName == 'Apply for loan' ||
        featureName == 'New Loan' ||
        featureName == 'Choose loan type') {
      handleApplyLoan(featureName: featureName);
      return;
    }
    if (featureName == 'Other loans') {
      final applyController = Get.isRegistered<ApplyLoanController>()
          ? Get.find<ApplyLoanController>()
          : Get.put(ApplyLoanController());
      applyController.isOtherLoansExpanded.value = true;
      Get.to(() => const ChooseLoanTypeScreen(expandOtherLoans: true));
      return;
    }
    if (featureName == 'Loan updates' ||
        featureName == 'Home loan Application') {
      Get.to(() => const ApplicationStatusScreen());
      return;
    }
    if (featureName == 'All Applications' ||
        featureName == 'Active applications' ||
        featureName == 'Active application') {
      Get.to(
        () => const ActiveApplicationsScreen(),
        transition: Transition.noTransition,
        duration: Duration.zero,
      );
      return;
    }
    if (featureName == 'AI eligibility') {
      Get.closeCurrentSnackbar();
      Get.snackbar(
        'Coming Soon',
        'AI eligibility feature will be available soon.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: AppColors.navy,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 14,
        duration: const Duration(seconds: 2),
        icon: const Icon(Icons.auto_awesome_rounded, color: AppColors.amber),
      );
      return;
    }
    if (featureName == 'Complete your KYC') {
      if (checkIsKycCompleted) {
        // KYC is already completed, disable tap
        return;
      }
      _openKycFlowAtStep(pendingKycStep, featureName: featureName);
      return;
    }
    if (!checkIsKycCompleted) {
      _openKycFlowAtStep(pendingKycStep, featureName: featureName);
    } else {
      if (featureName == 'CIBIL Report' || featureName == 'Credit Score') {
        Get.to(() => const CibilScoreScreen());
      } else {
        Get.to(() => FeaturePlaceholderScreen(featureTitle: featureName));
      }
    }
  }
}
