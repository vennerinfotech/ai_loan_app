/// Model for GET {{baseUrl}}/application-journey response
class ApplicationJourneyResponseModel {
  final bool? success;
  final int? statusCode;
  final String? message;
  final ApplicationJourneyData? data;
  final dynamic errors;

  const ApplicationJourneyResponseModel({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.errors,
  });

  factory ApplicationJourneyResponseModel.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    return ApplicationJourneyResponseModel(
      success: _parseBool(json['success']),
      statusCode: _parseInt(json['status_code']),
      message: json['message']?.toString(),
      data: rawData is Map
          ? ApplicationJourneyData.fromJson(Map<String, dynamic>.from(rawData))
          : null,
      errors: json['errors'],
    );
  }

  Map<String, dynamic> toJson() => {
    if (success != null) 'success': success,
    if (statusCode != null) 'status_code': statusCode,
    if (message != null) 'message': message,
    if (data != null) 'data': data!.toJson(),
    if (errors != null) 'errors': errors,
  };
}

class ApplicationJourneyData {
  final ApplicationJourneyHeader? header;
  final int? currentStep;
  final num? progressPercent;
  final bool? isSubmitted;
  final bool? hasCoApplicant;
  final String? coApplicantStatus;
  final String? activeStep;
  final bool? showLoanSteps;
  final ApplicationJourneySummary? summary;
  final List<ApplicationJourneyStep> steps;
  final ApplicationJourneyNextAction? nextAction;
  final ApplicationJourneyFooter? footer;
  final List<ApplicationJourneyKycDocument> kycDocuments;
  final ApplicationJourneyCoApplicants? coApplicants;
  final ApplicationJourneyLatestLead? latestLead;

  const ApplicationJourneyData({
    this.header,
    this.currentStep,
    this.progressPercent,
    this.isSubmitted,
    this.hasCoApplicant,
    this.coApplicantStatus,
    this.activeStep,
    this.showLoanSteps,
    this.summary,
    this.steps = const [],
    this.nextAction,
    this.footer,
    this.kycDocuments = const [],
    this.coApplicants,
    this.latestLead,
  });

  factory ApplicationJourneyData.fromJson(Map<String, dynamic> json) {
    return ApplicationJourneyData(
      header: json['header'] is Map
          ? ApplicationJourneyHeader.fromJson(
              Map<String, dynamic>.from(json['header']),
            )
          : null,
      currentStep: _parseInt(json['current_step']),
      progressPercent: _parseNum(json['progress_percent']),
      isSubmitted: _parseBool(json['is_submitted']),
      hasCoApplicant: _parseBool(json['has_co_applicant']),
      coApplicantStatus: json['co_applicant_status']?.toString(),
      activeStep: json['active_step']?.toString(),
      showLoanSteps: _parseBool(json['show_loan_steps']),
      summary: json['summary'] is Map
          ? ApplicationJourneySummary.fromJson(
              Map<String, dynamic>.from(json['summary']),
            )
          : null,
      steps: _parseList(
        json['steps'],
        (m) => ApplicationJourneyStep.fromJson(m),
      ),
      nextAction: json['next_action'] is Map
          ? ApplicationJourneyNextAction.fromJson(
              Map<String, dynamic>.from(json['next_action']),
            )
          : null,
      footer: json['footer'] is Map
          ? ApplicationJourneyFooter.fromJson(
              Map<String, dynamic>.from(json['footer']),
            )
          : null,
      kycDocuments: _parseList(
        json['kyc_documents'],
        (m) => ApplicationJourneyKycDocument.fromJson(m),
      ),
      coApplicants: json['co_applicants'] is Map
          ? ApplicationJourneyCoApplicants.fromJson(
              Map<String, dynamic>.from(json['co_applicants']),
            )
          : null,
      latestLead: json['latest_lead'] is Map
          ? ApplicationJourneyLatestLead.fromJson(
              Map<String, dynamic>.from(json['latest_lead']),
            )
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    if (header != null) 'header': header!.toJson(),
    if (currentStep != null) 'current_step': currentStep,
    if (progressPercent != null) 'progress_percent': progressPercent,
    if (isSubmitted != null) 'is_submitted': isSubmitted,
    if (hasCoApplicant != null) 'has_co_applicant': hasCoApplicant,
    if (coApplicantStatus != null) 'co_applicant_status': coApplicantStatus,
    if (activeStep != null) 'active_step': activeStep,
    if (showLoanSteps != null) 'show_loan_steps': showLoanSteps,
    if (summary != null) 'summary': summary!.toJson(),
    'steps': steps.map((e) => e.toJson()).toList(),
    if (nextAction != null) 'next_action': nextAction!.toJson(),
    if (footer != null) 'footer': footer!.toJson(),
    'kyc_documents': kycDocuments.map((e) => e.toJson()).toList(),
    if (coApplicants != null) 'co_applicants': coApplicants!.toJson(),
    if (latestLead != null) 'latest_lead': latestLead!.toJson(),
  };
}

class ApplicationJourneyHeader {
  final String? tag;
  final String? title;
  final num? progressPercent;
  final String? progressLabel;

