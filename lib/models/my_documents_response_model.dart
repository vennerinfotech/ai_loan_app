import 'add_co_applicant_model.dart' show CoAppDocumentAccess;

/// Model representing GET {{base_url}}/my-documents response data.
/// Clean entity without status_code, success, message, or errors.
class MyDocumentsResponseData {
  final MyDocumentsUser? user;
  final MyDocumentItem? document;
  final List<MyDocumentsApplicantDocument> applicantDocuments;
  final List<MyDocumentsLoanApplication> loanApplications;

  MyDocumentsResponseData({
    this.user,
    this.document,
    this.applicantDocuments = const [],
    this.loanApplications = const [],
  });

  factory MyDocumentsResponseData.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> data =
        (json['data'] != null && json['data'] is Map<String, dynamic>)
        ? json['data'] as Map<String, dynamic>
        : json;

    return MyDocumentsResponseData(
      user: data['user'] is Map
          ? MyDocumentsUser.fromJson(Map<String, dynamic>.from(data['user']))
          : null,
      document: data['document'] is Map
          ? MyDocumentItem.fromJson(Map<String, dynamic>.from(data['document']))
          : null,
      applicantDocuments: data['applicant_documents'] is List
          ? (data['applicant_documents'] as List)
                .whereType<Map>()
                .map(
                  (e) => MyDocumentsApplicantDocument.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList()
          : const [],
      loanApplications: data['leads'] is List
          ? (data['leads'] as List)
                .whereType<Map>()
                .map(
                  (e) => MyDocumentsLoanApplication.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson() => {
    if (user != null) 'user': user!.toJson(),
    if (document != null) 'document': document!.toJson(),
    'applicant_documents': applicantDocuments.map((e) => e.toJson()).toList(),
    'leads': loanApplications.map((e) => e.toJson()).toList(),
  };
}

class MyDocumentsUser {
  final int? id;
  final String? name;
  final String? phone;
  final String? email;
  final String? profilePhotoUrl;

  MyDocumentsUser({
    this.id,
    this.name,
    this.phone,
    this.email,
    this.profilePhotoUrl,
  });

  factory MyDocumentsUser.fromJson(Map<String, dynamic> json) {
    return MyDocumentsUser(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? ''),
      name: json['name']?.toString(),
      phone: json['phone']?.toString(),
      email: json['email']?.toString(),
      profilePhotoUrl: json['profile_photo_url']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    if (name != null) 'name': name,
    if (phone != null) 'phone': phone,
    if (email != null) 'email': email,
    if (profilePhotoUrl != null) 'profile_photo_url': profilePhotoUrl,
  };
}

class MyDocumentItem {
  final int? id;
  final dynamic userId;
  final dynamic customerId;
  final String? customerName;
  final String? aadharCardNumber;
  final String? aadhaarStatus;
  final String? aadhaarRejectReason;
  final String? panCardNumber;
  final String? panStatus;
  final String? panRejectReason;
  final dynamic cibilScore;
  final String? createdAt;
  final String? updatedAt;

  MyDocumentItem({
    this.id,
    this.userId,
    this.customerId,
    this.customerName,
    this.aadharCardNumber,
    this.aadhaarStatus,
    this.aadhaarRejectReason,
    this.panCardNumber,
    this.panStatus,
    this.panRejectReason,
    this.cibilScore,
    this.createdAt,
    this.updatedAt,
  });

  factory MyDocumentItem.fromJson(Map<String, dynamic> json) {
    return MyDocumentItem(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? ''),
      userId: json['user_id'],
      customerId: json['customer_id'],
      customerName: json['customer_name']?.toString(),
      aadharCardNumber: json['aadhar_card_number']?.toString(),
      aadhaarStatus: json['aadhaar_status']?.toString(),
      aadhaarRejectReason: json['aadhaar_reject_reason']?.toString(),
      panCardNumber: json['pan_card_number']?.toString(),
      panStatus: json['pan_status']?.toString(),
      panRejectReason: json['pan_reject_reason']?.toString(),
      cibilScore: json['cibil_score'],
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    if (userId != null) 'user_id': userId,
    if (customerId != null) 'customer_id': customerId,
    if (customerName != null) 'customer_name': customerName,
    if (aadharCardNumber != null) 'aadhar_card_number': aadharCardNumber,
    if (aadhaarStatus != null) 'aadhaar_status': aadhaarStatus,
    if (aadhaarRejectReason != null)
      'aadhaar_reject_reason': aadhaarRejectReason,
    if (panCardNumber != null) 'pan_card_number': panCardNumber,
    if (panStatus != null) 'pan_status': panStatus,
    if (panRejectReason != null) 'pan_reject_reason': panRejectReason,
    if (cibilScore != null) 'cibil_score': cibilScore,
    if (createdAt != null) 'created_at': createdAt,
    if (updatedAt != null) 'updated_at': updatedAt,
  };
}

class MyDocumentsApplicantDocument {
  final String? key;
  final String? title;
  final String? numberMasked;
  final String? status;
  final String? verificationStatus;
  final dynamic cibilScore;
  final List<MyDocumentFileItem> files;

  MyDocumentsApplicantDocument({
    this.key,
    this.title,
    this.numberMasked,
    this.status,
    this.verificationStatus,
    this.cibilScore,
    this.files = const [],
  });

  factory MyDocumentsApplicantDocument.fromJson(Map<String, dynamic> json) {
    return MyDocumentsApplicantDocument(
      key: json['key']?.toString(),
      title: json['title']?.toString(),
      numberMasked: json['number_masked']?.toString(),
      status: json['status']?.toString(),
      verificationStatus: json['verification_status']?.toString(),
      cibilScore: json['cibil_score'],
      files: json['files'] is List
          ? (json['files'] as List)
                .whereType<Map>()
                .map(
                  (e) => MyDocumentFileItem.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson() => {
    if (key != null) 'key': key,
    if (title != null) 'title': title,
    if (numberMasked != null) 'number_masked': numberMasked,
    if (status != null) 'status': status,
    if (verificationStatus != null) 'verification_status': verificationStatus,
    if (cibilScore != null) 'cibil_score': cibilScore,
    'files': files.map((e) => e.toJson()).toList(),
  };
}

class MyDocumentFileItem {
  final int? index;
  final String? docKey;
  final String? side;
  final String? name;
  final String? status;
  final String? url;
  final String? extension;
  final bool isImage;

  MyDocumentFileItem({
    this.index,
    this.docKey,
    this.side,
    this.name,
    this.status,
    this.url,
    this.extension,
    this.isImage = true,
  });

  factory MyDocumentFileItem.fromJson(Map<String, dynamic> json) {
    return MyDocumentFileItem(
      index: json['index'] is int
          ? json['index']
          : int.tryParse(json['index']?.toString() ?? ''),
      docKey: json['doc_key']?.toString(),
      side: json['side']?.toString(),
      name: json['name']?.toString(),
      status: json['status']?.toString(),
      url: json['url']?.toString(),
      extension: json['extension']?.toString(),
      isImage: json['is_image'] is bool
          ? json['is_image'] as bool
          : (json['is_image']?.toString() == 'true'),
    );
  }

  Map<String, dynamic> toJson() => {
    if (index != null) 'index': index,
    if (docKey != null) 'doc_key': docKey,
    if (side != null) 'side': side,
    if (name != null) 'name': name,
    if (status != null) 'status': status,
    if (url != null) 'url': url,
    if (extension != null) 'extension': extension,
    'is_image': isImage,
  };
}

class MyDocumentsLoanApplication {
  final int? id;
  final String? title;
  final String? displayTitle;
  final String? loanType;
  final dynamic loanAmount;
  final String? employmentType;
  final String? status;
  final String? appliedAt;
  final List<MyDocumentsNestedDocument> documents;
  final List<MyDocumentsNestedCoApplicant> coApplicants;

  MyDocumentsLoanApplication({
    this.id,
    this.title,
    this.displayTitle,
    this.loanType,
    this.loanAmount,
    this.employmentType,
    this.status,
    this.appliedAt,
    this.documents = const [],
    this.coApplicants = const [],
  });

  factory MyDocumentsLoanApplication.fromJson(Map<String, dynamic> json) {
    return MyDocumentsLoanApplication(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? ''),
      title: json['title']?.toString(),
      displayTitle: json['display_title']?.toString(),
      loanType: json['loan_type']?.toString(),
      loanAmount: json['loan_amount'],
      employmentType: json['employment_type']?.toString(),
      status: json['status']?.toString(),
      appliedAt: json['applied_at']?.toString(),
      documents: json['uploaded_documents'] is List
          ? (json['uploaded_documents'] as List)
                .whereType<Map>()
                .map(
                  (e) => MyDocumentsNestedDocument.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList()
          : const [],
      coApplicants: json['co_applicants'] is List
          ? (json['co_applicants'] as List)
                .whereType<Map>()
                .map(
                  (e) => MyDocumentsNestedCoApplicant.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    if (title != null) 'title': title,
    if (displayTitle != null) 'display_title': displayTitle,
    if (loanType != null) 'loan_type': loanType,
    if (loanAmount != null) 'loan_amount': loanAmount,
    if (employmentType != null) 'employment_type': employmentType,
    if (status != null) 'status': status,
    if (appliedAt != null) 'applied_at': appliedAt,
    'uploaded_documents': documents.map((e) => e.toJson()).toList(),
    'co_applicants': coApplicants.map((e) => e.toJson()).toList(),
  };
}

class MyDocumentsNestedDocument {
  final String? key;
  final String? label;
  final String? status;
  final bool uploaded;
  final List<MyDocumentFileItem> files;

  MyDocumentsNestedDocument({
    this.key,
    this.label,
    this.status,
    this.uploaded = true,
    this.files = const [],
  });

  factory MyDocumentsNestedDocument.fromJson(Map<String, dynamic> json) {
    return MyDocumentsNestedDocument(
      key: json['key']?.toString(),
      label: json['label']?.toString(),
      status: json['status']?.toString(),
      uploaded: json['uploaded'] is bool
          ? json['uploaded'] as bool
          : (json['uploaded']?.toString() != 'false'),
      files: json['files'] is List
          ? (json['files'] as List)
                .whereType<Map>()
                .map(
                  (e) => MyDocumentFileItem.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson() => {
    if (key != null) 'key': key,
    if (label != null) 'label': label,
    if (status != null) 'status': status,
    'uploaded': uploaded,
    'files': files.map((e) => e.toJson()).toList(),
  };
}

class MyDocumentsNestedCoApplicant {
  final int? id;
  final String? name;
  final String? displayLabel;
  final String? relationship;
  final String? phone;
  final String? email;
  final String? applicantType;
  final String? employmentType;
  final String? aadhaarNumberMasked;
  final String? panNumberMasked;
  final String? profileImageUrl;
  final String? addedAt;
  final CoAppDocumentAccess? documentAccess;
  final List<MyDocumentsNestedDocument> documents;
  final String? detailsEndpoint;

  MyDocumentsNestedCoApplicant({
    this.id,
    this.name,
    this.displayLabel,
    this.relationship,
    this.phone,
    this.email,
    this.applicantType,
    this.employmentType,
    this.aadhaarNumberMasked,
    this.panNumberMasked,
    this.profileImageUrl,
    this.addedAt,
    this.documentAccess,
    this.documents = const [],
    this.detailsEndpoint,
  });

  factory MyDocumentsNestedCoApplicant.fromJson(Map<String, dynamic> json) {
    return MyDocumentsNestedCoApplicant(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? ''),
      name: json['name']?.toString(),
      displayLabel: json['display_label']?.toString(),
      relationship: json['relationship']?.toString(),
      phone: json['phone']?.toString(),
      email: json['email']?.toString(),
      applicantType: json['applicant_type']?.toString(),
      employmentType: json['employment_type']?.toString(),
      aadhaarNumberMasked: json['aadhaar_number_masked']?.toString(),
      panNumberMasked: json['pan_number_masked']?.toString(),
      profileImageUrl: json['profile_image_url']?.toString(),
      addedAt: json['added_at']?.toString(),
      documentAccess: json['document_access'] is Map
          ? CoAppDocumentAccess.fromJson(
              Map<String, dynamic>.from(json['document_access']),
            )
          : null,
      documents: json['uploaded_documents'] is List
          ? (json['uploaded_documents'] as List)
                .whereType<Map>()
                .map(
                  (e) => MyDocumentsNestedDocument.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList()
          : const [],
      detailsEndpoint: json['details_endpoint']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    if (name != null) 'name': name,
    if (displayLabel != null) 'display_label': displayLabel,
    if (relationship != null) 'relationship': relationship,
    if (phone != null) 'phone': phone,
    if (email != null) 'email': email,
    if (applicantType != null) 'applicant_type': applicantType,
    if (employmentType != null) 'employment_type': employmentType,
    if (aadhaarNumberMasked != null)
      'aadhaar_number_masked': aadhaarNumberMasked,
    if (panNumberMasked != null) 'pan_number_masked': panNumberMasked,
    if (profileImageUrl != null) 'profile_image_url': profileImageUrl,
    if (addedAt != null) 'added_at': addedAt,
    if (documentAccess != null) 'document_access': documentAccess!.toJson(),
    'uploaded_documents': documents.map((e) => e.toJson()).toList(),
    if (detailsEndpoint != null) 'details_endpoint': detailsEndpoint,
  };
}
