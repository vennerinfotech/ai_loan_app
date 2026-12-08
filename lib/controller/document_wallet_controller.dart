import 'dart:typed_data';

import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../models/my_documents_response_model.dart';
import '../models/wallet_document_model.dart';
import '../services/api_service.dart';
export '../models/wallet_document_model.dart';

class DocumentWalletController extends GetxController {
  final isLoading = false.obs;
  final myDocumentsData = Rxn<MyDocumentsResponseData>();

  final searchQuery = ''.obs;
  final searchController = TextEditingController();
  final expandedLoanMap = <String, bool>{}.obs;

  final documents = <WalletDocumentModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchMyDocuments();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  /// Fetch documents strictly from GET {{baseUrl}}/my-documents
  Future<void> fetchMyDocuments({bool showLoader = true}) async {
    if (showLoader) {
      isLoading.value = true;
    }
    try {
      final res = await ApiService.getMyDocuments();
      if (res['success'] == true || res['status_code'] == 200) {
        final data = MyDocumentsResponseData.fromJson(res);
        myDocumentsData.value = data;
      } else {
        debugPrint('Notice in fetchMyDocuments: ${res['message']}');
        myDocumentsData.value = null;
      }
    } catch (e) {
      debugPrint('Error in fetchMyDocuments: $e');
      myDocumentsData.value = null;
    } finally {
      if (showLoader) {
        isLoading.value = false;
      }
    }
  }

  /// Checks if applicant documents exist
  bool get hasApplicantDocuments =>
      myDocumentsData.value?.applicantDocuments.isNotEmpty ?? false;

  /// Nested loan applications with documents and co-applicants directly from API
  List<MyDocumentsLoanApplication> get loanApplications =>
      myDocumentsData.value?.loanApplications ?? const [];

  /// Checks if loan applications exist
  bool get hasLoanApplications => loanApplications.isNotEmpty;

  /// Check if entire document wallet is empty
  bool get isEmptyWallet => !hasApplicantDocuments && !hasLoanApplications;

  /// Check verification status for a co-applicant via GET {{baseUrl}}/co-applicants/{id}/documents/verification-status
  Future<Map<String, dynamic>> checkCoApplicantVerificationStatus(
    dynamic coApplicantId,
  ) async {
    return ApiService.getCoApplicantDocumentVerificationStatus(
      coApplicantId: coApplicantId,
    );
  }

  void onSearchChanged(String val) {
    searchQuery.value = val;
  }

  bool isLoanExpanded(String key, {bool defaultExpanded = false}) {
    return expandedLoanMap[key] ?? defaultExpanded;
  }

  void toggleLoanExpanded(String key, {bool defaultExpanded = false}) {
    expandedLoanMap[key] = !isLoanExpanded(
      key,
      defaultExpanded: defaultExpanded,
    );
  }

  /// Updates or replaces the document image (front or back) in memory
  void updateDocumentImage(String id, Uint8List bytes, {bool isFront = true}) {
    final index = documents.indexWhere((d) => d.id == id);
    if (index != -1) {
      final doc = documents[index];
      documents[index] = doc.copyWith(
        frontImageBytes: isFront ? bytes : doc.frontImageBytes,
        backImageBytes: !isFront ? bytes : doc.backImageBytes,
      );
    }
  }
}
