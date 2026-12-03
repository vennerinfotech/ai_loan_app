import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../theme/app_colors.dart';
import '../utils/media_utility.dart';
import 'api_service.dart';
import 'session_manager.dart';

/// Data required to build the FinSphereAI Aadhaar Verification Receipt PDF.
class AadhaarReceiptData {
  final String residentName;
  final String aadhaarNumber;
  final String authMethod;
  final String address;
  final Uint8List? frontImageBytes;
  final Uint8List? backImageBytes;
  final String? frontImageUrl;
  final String? backImageUrl;
  final DateTime generatedAt;

  AadhaarReceiptData({
    required this.residentName,
    required this.aadhaarNumber,
    this.authMethod = 'OTP (One Time Password)',
    this.address = 'N/A',
    this.frontImageBytes,
    this.backImageBytes,
    this.frontImageUrl,
    this.backImageUrl,
    DateTime? generatedAt,
  }) : generatedAt = generatedAt ?? DateTime.now();
}

/// Generates and downloads the Aadhaar Verification Receipt PDF
/// matching the FinSphereAI receipt layout.
class AadhaarReceiptPdfService {
  static bool _isRasterImageBytes(Uint8List? bytes) {
    if (bytes == null || bytes.length < 4) return false;
    // Exclude PDF header (%PDF)
    if (bytes[0] == 0x25 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x44 &&
        bytes[3] == 0x46) {
      return false;
    }
    // JPEG (FF D8) or PNG (89 50 4E 47)
    final isJpeg = bytes[0] == 0xFF && bytes[1] == 0xD8;
    final isPng =
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47;
    return isJpeg || isPng;
  }

