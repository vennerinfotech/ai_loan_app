import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../models/application_journey_model.dart';
import '../services/api_service.dart';
import '../services/session_manager.dart';
import 'dashboard_controller.dart';
import '../screens/main_nav_screen.dart';

enum ApplicationStepStatus { done, inProgress, rejected, pending }

/// Controller managing the Application Status Screen state (GET /application-journey)
class ApplicationStatusController extends GetxController {
  final isLoading = false.obs;
  final applicationJourney = Rxn<ApplicationJourneyData>();
  final userName = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _loadUserName();
    fetchApplicationJourney();
  }

  Future<void> _loadUserName() async {
    if (Get.isRegistered<DashboardController>()) {
      final dashName = Get.find<DashboardController>().userName.value.trim();
      if (dashName.isNotEmpty) {
        userName.value = dashName;
        return;
      }
    }
    final localName = (await SessionManager.getUserName()).trim();
    if (localName.isNotEmpty) {
      userName.value = localName;
    }
  }

  /// Fetches journey data from GET {{baseUrl}}/application-journey
  Future<void> fetchApplicationJourney() async {
    isLoading.value = true;
    try {
      final res = await ApiService.getApplicationJourney();
      if (res['success'] == true || res['status_code'] == 200) {
        final model = ApplicationJourneyResponseModel.fromJson(res);
        if (model.data != null) {
          applicationJourney.value = model.data;
          if (Get.isRegistered<DashboardController>()) {
            Get.find<DashboardController>().applicationJourney.value =
                model.data;
          }
        }
      } else {
        debugPrint('Notice in fetchApplicationJourney: ${res['message']}');
      }
    } catch (e) {
      debugPrint('Error in fetchApplicationJourney: $e');
    } finally {
      isLoading.value = false;
    }
  }

  List<ApplicationJourneyStep> get steps =>
      applicationJourney.value?.steps ?? const [];

  bool get shouldShowLoanSteps =>
      applicationJourney.value?.showLoanSteps != false && steps.isNotEmpty;

  int get totalSteps =>
      applicationJourney.value?.summary?.totalSteps ?? steps.length;

  int get completedStepsCount =>
      applicationJourney.value?.summary?.completedSteps ??
      steps.where((s) => s.completed).length;

  /// Top-right reference badge text from latest lead (e.g. HL-2026-00102 or #1)
  String get leadBadgeText {
    final lead = applicationJourney.value?.latestLead;
    if (lead == null) return '';
    if (lead.loanApplicationNumber?.isNotEmpty == true) {
      return lead.loanApplicationNumber!;
    }
    if (lead.id != null) {
      return '#${lead.id}';
    }
    return '';
  }

  /// Formatted loan amount (e.g. ₹25,00,000) directly from latest_lead
  String get formattedLoanAmount {
    final amount = applicationJourney.value?.latestLead?.loanAmount;
    if (amount == null) return '';
    final formatter = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }

  /// Hero card subtitle from latest lead details or user name
  String get heroSubtitle {
    final lead = applicationJourney.value?.latestLead;
    if (lead != null) {
      final parts = [
        if (lead.loanType?.isNotEmpty == true) lead.loanType!,
        if (lead.employmentType?.isNotEmpty == true) lead.employmentType!,
        if (lead.bankName?.isNotEmpty == true) lead.bankName!,
      ];
      if (parts.isNotEmpty) return parts.join(' • ');
    }
    return userName.value;
  }

  /// Right-hand sub-row label under segmented progress bar
  String get activeStepLabel {
    final journey = applicationJourney.value;
    if (journey == null) return '';
    final activeTitle = journey.summary?.activeStepTitle?.trim() ?? '';
    if (activeTitle.isNotEmpty) return 'Now: $activeTitle';
    return journey.header?.progressLabel ?? '';
  }

  ApplicationStepStatus stepStatusFor(ApplicationJourneyStep step) {
    if (step.rejected) return ApplicationStepStatus.rejected;
    if (step.completed) return ApplicationStepStatus.done;
    if (step.active) return ApplicationStepStatus.inProgress;
    return ApplicationStepStatus.pending;
  }

  Future<void> handleBottomCta() async {
    final nextAction = applicationJourney.value?.nextAction;
    if (nextAction != null && Get.isRegistered<DashboardController>()) {
      await Get.find<DashboardController>().handleJourneyNextAction(
        nextAction,
      );
      await fetchApplicationJourney();
      return;
    }
    if (applicationJourney.value?.showLoanSteps == false &&
        Get.isRegistered<DashboardController>()) {
      Get.find<DashboardController>().handleApplyLoan();
      return;
    }
    Get.offAll(() => const MainNavScreen());
  }
}