  const ApplicationJourneyHeader({
    this.tag,
    this.title,
    this.progressPercent,
    this.progressLabel,
  });

  factory ApplicationJourneyHeader.fromJson(Map<String, dynamic> json) {
    return ApplicationJourneyHeader(
      tag: json['tag']?.toString(),
      title: json['title']?.toString(),
      progressPercent: _parseNum(json['progress_percent']),
      progressLabel: json['progress_label']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    if (tag != null) 'tag': tag,
    if (title != null) 'title': title,
    if (progressPercent != null) 'progress_percent': progressPercent,
    if (progressLabel != null) 'progress_label': progressLabel,
  };
}

class ApplicationJourneySummary {
  final int? totalSteps;
  final int? completedSteps;
  final int? pendingSteps;
  final String? activeStepKey;
  final String? activeStepTitle;
  final bool? hasRejection;
  final List<dynamic> rejectedSteps;

  const ApplicationJourneySummary({
    this.totalSteps,
    this.completedSteps,
    this.pendingSteps,
    this.activeStepKey,
    this.activeStepTitle,
    this.hasRejection,
    this.rejectedSteps = const [],
  });

  factory ApplicationJourneySummary.fromJson(Map<String, dynamic> json) {
    return ApplicationJourneySummary(
      totalSteps: _parseInt(json['total_steps']),
      completedSteps: _parseInt(json['completed_steps']),
      pendingSteps: _parseInt(json['pending_steps']),
      activeStepKey: json['active_step_key']?.toString(),
      activeStepTitle: json['active_step_title']?.toString(),
      hasRejection: _parseBool(json['has_rejection']),
      rejectedSteps: json['rejected_steps'] is List
          ? List<dynamic>.from(json['rejected_steps'] as List)
          : const [],
    );
  }

  Map<String, dynamic> toJson() => {
    if (totalSteps != null) 'total_steps': totalSteps,
    if (completedSteps != null) 'completed_steps': completedSteps,
    if (pendingSteps != null) 'pending_steps': pendingSteps,
    if (activeStepKey != null) 'active_step_key': activeStepKey,
    if (activeStepTitle != null) 'active_step_title': activeStepTitle,
    if (hasRejection != null) 'has_rejection': hasRejection,
    'rejected_steps': rejectedSteps,
  };
}

class ApplicationJourneyStep {
  final String? key;
  final String? title;
  final String? icon;
  final String? status;
  final bool? isCompleted;
  final int? stepNumber;
  final String? stepLabel;
  final String? description;
  final bool? isCoApplicantStep;
  final bool? isActive;
  final bool? isRejected;
  final int? completedSubSteps;
  final int? totalSubSteps;
  final List<ApplicationJourneySubStep> subSteps;
  final ApplicationJourneyCoApplicantRef? coApplicant;
  final ApplicationJourneyStepLead? lead;

  const ApplicationJourneyStep({
    this.key,
    this.title,
    this.icon,
    this.status,
    this.isCompleted,
    this.stepNumber,
    this.stepLabel,
    this.description,
    this.isCoApplicantStep,
    this.isActive,
    this.isRejected,
    this.completedSubSteps,
    this.totalSubSteps,
    this.subSteps = const [],
    this.coApplicant,
    this.lead,
  });