  static Future<Uint8List?> _resolveImageBytes({
    Uint8List? localBytes,
    String? remoteUrl,
  }) async {
    final normalized = MediaUtility.normalizeUrl(remoteUrl);
    if (normalized.startsWith('http://') ||
        normalized.startsWith('https://')) {
      try {
        final uri = Uri.parse(normalized);
        final apiHost = Uri.parse(ApiService.baseUrl).host;
        final token = await SessionManager.getAuthToken();
        final response = await http.get(
          uri,
          headers: {
            if (uri.host == apiHost && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        );
        if (response.statusCode == 200 &&
            _isRasterImageBytes(response.bodyBytes)) {
          return response.bodyBytes;
        }
      } catch (e) {
        debugPrint('Failed to fetch Aadhaar image for PDF receipt: $e');
      }
    }

    if (_isRasterImageBytes(localBytes)) {
      return localBytes;
    }
    return null;
  }

  /// Replaces characters unsupported by standard PDF Helvetica font cleanly.
  static String _pdfSafeText(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[^\x20-\x7E\n]'), '').trim();
    return cleaned.isNotEmpty ? cleaned : 'N/A';
  }

  static Future<Uint8List> generatePdf(AadhaarReceiptData data) async {
    final frontBytes = await _resolveImageBytes(
      localBytes: data.frontImageBytes,
      remoteUrl: data.frontImageUrl,
    );
    final backBytes = await _resolveImageBytes(
      localBytes: data.backImageBytes,
      remoteUrl: data.backImageUrl,
    );

    final pdf = pw.Document();

    final navyColor = PdfColor.fromHex('1E266D');
    final titleColor = PdfColor.fromHex('1A202C');
    final labelColor = PdfColor.fromHex('64748B');
    final cardBg = PdfColor.fromHex('F4F6F9');
    final borderGrey = PdfColor.fromHex('DCE2E6');
    final dashedBorderColor = PdfColor.fromHex('CBD5E1');
    final greenBadgeColor = PdfColor.fromHex('43A047');

    final dateStr = DateFormat('dd/MM/yyyy').format(data.generatedAt);
    final timeStr = DateFormat('HH:mm:ss').format(data.generatedAt);

    final residentName = _pdfSafeText(
      data.residentName.trim().isNotEmpty ? data.residentName : 'N/A',
    );
    final aadhaarNumber = _pdfSafeText(
      data.aadhaarNumber.trim().isNotEmpty ? data.aadhaarNumber : 'N/A',
    );
    final authMethod = _pdfSafeText(
      data.authMethod.trim().isNotEmpty
          ? data.authMethod
          : 'OTP (One Time Password)',
    );
    final address = _pdfSafeText(
      data.address.trim().isNotEmpty ? data.address : 'N/A',
    );

    pw.MemoryImage? frontImage;
    pw.MemoryImage? backImage;
    try {
      if (frontBytes != null) frontImage = pw.MemoryImage(frontBytes);
    } catch (_) {}
    try {
      if (backBytes != null) backImage = pw.MemoryImage(backBytes);
    } catch (_) {}

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 32, vertical: 28),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              // Top Brand Header + VERIFIED Pill
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'FinSphereAI',
                        style: pw.TextStyle(
                          color: navyColor,
                          fontSize: 20,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        'Digital Loan Solutions',
                        style: pw.TextStyle(color: labelColor, fontSize: 9.5),
                      ),
                    ],
                  ),
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 7,
                    ),
                    decoration: pw.BoxDecoration(
                      color: greenBadgeColor,
                      borderRadius: const pw.BorderRadius.all(
                        pw.Radius.circular(16),
                      ),
                    ),
                    child: pw.Text(
                      'VERIFIED',
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 9.5,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 16),
              pw.Container(height: 0.8, color: borderGrey),
              pw.SizedBox(height: 24),

              // Main Title
              pw.Center(
                child: pw.Text(
                  'Aadhaar Verification Receipt',
                  style: pw.TextStyle(
                    color: titleColor,
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 24),

              // Two-Column Section: Details (Left) & ID Card Image (Right)
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // Left Column: 4 Info Cards
                  pw.Expanded(
                    flex: 11,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                      children: [
                        _buildFieldCard(
                          label: 'RESIDENT NAME',
                          value: residentName,
                          cardBg: cardBg,
                          labelColor: labelColor,
                          valueColor: navyColor,
                        ),
                        pw.SizedBox(height: 12),
                        _buildFieldCard(
                          label: 'AADHAAR NUMBER',
                          value: aadhaarNumber,
                          cardBg: cardBg,
                          labelColor: labelColor,
                          valueColor: navyColor,
                        ),
                        pw.SizedBox(height: 12),
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: pw.BoxDecoration(
                            color: cardBg,
                            borderRadius: const pw.BorderRadius.all(
                              pw.Radius.circular(8),
                            ),
                          ),
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(
                                'AUTHENTICATION METHOD',
                                style: pw.TextStyle(
                                  color: labelColor,
                                  fontSize: 8.5,
                                  fontWeight: pw.FontWeight.bold,
                                ),
                              ),
                              pw.SizedBox(height: 5),
                              pw.Row(
                                mainAxisAlignment:
                                    pw.MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: pw.CrossAxisAlignment.center,
                                children: [
                                  pw.Expanded(
                                    child: pw.Text(
                                      authMethod,
                                      style: pw.TextStyle(
                                        color: navyColor,
                                        fontSize: 11.5,
                                        fontWeight: pw.FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  pw.SizedBox(width: 6),
                                  pw.Container(
                                    padding: const pw.EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 3.5,
                                    ),
                                    decoration: pw.BoxDecoration(
                                      color: greenBadgeColor,
                                      borderRadius: const pw.BorderRadius.all(
                                        pw.Radius.circular(10),
                                      ),
                                    ),
                                    child: pw.Text(
                                      'VERIFIED',
                                      style: pw.TextStyle(
                                        color: PdfColors.white,
                                        fontSize: 7.5,
                                        fontWeight: pw.FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        pw.SizedBox(height: 12),
                        _buildFieldCard(
                          label: 'ADDRESS',
                          value: address,
                          cardBg: cardBg,
                          labelColor: labelColor,
                          valueColor: navyColor,
                          valueFontSize: 10.5,
                        ),
                      ],
                    ),
                  ),

                  pw.SizedBox(width: 24),

                  // Right Column: ID Card Images + MATCH FOUND
                  pw.Expanded(
                    flex: 10,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.center,
                      children: [
                        pw.Text(
                          'ID CARD IMAGE',
                          style: pw.TextStyle(
                            color: labelColor,
                            fontSize: 9,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.SizedBox(height: 10),
                        pw.Container(
                          width: double.infinity,
                          padding: const pw.EdgeInsets.all(14),
                          decoration: pw.BoxDecoration(
                            border: pw.Border.all(
                              color: dashedBorderColor,
                              width: 1.2,
                              style: pw.BorderStyle.dashed,
                            ),
                            borderRadius: const pw.BorderRadius.all(
                              pw.Radius.circular(10),
                            ),
                          ),
                          child: (frontImage != null || backImage != null)
                              ? pw.Column(
                                  children: [
                                    if (frontImage != null)
                                      pw.Container(
                                        height: 112,
                                        alignment: pw.Alignment.center,
                                        child: pw.Image(
                                          frontImage,
                                          fit: pw.BoxFit.contain,
                                        ),
                                      ),
                                    if (frontImage != null && backImage != null)
                                      pw.SizedBox(height: 10),
                                    if (backImage != null)
                                      pw.Container(
                                        height: 112,
                                        alignment: pw.Alignment.center,
                                        child: pw.Image(
                                          backImage,
                                          fit: pw.BoxFit.contain,
                                        ),
                                      ),
                                  ],
                                )
                              : pw.Container(
                                  height: 160,
                                  alignment: pw.Alignment.center,
                                  child: pw.Text(
                                    'Aadhaar Document Verified',
                                    textAlign: pw.TextAlign.center,
                                    style: pw.TextStyle(
                                      color: labelColor,
                                      fontSize: 10.5,
                                      fontWeight: pw.FontWeight.bold,
                                    ),
                                  ),
                                ),
                        ),
                        pw.SizedBox(height: 14),
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 7,
                          ),
                          decoration: pw.BoxDecoration(
                            color: greenBadgeColor,
                            borderRadius: const pw.BorderRadius.all(
                              pw.Radius.circular(16),
                            ),
                          ),
                          child: pw.Text(
                            'MATCH FOUND',
                            style: pw.TextStyle(
                              color: PdfColors.white,
                              fontSize: 9.5,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              pw.SizedBox(height: 28),

              // Date & Time Summary Card
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(vertical: 16),
                decoration: pw.BoxDecoration(
                  color: cardBg,
                  borderRadius: const pw.BorderRadius.all(
                    pw.Radius.circular(8),
                  ),
                ),
                child: pw.Row(
                  children: [
                    pw.Expanded(
                      child: pw.Column(
                        children: [
                          pw.Text(
                            'Date',
                            style: pw.TextStyle(
                              color: navyColor,
                              fontSize: 9.5,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.SizedBox(height: 5),
                          pw.Text(
                            dateStr,
                            style: pw.TextStyle(
                              color: navyColor,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    pw.Container(width: 0.8, height: 34, color: borderGrey),
                    pw.Expanded(
                      child: pw.Column(
                        children: [
                          pw.Text(
                            'Time',
                            style: pw.TextStyle(
                              color: navyColor,
                              fontSize: 9.5,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.SizedBox(height: 5),
                          pw.Text(
                            timeStr,
                            style: pw.TextStyle(
                              color: navyColor,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              pw.Spacer(),

              // Footer
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text(
                      'This is a computer-generated receipt.',
                      style: pw.TextStyle(color: labelColor, fontSize: 8.5),
                    ),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      'Verified by FinSphereAI in partnership with UIDAI',
                      style: pw.TextStyle(color: labelColor, fontSize: 8.5),
                    ),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      '© ${data.generatedAt.year} FinSphereAI. All rights reserved.',
                      style: pw.TextStyle(color: labelColor, fontSize: 8.5),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildFieldCard({
    required String label,
    required String value,
    required PdfColor cardBg,
    required PdfColor labelColor,
    required PdfColor valueColor,
    double valueFontSize = 12,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: pw.BoxDecoration(
        color: cardBg,
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              color: labelColor,
              fontSize: 8.5,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 5),
          pw.Text(
            value,
            style: pw.TextStyle(
              color: valueColor,
              fontSize: valueFontSize,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  /// Generates and prompts the user to save `aadhaar_verification_receipt.pdf`.
  static Future<bool> saveOrDownloadPdf({
    required AadhaarReceiptData data,
  }) async {
    try {
      final bytes = await generatePdf(data);
      const fileName = 'aadhaar_verification_receipt.pdf';

      final resultUri = await FilePicker.saveFile(
        dialogTitle: 'Save Aadhaar Verification Receipt',
        fileName: fileName,
        bytes: bytes,
        mimeType: 'application/pdf',
      );

      if (resultUri != null) {
        Get.snackbar(
          'Receipt Downloaded',
          'Saved as $fileName',
          snackPosition: SnackPosition.TOP,
          backgroundColor: AppColors.navy,
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 3),
        );
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error saving Aadhaar verification receipt PDF: $e');
      Get.snackbar(
        'Download Failed',
        'Could not save receipt. Please try again.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade800,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
      return false;
    }
  }
}
