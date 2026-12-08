import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../theme/app_colors.dart';
import '../controller/document_wallet_controller.dart';
import '../controller/dashboard_controller.dart';
import '../models/my_documents_response_model.dart';
import '../models/document_detail_model.dart';
import 'cibil_score_screen.dart';
import 'document_view_screen.dart';
import '../widgets/co_applicant_otp_bottom_sheet.dart';
import '../services/api_service.dart';

/// Screen displaying user's saved verification & loan documents in 3 dedicated sections
/// maintaining the mobile app theme and 2-column GridView card UI:
/// 1. Applicant Documents (Aadhaar, PAN, CIBIL Report)
/// 2. Co-Applicant Documents (grouped by Co-Applicant with avatar, name, relationship, date)
/// 3. Loan Application Documents (grouped by Lead with type, ID, amount, date)
class DocumentWalletScreen extends StatelessWidget {
  final bool showBackButton;

  const DocumentWalletScreen({super.key, this.showBackButton = true});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DocumentWalletController());

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Top Bar
            _buildTopBar(context),

            // Search Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: _buildSearchBar(controller),
            ),

            // Main Content Area with Pull-to-Refresh
            Expanded(
              child: RefreshIndicator(
                onRefresh: controller.fetchMyDocuments,
                color: AppColors.navy,
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppColors.navy),
                    );
                  }

                  final data = controller.myDocumentsData.value;
                  if (data == null || controller.isEmptyWallet) {
                    return _buildEmptyState(context);
                  }

                  final query = controller.searchQuery.value
                      .trim()
                      .toLowerCase();

                  final showApplicant = controller.hasApplicantDocuments;
                  final showLoanApps = controller.hasLoanApplications;

                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 110),
                    children: [
                      // Section 1: Applicant Documents
                      if (showApplicant) ...[
                        _buildApplicantDocumentsSection(
                          context,
                          data,
                          query,
                          showTitle: true,
                        ),
                        if (showLoanApps)
                          const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 8,
                            ),
                            child: Divider(
                              height: 1,
                              thickness: 1,
                              color: AppColors.line,
                            ),
                          ),
                      ],

                      // Section 2: Loan Application Documents (with nested Co-Applicants)
                      if (showLoanApps)
                        _buildLoanApplicationsSection(
                          context,
                          controller,
                          controller.loanApplications,
                          query,
                        ),
                    ],
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // SECTION 1: APPLICANT DOCUMENTS
  // =========================================================================

  String _compactMaskedSuffix(String? raw, {required String fallback}) {
    if (raw == null || raw.trim().isEmpty) return fallback;
    final trimmed = raw.trim();
    if (trimmed.length <= 4) return '••$trimmed';
    return '••${trimmed.substring(trimmed.length - 4)}';
  }

  String _compactBadgeLabel(String rawStatus) {
    final lower = rawStatus.trim().toLowerCase();
    if (lower == 'accepted' || lower == 'verified') return 'OK';
    return rawStatus.capitalizeFirst ?? rawStatus;
  }

  Widget _buildCompactDocGrid(List<Widget> cards) {
    return GridView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1.18,
      ),
      itemCount: cards.length,
      itemBuilder: (context, index) => cards[index],
    );
  }

  Widget _buildApplicantDocumentsSection(
    BuildContext context,
    MyDocumentsResponseData data,
    String query, {
    bool showTitle = true,
  }) {
    if (data.applicantDocuments.isEmpty) return const SizedBox.shrink();

    final doc = data.document;
    final List<Widget> cards = [];

    for (final item in data.applicantDocuments) {
      final key = (item.key ?? '').toLowerCase();
      final isCreditReport = key == 'credit_report';
      final isAadhaar = key == 'aadhaar';
      final isPan = key == 'pan';

      final fullTitle = (item.title != null && item.title!.isNotEmpty)
          ? item.title!
          : (isAadhaar
                ? 'Aadhaar Card'
                : isPan
                ? 'PAN Card'
                : isCreditReport
                ? 'Credit Report (CIBIL)'
                : 'Document');

      final cardTitle = isAadhaar
          ? 'Aadhaar'
          : isPan
          ? 'PAN'
          : isCreditReport
          ? 'CIBIL'
          : fullTitle;

      final String subtitle;
      if (isCreditReport) {
        final scoreStr =
            (item.cibilScore ?? doc?.cibilScore)?.toString() ?? '--';
        subtitle = 'Score: $scoreStr';
      } else if (isAadhaar) {
        subtitle = _compactMaskedSuffix(
          item.numberMasked,
          fallback: 'Identity',
        );
      } else if (isPan) {
        subtitle = _compactMaskedSuffix(item.numberMasked, fallback: 'Tax ID');
      } else if (item.numberMasked != null && item.numberMasked!.isNotEmpty) {
        subtitle = _compactMaskedSuffix(item.numberMasked, fallback: '');
      } else {
        subtitle =
            '${item.files.length} ${item.files.length == 1 ? 'file' : 'files'}';
      }

      if (query.isNotEmpty &&
          !fullTitle.toLowerCase().contains(query) &&
          !cardTitle.toLowerCase().contains(query) &&
          !subtitle.toLowerCase().contains(query) &&
          !(item.numberMasked?.toLowerCase().contains(query) ?? false)) {
        continue;
      }

      final rawBadge =
          (item.verificationStatus != null &&
              item.verificationStatus!.isNotEmpty)
          ? item.verificationStatus!
          : ((item.status != null && item.status!.isNotEmpty)
                ? item.status!
                : (isCreditReport ? 'Generated' : 'Uploaded'));
      final fullStatus = rawBadge.capitalizeFirst ?? rawBadge;

      cards.add(
        _buildAppThemeCard(
          title: cardTitle,
          subtitle: subtitle,
          badgeText: fullStatus,
          icon: isCreditReport
              ? Icons.analytics_outlined
              : isAadhaar
              ? Icons.badge_outlined
              : isPan
              ? Icons.credit_card_rounded
              : Icons.description_outlined,
          isFeatured: isAadhaar,
          onTap: () {
            if (isCreditReport) {
              Get.to(() => const CibilScoreScreen());
              return;
            }
            final images = item.files
                .map((e) => DocumentDetailImageItem.fromMyDocumentFileItem(e))
                .toList();
            Get.to(
              () => DocumentViewScreen(
                detail: DocumentDetailModel(
                  type: key.isNotEmpty ? key : 'document',
                  title: fullTitle,
                  number: isAadhaar
                      ? (doc?.aadharCardNumber ?? item.numberMasked)
                      : isPan
                      ? (doc?.panCardNumber ?? item.numberMasked)
                      : item.numberMasked,
                  status: fullStatus,
                  imageUrls: images,
                  createdAt: doc?.createdAt,
                  updatedAt: doc?.updatedAt,
                ),
              ),
            );
          },
        ),
      );
    }

    if (cards.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showTitle) _buildSectionHeader('Applicant Documents'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _buildCompactDocGrid(cards),
        ),
      ],
    );
  }

  // =========================================================================
  // SECTION 2: LOAN APPLICATION DOCUMENTS (WITH NESTED CO-APPLICANTS)
  // =========================================================================

  Widget _buildLoanApplicationsSection(
    BuildContext context,
    DocumentWalletController controller,
    List<MyDocumentsLoanApplication> applications,
    String query,
  ) {
    final List<Widget> groups = [];

    for (int i = 0; i < applications.length; i++) {
      final app = applications[i];
      final appKey = '${app.id ?? i}';
      final defaultExpanded = i == 0;
      final isExpanded =
          query.isNotEmpty ||
          controller.isLoanExpanded(appKey, defaultExpanded: defaultExpanded);

      final loanTitle =
          app.displayTitle ??
          app.title ??
          '${app.loanType ?? "Loan"} Application (ID: ${app.id})';
      final appMatchesQuery =
          query.isEmpty ||
          loanTitle.toLowerCase().contains(query) ||
          (app.loanType?.toLowerCase().contains(query) ?? false) ||
          (app.employmentType?.toLowerCase().contains(query) ?? false);

      final List<Widget> loanDocCards = [];
      for (final doc in app.documents) {
        final docTitle = doc.label ?? _formatDocKey(doc.key ?? '');
        final fileCount = doc.files.length;
        final subtitle = '$fileCount ${fileCount == 1 ? 'file' : 'files'}';
        final rawStatus = (doc.status != null && doc.status!.isNotEmpty)
            ? doc.status!
            : 'Uploaded';
        final statusText = rawStatus.capitalizeFirst ?? rawStatus;

        if (appMatchesQuery || docTitle.toLowerCase().contains(query)) {
          loanDocCards.add(
            _buildAppThemeCard(
              title: docTitle,
              subtitle: subtitle,
              badgeText: _compactBadgeLabel(rawStatus),
              icon: Icons.description_outlined,
              cardColor: AppColors.canvas,
              onTap: () {
                final images = doc.files
                    .map((e) => DocumentDetailImageItem.fromMyDocumentFileItem(e))
                    .toList();
                Get.to(
                  () => DocumentViewScreen(
                    detail: DocumentDetailModel(
                      type: doc.key ?? docTitle,
                      title: docTitle,
                      number: app.id != null ? 'Lead #${app.id}' : null,
                      status: statusText,
                      imageUrls: images,
                      createdAt: app.appliedAt,
                    ),
                  ),
                );
              },
            ),
          );
        }
      }

      final List<Widget> nestedCoAppWidgets = [];
      for (final ca in app.coApplicants) {
        final caName = ca.name ?? 'Co-Applicant';
        final caRel = ca.relationship ?? ca.displayLabel ?? '';
        final caMatchesQuery =
            appMatchesQuery ||
            caName.toLowerCase().contains(query) ||
            caRel.toLowerCase().contains(query);

        final List<Widget> caDocCards = [];
        for (final doc in ca.documents) {
          final docTitle = doc.label ?? _formatDocKey(doc.key ?? '');
          final fileCount = doc.files.length;
          final subtitle = '$fileCount ${fileCount == 1 ? 'file' : 'files'}';
          final rawStatus = (doc.status != null && doc.status!.isNotEmpty)
              ? doc.status!
              : 'Uploaded';
          final statusText = rawStatus.capitalizeFirst ?? rawStatus;

          if (caMatchesQuery || docTitle.toLowerCase().contains(query)) {
            caDocCards.add(
              _buildAppThemeCard(
                title: docTitle,
                subtitle: subtitle,
                badgeText: _compactBadgeLabel(rawStatus),
                icon: Icons.description_outlined,
                cardColor: AppColors.canvas,
                onTap: () {
                  _checkVerificationAndProceed(
                    context,
                    coApplicantId: ca.id,
                    docTitle: docTitle,
                    coApplicantName: ca.name,
                    coApplicantPhone: ca.phone,
                    onVerified: () => _openNestedCoAppDoc(
                      controller: controller,
                      appId: app.id,
                      ca: ca,
                      doc: doc,
                      docTitle: docTitle,
                      statusText: statusText,
                    ),
                  );
                },
              ),
            );
          }
        }

        if (caDocCards.isNotEmpty || (caMatchesQuery && query.isEmpty)) {
          nestedCoAppWidgets.add(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (nestedCoAppWidgets.isNotEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.line,
                    ),
                  ),
                _buildNestedCoApplicantHeader(ca),
                if (caDocCards.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _buildCompactDocGrid(caDocCards),
                ],
              ],
            ),
          );
        }
      }

      if (query.isNotEmpty &&
          !appMatchesQuery &&
          loanDocCards.isEmpty &&
          nestedCoAppWidgets.isEmpty) {
        continue;
      }

      groups.add(
        Container(
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.line),
            boxShadow: [
              BoxShadow(
                color: AppColors.navy.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => controller.toggleLoanExpanded(
                  appKey,
                  defaultExpanded: defaultExpanded,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: _buildLoanAppHeader(app, isExpanded: isExpanded),
                ),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeInOut,
                alignment: Alignment.topCenter,
                child: isExpanded
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Divider(
                              height: 1,
                              thickness: 1,
                              color: AppColors.line,
                            ),
                            const SizedBox(height: 10),
                            if (loanDocCards.isNotEmpty)
                              _buildCompactDocGrid(loanDocCards)
                            else if (query.isEmpty)
                              Text(
                                'No documents uploaded for this application.',
                                style: GoogleFonts.poppins(
                                  textStyle: const TextStyle(
                                    color: AppColors.muted,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            if (nestedCoAppWidgets.isNotEmpty) ...[
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 10),
                                child: Divider(
                                  height: 1,
                                  thickness: 1,
                                  color: AppColors.line,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Text(
                                  'Co-Applicant Details',
                                  style: GoogleFonts.poppins(
                                    textStyle: const TextStyle(
                                      color: AppColors.textDark,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                ),
                              ),
                              ...nestedCoAppWidgets,
                            ],
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }

    if (groups.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Loan Application Documents'),
        const SizedBox(height: 4),
        ...groups,
      ],
    );
  }

  // =========================================================================
  // APP THEME CARD UI (PRESERVING APP CONSISTENCY)
  // =========================================================================

  Widget _buildAppThemeCard({
    required String title,
    required String subtitle,
    required String badgeText,
    required IconData icon,
    bool isFeatured = false,
    Color cardColor = Colors.white,
    VoidCallback? onTap,
  }) {
    final Color badgeBg;
    final Color badgeTextColor;

    final lower = badgeText.toLowerCase();
    if (lower == 'ok' ||
        lower == 'verified' ||
        lower == 'uploaded' ||
        lower == 'accepted') {
      badgeBg = AppColors.successGreenBg;
      badgeTextColor = AppColors.successGreen;
    } else if (lower == 'generated' ||
        lower == 'pending' ||
        int.tryParse(badgeText.trim()) != null) {
      badgeBg = const Color(0xFFFEF3C7);
      badgeTextColor = const Color(0xFFD97706);
    } else if (lower == 'rejected') {
      badgeBg = const Color(0xFFFEE2E2);
      badgeTextColor = const Color(0xFFDC2626);
    } else {
      badgeBg = AppColors.indigoTint;
      badgeTextColor = AppColors.navy;
    }

    final iconBoxBg = isFeatured
        ? Colors.white.withValues(alpha: 0.14)
        : AppColors.indigoTint;
    final iconColor = isFeatured ? AppColors.amber : AppColors.indigo;
    final titleColor = isFeatured ? Colors.white : AppColors.textDark;
    final subtitleColor = isFeatured ? AppColors.indigoTint : AppColors.muted;

    final cardContent = Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isFeatured ? null : cardColor,
        gradient: isFeatured ? AppColors.dashboardCardGradient : null,
        borderRadius: BorderRadius.circular(14),
        border: isFeatured ? null : Border.all(color: AppColors.line),
        boxShadow: isFeatured
            ? [
                BoxShadow(
                  color: AppColors.cardGradientEnd.withValues(alpha: 0.18),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : (cardColor == Colors.white
                  ? [
                      BoxShadow(
                        color: AppColors.navy.withValues(alpha: 0.025),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: iconBoxBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 15),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      badgeText,
                      maxLines: 1,
                      style: GoogleFonts.poppins(
                        textStyle: TextStyle(
                          color: badgeTextColor,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    textStyle: TextStyle(
                      color: titleColor,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                const SizedBox(height: 1.5),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    textStyle: TextStyle(
                      color: subtitleColor,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return GestureDetector(onTap: onTap, child: cardContent);
  }

  // =========================================================================
  // HEADERS & BARS
  // =========================================================================

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          textStyle: const TextStyle(
            color: AppColors.textDark,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.3,
          ),
        ),
      ),
    );
  }

  Widget _buildNestedCoApplicantHeader(MyDocumentsNestedCoApplicant ca) {
    final name = ca.name ?? 'Co-Applicant';
    final rel = ca.relationship ?? ca.displayLabel ?? '';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'C';
    final date = _formatDateOnly(ca.addedAt);
    final rawPhone = ca.phone?.trim() ?? '';
    final maskedPhone = rawPhone.length >= 4
        ? 'XXXXXX${rawPhone.substring(rawPhone.length - 4)}'
        : rawPhone;

    final metaParts = <String>[
      if (maskedPhone.isNotEmpty) maskedPhone,
      if ((ca.applicantType ?? '').isNotEmpty) ca.applicantType!,
      if ((ca.employmentType ?? '').isNotEmpty) ca.employmentType!,
      if (date.isNotEmpty) date,
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 2, 0, 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.indigo, AppColors.navy],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(17),
            ),
            alignment: Alignment.center,
            child: Text(
              initial,
              style: GoogleFonts.poppins(
                textStyle: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  rel.isNotEmpty ? '$name ($rel)' : name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    textStyle: const TextStyle(
                      color: AppColors.textDark,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                if (metaParts.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    metaParts.join(' • '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      textStyle: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoanAppHeader(
    MyDocumentsLoanApplication app, {
    required bool isExpanded,
  }) {
    final loanName = (app.loanType ?? '').trim();
    final title = loanName.isNotEmpty
        ? '$loanName${app.id != null ? ' (ID: ${app.id})' : ''}'
        : (app.displayTitle ?? app.title ?? 'Loan Application');
    final amountStr = _formatAmount(app.loanAmount);
    final appliedDate = _formatDateOnly(app.appliedAt);
    final metaParts = <String>[
      if (amountStr.isNotEmpty) amountStr,
      if ((app.employmentType ?? '').isNotEmpty) app.employmentType!,
      if (appliedDate.isNotEmpty) appliedDate,
    ];
    final totalDocs =
        app.documents.length +
        app.coApplicants.fold<int>(0, (sum, c) => sum + c.documents.length);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.indigoTint,
            borderRadius: BorderRadius.circular(11),
          ),
          alignment: Alignment.center,
          child: const Icon(
            Icons.description_rounded,
            color: AppColors.navy,
            size: 18,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  textStyle: const TextStyle(
                    color: AppColors.textDark,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              if (metaParts.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  metaParts.join(' • '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    textStyle: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: totalDocs > 0 ? AppColors.indigoTint : AppColors.canvas,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            totalDocs > 0
                ? '$totalDocs ${totalDocs == 1 ? 'doc' : 'docs'}'
                : 'No docs',
            style: GoogleFonts.poppins(
              textStyle: TextStyle(
                color: totalDocs > 0 ? AppColors.navy : AppColors.muted,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        AnimatedRotation(
          turns: isExpanded ? 0.5 : 0.0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          child: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.navy,
            size: 20,
          ),
        ),
      ],
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          if (showBackButton)
            GestureDetector(
              onTap: () {
                if (Get.isRegistered<DashboardController>()) {
                  final dash = Get.find<DashboardController>();
                  if (dash.currentNavIndex.value == 3) {
                    dash.currentNavIndex.value = 0;
                    return;
                  }
                }
                Get.back();
              },
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.line),
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 16,
                  color: AppColors.textDark,
                ),
              ),
            ),

          Expanded(
            child: Center(
              child: Text(
                'Document Wallet',
                style: GoogleFonts.poppins(
                  textStyle: TextStyle(
                    color: AppColors.textDark,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
            ),
          ),

          if (showBackButton) const SizedBox(width: 40),
        ],
      ),
    );
  }

  Widget _buildSearchBar(DocumentWalletController controller) {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.line),
      ),
      child: TextField(
        controller: controller.searchController,
        onChanged: controller.onSearchChanged,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => FocusManager.instance.primaryFocus?.unfocus(),
        style: GoogleFonts.poppins(
          textStyle: const TextStyle(
            color: AppColors.textDark,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        decoration: InputDecoration(
          prefixIcon: Icon(
            Icons.search_rounded,
            color: AppColors.muted,
            size: 20,
          ),
          hintText: 'Search documents',
          hintStyle: GoogleFonts.poppins(
            textStyle: TextStyle(
              color: AppColors.muted,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 13),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.2),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.indigoTint,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.folder_open_rounded,
                  color: AppColors.navy,
                  size: 28,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'No documents found',
                style: GoogleFonts.poppins(
                  textStyle: TextStyle(
                    color: AppColors.textDark,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Your uploaded and verified documents will appear here.',
                style: GoogleFonts.poppins(
                  textStyle: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Checks co-applicant verification status via GET {{baseUrl}}/co-applicants/{id}/documents/verification-status
  /// If verified -> onVerified() immediately opens DocumentViewScreen
  /// If unverified -> opens CoApplicantOtpBottomSheet, and upon successful OTP verification opens DocumentViewScreen
  Future<void> _checkVerificationAndProceed(
    BuildContext context, {
    required dynamic coApplicantId,
    String? coApplicantName,
    String? coApplicantPhone,
    String? docTitle,
    required VoidCallback onVerified,
  }) async {
    if (coApplicantId == null) {
      onVerified();
      return;
    }

    // Show loading dialog while checking verification status
    Get.dialog(
      Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 32,
                height: 32,
                child: CircularProgressIndicator(
                  strokeWidth: 2.8,
                  color: AppColors.navy,
                ),
              ),
              SizedBox(height: 14),
              Text(
                'Checking Access...',
                style: GoogleFonts.poppins(
                  textStyle: TextStyle(
                    color: AppColors.textDark,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );

    try {
      final res = await ApiService.getCoApplicantDocumentVerificationStatus(
        coApplicantId: coApplicantId,
      );

      // Close loading dialog
      if (Get.isDialogOpen == true) {
        Get.back();
      }

      final isSuccess = res['success'] == true || res['status_code'] == 200;
      if (isSuccess && res['data'] is Map<String, dynamic>) {
        final data = res['data'] as Map<String, dynamic>;
        final docAccess = data['document_access'] is Map<String, dynamic>
            ? data['document_access'] as Map<String, dynamic>
            : null;
        final isVerified = docAccess != null && docAccess['verified'] == true;

        if (isVerified) {
          // Already verified on backend -> View directly
          onVerified();
        } else {
          // Unverified -> Show Verification Required dialog
          if (context.mounted) {
            _showVerificationRequiredDialog(
              context,
              docTitle: docTitle,
              onVerifyNumber: () {
                CoApplicantOtpBottomSheet.show(
                  context: context,
                  coApplicantId: coApplicantId,
                  coApplicantName: coApplicantName ?? 'Co-Applicant',
                  initialPhone: coApplicantPhone,
                  onVerified: onVerified,
                );
              },
            );
          }
        }
      } else {
        // API returned notice/error
        Get.snackbar(
          'Notice',
          res['message']?.toString() ??
              'Unable to verify document access. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: AppColors.navy,
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
        );
      }
    } catch (e) {
      if (Get.isDialogOpen == true) {
        Get.back();
      }
      debugPrint('Error in checkVerificationStatus: $e');
      Get.snackbar(
        'Error',
        'Failed to verify document access. Please try again.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: AppColors.errorRed,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
    }
  }

  void _showVerificationRequiredDialog(
    BuildContext context, {
    String? docTitle,
    required VoidCallback onVerifyNumber,
  }) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.indigoTint,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.indigo.withValues(alpha: 0.25),
                    width: 1.5,
                  ),
                ),
                child: const Icon(
                  Icons.lock_outline_rounded,
                  color: AppColors.navy,
                  size: 26,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Verification Required',
                style: GoogleFonts.poppins(
                  textStyle: TextStyle(
                    color: AppColors.textDark,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                docTitle != null
                    ? 'To view "$docTitle", registered mobile number verification is required.'
                    : 'To view co-applicant documents, registered mobile number verification is required.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  textStyle: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    height: 1.45,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: AppColors.canvas,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.line),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: AppColors.indigo,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'An OTP will be sent to the registered mobile number for verification.',
                        style: GoogleFonts.poppins(
                          textStyle: TextStyle(
                            color: AppColors.textDark,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: OutlinedButton(
                        onPressed: () => Get.back(),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.line),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Cancel',
                          style: GoogleFonts.poppins(
                            textStyle: TextStyle(
                              color: AppColors.textDark,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: ElevatedButton(
                        onPressed: () {
                          Get.back();
                          onVerifyNumber();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.navy,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Verify Number',
                          style: GoogleFonts.poppins(
                            textStyle: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================================
  // UTILITIES & FORMATTERS
  // =========================================================================

  String _formatDateOnly(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '';
    try {
      final dt = DateTime.parse(dateStr).toLocal();
      return DateFormat('dd MMM, yyyy').format(dt);
    } catch (_) {
      return dateStr;
    }
  }

  String _formatAmount(dynamic amount) {
    if (amount == null) return '';
    final numVal = num.tryParse(amount.toString().replaceAll(',', '').trim());
    if (numVal == null) return '₹$amount';
    final formatted = NumberFormat('#,##,##0', 'en_IN').format(numVal.round());
    return '₹$formatted';
  }

  String _formatDocKey(String key) {
    return key
        .replaceAll('_', ' ')
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  Future<void> _openNestedCoAppDoc({
    required DocumentWalletController controller,
    required int? appId,
    required MyDocumentsNestedCoApplicant ca,
    required MyDocumentsNestedDocument doc,
    required String docTitle,
    required String statusText,
  }) async {
    var files = doc.files.where((f) => (f.url ?? '').isNotEmpty).toList();

    if (files.isEmpty) {
      await controller.fetchMyDocuments(showLoader: false);
      for (final refreshedApp in controller.loanApplications) {
        if (refreshedApp.id != appId) continue;
        for (final refreshedCa in refreshedApp.coApplicants) {
          if (refreshedCa.id != ca.id) continue;
          for (final refreshedDoc in refreshedCa.documents) {
            if (refreshedDoc.key == doc.key) {
              files = refreshedDoc.files
                  .where((f) => (f.url ?? '').isNotEmpty)
                  .toList();
              break;
            }
          }
        }
      }
    }

    if (files.isEmpty && ca.id != null && doc.key != null) {
      try {
        final res = await ApiService.getCoApplicantDetails(
          coApplicantId: ca.id!,
        );
        final isSuccess = res['success'] == true || res['status_code'] == 200;
        if (isSuccess && res['data'] is Map) {
          final dataMap = Map<String, dynamic>.from(res['data'] as Map);
          final coAppMap = dataMap['co_applicant'] is Map
              ? Map<String, dynamic>.from(dataMap['co_applicant'] as Map)
              : <String, dynamic>{};
          final docUrls = coAppMap['document_urls'] is Map
              ? Map<String, dynamic>.from(coAppMap['document_urls'] as Map)
              : <String, dynamic>{};
          final rawVal = docUrls[doc.key];
          if (rawVal is List) {
            for (final item in rawVal) {
              if (item is Map) {
                files.add(
                  MyDocumentFileItem.fromJson(Map<String, dynamic>.from(item)),
                );
              } else if (item is String && item.trim().isNotEmpty) {
                files.add(MyDocumentFileItem(url: item.trim()));
              }
            }
          } else if (rawVal is String && rawVal.trim().isNotEmpty) {
            files.add(MyDocumentFileItem(url: rawVal.trim()));
          } else if (rawVal is Map && rawVal['url'] != null) {
            files.add(
              MyDocumentFileItem.fromJson(Map<String, dynamic>.from(rawVal)),
            );
          }
          if (files.isEmpty &&
              doc.key == 'pan_card_image' &&
              (coAppMap['pan_card_image_url']?.toString().trim().isNotEmpty ??
                  false)) {
            files.add(
              MyDocumentFileItem(
                url: coAppMap['pan_card_image_url'].toString().trim(),
              ),
            );
          }
        }
      } catch (e) {
        debugPrint('Error fetching co-applicant document URLs: $e');
      }
    }

    Get.to(
      () => DocumentViewScreen(
        detail: DocumentDetailModel(
          type: doc.key ?? docTitle,
          title: '${ca.name ?? "Co-Applicant"} - $docTitle',
          status: statusText,
          imageUrls: files
              .map((e) => DocumentDetailImageItem.fromMyDocumentFileItem(e))
              .toList(),
          createdAt: ca.addedAt,
        ),
      ),
    );
  }
}