  bool get completed =>
      isCompleted == true || status?.toLowerCase() == 'completed';

  bool get active =>
      isActive == true ||
      status?.toLowerCase() == 'active' ||
      status?.toLowerCase() == 'in_progress';

  bool get rejected =>
      isRejected == true || status?.toLowerCase() == 'rejected';

  factory ApplicationJourneyStep.fromJson(Map<String, dynamic> json) {
    return ApplicationJourneyStep(
      key: json['key']?.toString(),
      title: json['title']?.toString(),
      icon: json['icon']?.toString(),
      status: json['status']?.toString(),
      isCompleted: _parseBool(json['is_completed']),
      stepNumber: _parseInt(json['step_number']),
      stepLabel: json['step_label']?.toString(),
      description: json['description']?.toString(),
      isCoApplicantStep: _parseBool(json['is_co_applicant_step']),
      isActive: _parseBool(json['is_active']),
      isRejected: _parseBool(json['is_rejected']),
      completedSubSteps: _parseInt(json['completed_sub_steps']),
      totalSubSteps: _parseInt(json['total_sub_steps']),
      subSteps: _parseList(
        json['sub_steps'],
        (m) => ApplicationJourneySubStep.fromJson(m),
      ),
      coApplicant: json['co_applicant'] is Map
          ? ApplicationJourneyCoApplicantRef.fromJson(
              Map<String, dynamic>.from(json['co_applicant']),
            )
          : null,
      lead: json['lead'] is Map
          ? ApplicationJourneyStepLead.fromJson(
              Map<String, dynamic>.from(json['lead']),
            )
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    if (key != null) 'key': key,
    if (title != null) 'title': title,
    if (icon != null) 'icon': icon,
    if (status != null) 'status': status,
    if (isCompleted != null) 'is_completed': isCompleted,
    if (stepNumber != null) 'step_number': stepNumber,
    if (stepLabel != null) 'step_label': stepLabel,
    if (description != null) 'description': description,
    if (isCoApplicantStep != null) 'is_co_applicant_step': isCoApplicantStep,
    if (isActive != null) 'is_active': isActive,
    if (isRejected != null) 'is_rejected': isRejected,
    if (completedSubSteps != null) 'completed_sub_steps': completedSubSteps,
    if (totalSubSteps != null) 'total_sub_steps': totalSubSteps,
    'sub_steps': subSteps.map((e) => e.toJson()).toList(),
    if (coApplicant != null) 'co_applicant': coApplicant!.toJson(),
    if (lead != null) 'lead': lead!.toJson(),
  };
}

class ApplicationJourneySubStep {
  final String? key;
  final String? title;
  final String? status;
  final bool? isCompleted;

  const ApplicationJourneySubStep({
    this.key,
    this.title,
    this.status,
    this.isCompleted,
  });

  bool get completed =>
      isCompleted == true || status?.toLowerCase() == 'completed';

  bool get active =>
      status?.toLowerCase() == 'active' ||
      status?.toLowerCase() == 'in_progress';

  factory ApplicationJourneySubStep.fromJson(Map<String, dynamic> json) {
    return ApplicationJourneySubStep(
      key: json['key']?.toString(),
      title: json['title']?.toString(),
      status: json['status']?.toString(),
      isCompleted: _parseBool(json['is_completed']),
    );
  }

  Map<String, dynamic> toJson() => {
    if (key != null) 'key': key,
    if (title != null) 'title': title,
    if (status != null) 'status': status,
    if (isCompleted != null) 'is_completed': isCompleted,
  };
}

class ApplicationJourneyCoApplicantRef {
  final int? id;
  final String? name;
  final String? relationship;

  const ApplicationJourneyCoApplicantRef({
    this.id,
    this.name,
    this.relationship,
  });

  factory ApplicationJourneyCoApplicantRef.fromJson(Map<String, dynamic> json) {
    return ApplicationJourneyCoApplicantRef(
      id: _parseInt(json['id']),
      name: json['name']?.toString(),
      relationship: json['relationship']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    if (name != null) 'name': name,
    if (relationship != null) 'relationship': relationship,
  };
}

class ApplicationJourneyStepLead {
  final int? id;
  final String? loanApplicationNumber;
  final String? status;
  final String? statusLabel;
  final bool? isClosed;

  const ApplicationJourneyStepLead({
    this.id,
    this.loanApplicationNumber,
    this.status,
    this.statusLabel,
    this.isClosed,
  });

  factory ApplicationJourneyStepLead.fromJson(Map<String, dynamic> json) {
    return ApplicationJourneyStepLead(
      id: _parseInt(json['id']),
      loanApplicationNumber: json['loan_application_number']?.toString(),
      status: json['status']?.toString(),
      statusLabel: json['status_label']?.toString(),
      isClosed: _parseBool(json['is_closed']),
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    if (loanApplicationNumber != null)
      'loan_application_number': loanApplicationNumber,
    if (status != null) 'status': status,
    if (statusLabel != null) 'status_label': statusLabel,
    if (isClosed != null) 'is_closed': isClosed,
  };
}

class ApplicationJourneyNextAction {
  final String? screen;
  final String? label;
  final String? endpoint;
  final int? coApplicantId;

  const ApplicationJourneyNextAction({
    this.screen,
    this.label,
    this.endpoint,
    this.coApplicantId,
  });

  factory ApplicationJourneyNextAction.fromJson(Map<String, dynamic> json) {
    return ApplicationJourneyNextAction(
      screen: json['screen']?.toString(),
      label: json['label']?.toString(),
      endpoint: json['endpoint']?.toString(),
      coApplicantId: _parseInt(json['co_applicant_id']),
    );
  }

  Map<String, dynamic> toJson() => {
    if (screen != null) 'screen': screen,
    if (label != null) 'label': label,
    if (endpoint != null) 'endpoint': endpoint,
    if (coApplicantId != null) 'co_applicant_id': coApplicantId,
  };
}

class ApplicationJourneyFooter {
  final String? type;
  final String? message;

  const ApplicationJourneyFooter({this.type, this.message});

  factory ApplicationJourneyFooter.fromJson(Map<String, dynamic> json) {
    return ApplicationJourneyFooter(
      type: json['type']?.toString(),
      message: json['message']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    if (type != null) 'type': type,
    if (message != null) 'message': message,
  };
}

class ApplicationJourneyKycDocument {
  final String? key;
  final String? title;
  final String? status;
  final String? statusLabel;
  final bool? isUploaded;

  const ApplicationJourneyKycDocument({
    this.key,
    this.title,
    this.status,
    this.statusLabel,
    this.isUploaded,
  });

  factory ApplicationJourneyKycDocument.fromJson(Map<String, dynamic> json) {
    return ApplicationJourneyKycDocument(
      key: json['key']?.toString(),
      title: json['title']?.toString(),
      status: json['status']?.toString(),
      statusLabel: json['status_label']?.toString(),
      isUploaded: _parseBool(json['is_uploaded']),
    );
  }

  Map<String, dynamic> toJson() => {
    if (key != null) 'key': key,
    if (title != null) 'title': title,
    if (status != null) 'status': status,
    if (statusLabel != null) 'status_label': statusLabel,
    if (isUploaded != null) 'is_uploaded': isUploaded,
  };
}

class ApplicationJourneyCoApplicants {
  final int? total;
  final int? trackedCoApplicantId;
  final String? listEndpoint;
  final String? addEndpoint;
  final List<ApplicationJourneyCoApplicantItem> items;

  const ApplicationJourneyCoApplicants({
    this.total,
    this.trackedCoApplicantId,
    this.listEndpoint,
    this.addEndpoint,
    this.items = const [],
  });

  factory ApplicationJourneyCoApplicants.fromJson(Map<String, dynamic> json) {
    return ApplicationJourneyCoApplicants(
      total: _parseInt(json['total']),
      trackedCoApplicantId: _parseInt(json['tracked_co_applicant_id']),
      listEndpoint: json['list_endpoint']?.toString(),
      addEndpoint: json['add_endpoint']?.toString(),
      items: _parseList(
        json['items'],
        (m) => ApplicationJourneyCoApplicantItem.fromJson(m),
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    if (total != null) 'total': total,
    if (trackedCoApplicantId != null)
      'tracked_co_applicant_id': trackedCoApplicantId,
    if (listEndpoint != null) 'list_endpoint': listEndpoint,
    if (addEndpoint != null) 'add_endpoint': addEndpoint,
    'items': items.map((e) => e.toJson()).toList(),
  };
}

class ApplicationJourneyCoApplicantItem {
  final int? id;
  final String? name;
  final String? relationship;
  final String? applicantType;
  final String? employmentType;
  final String? phone;
  final bool? isTrackedInStepper;
  final String? status;
  final String? statusLabel;
  final bool? isCompleted;
  final num? progressPercent;
  final ApplicationJourneyCoAppIdentityStatus? identity;
  final ApplicationJourneyCoAppPanStatus? pan;
  final ApplicationJourneyNextAction? resumeAction;
  final String? detailsEndpoint;
  final String? documentsEndpoint;
  final String? createdAt;

  const ApplicationJourneyCoApplicantItem({
    this.id,
    this.name,
    this.relationship,
    this.applicantType,
    this.employmentType,
    this.phone,
    this.isTrackedInStepper,
    this.status,
    this.statusLabel,
    this.isCompleted,
    this.progressPercent,
    this.identity,
    this.pan,
    this.resumeAction,
    this.detailsEndpoint,
    this.documentsEndpoint,
    this.createdAt,
  });

  factory ApplicationJourneyCoApplicantItem.fromJson(
    Map<String, dynamic> json,
  ) {
    return ApplicationJourneyCoApplicantItem(
      id: _parseInt(json['id']),
      name: json['name']?.toString(),
      relationship: json['relationship']?.toString(),
      applicantType: json['applicant_type']?.toString(),
      employmentType: json['employment_type']?.toString(),
      phone: json['phone']?.toString(),
      isTrackedInStepper: _parseBool(json['is_tracked_in_stepper']),
      status: json['status']?.toString(),
      statusLabel: json['status_label']?.toString(),
      isCompleted: _parseBool(json['is_completed']),
      progressPercent: _parseNum(json['progress_percent']),
      identity: json['identity'] is Map
          ? ApplicationJourneyCoAppIdentityStatus.fromJson(
              Map<String, dynamic>.from(json['identity']),
            )
          : null,
      pan: json['pan'] is Map
          ? ApplicationJourneyCoAppPanStatus.fromJson(
              Map<String, dynamic>.from(json['pan']),
            )
          : null,
      resumeAction: json['resume_action'] is Map
          ? ApplicationJourneyNextAction.fromJson(
              Map<String, dynamic>.from(json['resume_action']),
            )
          : null,
      detailsEndpoint: json['details_endpoint']?.toString(),
      documentsEndpoint: json['documents_endpoint']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    if (name != null) 'name': name,
    if (relationship != null) 'relationship': relationship,
    if (applicantType != null) 'applicant_type': applicantType,
    if (employmentType != null) 'employment_type': employmentType,
    if (phone != null) 'phone': phone,
    if (isTrackedInStepper != null) 'is_tracked_in_stepper': isTrackedInStepper,
    if (status != null) 'status': status,
    if (statusLabel != null) 'status_label': statusLabel,
    if (isCompleted != null) 'is_completed': isCompleted,
    if (progressPercent != null) 'progress_percent': progressPercent,
    if (identity != null) 'identity': identity!.toJson(),
    if (pan != null) 'pan': pan!.toJson(),
    if (resumeAction != null) 'resume_action': resumeAction!.toJson(),
    if (detailsEndpoint != null) 'details_endpoint': detailsEndpoint,
    if (documentsEndpoint != null) 'documents_endpoint': documentsEndpoint,
    if (createdAt != null) 'created_at': createdAt,
  };
}

class ApplicationJourneyCoAppIdentityStatus {
  final bool? aadhaarNumberAdded;
  final bool? aadhaarUploaded;
  final String? status;

  const ApplicationJourneyCoAppIdentityStatus({
    this.aadhaarNumberAdded,
    this.aadhaarUploaded,
    this.status,
  });

  factory ApplicationJourneyCoAppIdentityStatus.fromJson(
    Map<String, dynamic> json,
  ) {
    return ApplicationJourneyCoAppIdentityStatus(
      aadhaarNumberAdded: _parseBool(json['aadhaar_number_added']),
      aadhaarUploaded: _parseBool(json['aadhaar_uploaded']),
      status: json['status']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    if (aadhaarNumberAdded != null) 'aadhaar_number_added': aadhaarNumberAdded,
    if (aadhaarUploaded != null) 'aadhaar_uploaded': aadhaarUploaded,
    if (status != null) 'status': status,
  };
}

class ApplicationJourneyCoAppPanStatus {
  final bool? panNumberAdded;
  final bool? panUploaded;
  final String? status;

  const ApplicationJourneyCoAppPanStatus({
    this.panNumberAdded,
    this.panUploaded,
    this.status,
  });

  factory ApplicationJourneyCoAppPanStatus.fromJson(Map<String, dynamic> json) {
    return ApplicationJourneyCoAppPanStatus(
      panNumberAdded: _parseBool(json['pan_number_added']),
      panUploaded: _parseBool(json['pan_uploaded']),
      status: json['status']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    if (panNumberAdded != null) 'pan_number_added': panNumberAdded,
    if (panUploaded != null) 'pan_uploaded': panUploaded,
    if (status != null) 'status': status,
  };
}

class ApplicationJourneyLatestLead {
  final int? id;
  final String? loanType;
  final num? loanAmount;
  final String? employmentType;
  final String? status;
  final String? createdAt;
  final String? loanApplicationNumber;
  final String? statusLabel;
  final String? bankName;
  final String? detailsEndpoint;

  const ApplicationJourneyLatestLead({
    this.id,
    this.loanType,
    this.loanAmount,
    this.employmentType,
    this.status,
    this.createdAt,
    this.loanApplicationNumber,
    this.statusLabel,
    this.bankName,
    this.detailsEndpoint,
  });

  factory ApplicationJourneyLatestLead.fromJson(Map<String, dynamic> json) {
    return ApplicationJourneyLatestLead(
      id: _parseInt(json['id']),
      loanType: json['loan_type']?.toString(),
      loanAmount: _parseNum(json['loan_amount']),
      employmentType: json['employment_type']?.toString(),
      status: json['status']?.toString(),
      createdAt: json['created_at']?.toString(),
      loanApplicationNumber: json['loan_application_number']?.toString(),
      statusLabel: json['status_label']?.toString(),
      bankName: json['bank_name']?.toString(),
      detailsEndpoint: json['details_endpoint']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    if (loanType != null) 'loan_type': loanType,
    if (loanAmount != null) 'loan_amount': loanAmount,
    if (employmentType != null) 'employment_type': employmentType,
    if (status != null) 'status': status,
    if (createdAt != null) 'created_at': createdAt,
    if (loanApplicationNumber != null)
      'loan_application_number': loanApplicationNumber,
    if (statusLabel != null) 'status_label': statusLabel,
    if (bankName != null) 'bank_name': bankName,
    if (detailsEndpoint != null) 'details_endpoint': detailsEndpoint,
  };
}

int? _parseInt(dynamic val) {
  if (val == null) return null;
  if (val is int) return val;
  if (val is num) return val.toInt();
  return int.tryParse(val.toString());
}

num? _parseNum(dynamic val) {
  if (val == null) return null;
  if (val is num) return val;
  return num.tryParse(val.toString());
}

bool? _parseBool(dynamic val) {
  if (val == null) return null;
  if (val is bool) return val;
  if (val is num) return val != 0;
  final s = val.toString().trim().toLowerCase();
  if (s == 'true' || s == '1') return true;
  if (s == 'false' || s == '0') return false;
  return null;
}

List<T> _parseList<T>(
  dynamic raw,
  T Function(Map<String, dynamic>) fromJson,
) {
  if (raw is! List) return const [];
  return raw
      .whereType<Map>()
      .map((item) => fromJson(Map<String, dynamic>.from(item)))
      .toList();
}
