import 'dart:io';
import 'dart:typed_data';

import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/models/job_card.dart';
import 'package:garage_hub/infrastructure/models/job_card_details_model.dart';
import 'package:garage_hub/infrastructure/models/job_card_status.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class JobCardInvoicePdfService {
  JobCardInvoicePdfService()
    : _dateFormatter = DateFormat('dd MMM yyyy, hh:mm a');

  static final PdfColor _brandBlue = PdfColor.fromHex('#0F4C81');
  static final PdfColor _surfaceBlue = PdfColor.fromHex('#FAFBFC');
  static final PdfColor _surfaceMuted = PdfColor.fromHex('#F6F8FA');
  static final PdfColor _lineColor = PdfColor.fromHex('#D7E3F1');
  static final PdfColor _textPrimary = PdfColor.fromHex('#1C2733');
  static final PdfColor _textMuted = PdfColor.fromHex('#6B7A89');

  final DateFormat _dateFormatter;

  Future<File> saveInvoicePdf(JobCard jobCard) async {
    final Directory targetDirectory = await _resolveDownloadDirectory();
    if (!targetDirectory.existsSync()) {
      await targetDirectory.create(recursive: true);
    }

    final File pdfFile = File(
      '${targetDirectory.path}/${_buildFileName(jobCard)}',
    );
    final Uint8List bytes = await buildInvoicePdfBytes(jobCard);
    await pdfFile.writeAsBytes(bytes, flush: true);
    return pdfFile;
  }

  Future<Uint8List> buildInvoicePdfBytes(JobCard jobCard) async {
    final pw.Document document = pw.Document();

    document.addPage(
      pw.MultiPage(
        pageTheme: const pw.PageTheme(
          pageFormat: PdfPageFormat.a4,
          margin: pw.EdgeInsets.all(28),
        ),
        build: (pw.Context context) => <pw.Widget>[
          _buildHeader(jobCard),
          pw.SizedBox(height: 16),
          _buildSummaryStrip(jobCard),
          pw.SizedBox(height: 18),
          _buildDualSection(
            leftTitle: AppConstants.customerInformationText.tr,
            rightTitle: AppConstants.vehicleInformationText.tr,
            leftRows: jobCard.details.customerInfo
                .map((DetailInfoRow row) => <String>[row.label, row.value])
                .toList(),
            rightRows: jobCard.details.vehicleInfo
                .map((DetailInfoRow row) => <String>[row.label, row.value])
                .toList(),
          ),
          pw.SizedBox(height: 18),
          _buildSingleSectionCard(
            title: AppConstants.partsInformationText.tr,
            subtitle: 'Service parts and requested components for this job.',
            child: _buildSectionTable(
              AppConstants.partsInformationText.tr,
              jobCard.details.partsInfo
                  .map((DetailInfoRow row) => <String>[row.label, row.value])
                  .toList(),
              showTitle: false,
            ),
          ),
          pw.SizedBox(height: 18),
          _buildSingleSectionCard(
            title: AppConstants.estimatedCostText.tr,
            subtitle: 'Expected charges captured at the time of invoice generation.',
            child: _buildSectionTable(
              AppConstants.estimatedCostText.tr,
              jobCard.details.estimatedCost
                  .map((CostInfoRow row) => <String>[row.label, row.value])
                  .toList(),
              showTitle: false,
              highlightLastRow: true,
            ),
          ),
          if (jobCard.details.workDetails.complaint.trim().isNotEmpty) ...[
            pw.SizedBox(height: 18),
            _buildSingleSectionCard(
              title: AppConstants.workRequestedDetailsText.tr,
              subtitle: 'Customer-reported request and service intake notes.',
              child: _buildSectionTable(
                AppConstants.workRequestedDetailsText.tr,
                <List<String>>[
                  <String>[
                    AppConstants.serviceTypeLabelText.tr,
                    _valueOrFallback(jobCard.details.workDetails.serviceType),
                  ],
                  <String>[
                    AppConstants.customerComplaintLabelText.tr,
                    _valueOrFallback(jobCard.details.workDetails.complaint),
                  ],
                ],
                showTitle: false,
              ),
            ),
          ],
          pw.SizedBox(height: 20),
          _buildFooterNote(),
        ],
      ),
    );

    return document.save();
  }

  Future<Directory> _resolveDownloadDirectory() async {
    try {
      final Directory? downloadsDirectory = await getDownloadsDirectory();
      if (downloadsDirectory != null) {
        return downloadsDirectory;
      }
    } catch (_) {}

    return getApplicationDocumentsDirectory();
  }

  pw.Widget _buildHeader(JobCard jobCard) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(24),
      decoration: pw.BoxDecoration(
        borderRadius: pw.BorderRadius.circular(20),
        color: PdfColors.white,
        border: pw.Border.all(color: _lineColor),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: <pw.Widget>[
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: <pw.Widget>[
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: <pw.Widget>[
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: pw.BoxDecoration(
                        color: _surfaceMuted,
                        borderRadius: pw.BorderRadius.circular(999),
                      ),
                      child: pw.Text(
                        'GARAGE HUB',
                        style: pw.TextStyle(
                          color: _brandBlue,
                          fontSize: 9,
                          fontWeight: pw.FontWeight.bold,
                          letterSpacing: 1.4,
                        ),
                      ),
                    ),
                    pw.SizedBox(height: 14),
                    pw.Text(
                      AppConstants.downloadInvoiceText.tr,
                      style: pw.TextStyle(
                        color: _textPrimary,
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 6),
                    pw.Text(
                      'A structured summary of the completed job card and service details.',
                      style: pw.TextStyle(
                        color: _textMuted,
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(width: 18),
              pw.Container(
                width: 155,
                padding: const pw.EdgeInsets.all(14),
                decoration: pw.BoxDecoration(
                  color: _surfaceBlue,
                  border: pw.Border.all(color: _lineColor),
                  borderRadius: pw.BorderRadius.circular(16),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: <pw.Widget>[
                    _buildHeaderMeta(
                      'Job Card ID',
                      _valueOrFallback(jobCard.jobId),
                    ),
                    pw.SizedBox(height: 10),
                    _buildHeaderMeta(
                      AppConstants.dateText.tr,
                      _dateFormatter.format(DateTime.now()),
                    ),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Row(
            children: <pw.Widget>[
              pw.Expanded(
                child: _buildHighlightPill(
                  AppConstants.statusText.tr,
                  _valueOrFallback(jobCard.status.label),
                ),
              ),
              pw.SizedBox(width: 12),
              pw.Expanded(
                child: _buildHighlightPill(
                  AppConstants.vehicleNumberLabelText.tr,
                  _findVehicleNumber(jobCard),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  pw.Widget _buildHeaderMeta(String label, String value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: <pw.Widget>[
        pw.Text(
          label,
          style: pw.TextStyle(
            color: _textMuted,
            fontSize: 9,
            fontWeight: pw.FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        pw.SizedBox(height: 3),
        pw.Text(
          value,
          style: pw.TextStyle(
            color: _textPrimary,
            fontSize: 11,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ],
    );
  }

  pw.Widget _buildHighlightPill(String label, String value) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: pw.BoxDecoration(
        color: _surfaceMuted,
        border: pw.Border.all(color: _lineColor),
        borderRadius: pw.BorderRadius.circular(14),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: <pw.Widget>[
          pw.Text(
            label,
            style: pw.TextStyle(
              color: _textMuted,
              fontSize: 8.5,
              fontWeight: pw.FontWeight.bold,
              letterSpacing: 0.6,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            value,
            style: pw.TextStyle(
              color: _textPrimary,
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildSummaryStrip(JobCard jobCard) {
    return pw.Row(
      children: <pw.Widget>[
        pw.Expanded(
          child: _buildSummaryTile(
            'Customer',
            _findRowValue(jobCard.details.customerInfo, <String>[
              AppConstants.customerNameLabelText.tr,
              'Customer Name',
            ]),
          ),
        ),
        pw.SizedBox(width: 12),
        pw.Expanded(
          child: _buildSummaryTile(
            'Vehicle',
            _findRowValue(jobCard.details.vehicleInfo, <String>[
              AppConstants.vehicleMakeLabelText.tr,
              AppConstants.brandNameLabelText.tr,
              'Vehicle',
            ]),
          ),
        ),
        pw.SizedBox(width: 12),
        pw.Expanded(
          child: _buildSummaryTile(
            'Service Type',
            _valueOrFallback(jobCard.details.workDetails.serviceType),
          ),
        ),
      ],
    );
  }

  pw.Widget _buildSummaryTile(String label, String value) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(14),
      decoration: pw.BoxDecoration(
        color: _surfaceBlue,
        borderRadius: pw.BorderRadius.circular(16),
        border: pw.Border.all(color: _lineColor),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: <pw.Widget>[
          pw.Text(
            label,
            style: pw.TextStyle(
              color: _textMuted,
              fontSize: 9.5,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            value,
            style: pw.TextStyle(
              color: _textPrimary,
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildDualSection({
    required String leftTitle,
    required String rightTitle,
    required List<List<String>> leftRows,
    required List<List<String>> rightRows,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(20),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        border: pw.Border.all(color: _lineColor),
        borderRadius: pw.BorderRadius.circular(20),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: <pw.Widget>[
          pw.Expanded(child: _buildSectionTable(leftTitle, leftRows)),
          pw.SizedBox(width: 20),
          pw.Expanded(child: _buildSectionTable(rightTitle, rightRows)),
        ],
      ),
    );
  }

  pw.Widget _buildSingleSectionCard({
    required String title,
    required String subtitle,
    required pw.Widget child,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(20),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        border: pw.Border.all(color: _lineColor),
        borderRadius: pw.BorderRadius.circular(20),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: <pw.Widget>[
          pw.Text(
            title,
            style: pw.TextStyle(
              color: _textPrimary,
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            subtitle,
            style: pw.TextStyle(
              color: _textMuted,
              fontSize: 9.5,
            ),
          ),
          pw.SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  pw.Widget _buildSectionTable(
    String title,
    List<List<String>> rows, {
    bool showTitle = true,
    bool highlightLastRow = false,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: <pw.Widget>[
        if (showTitle)
          pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: _textPrimary,
            ),
          ),
        if (showTitle) pw.SizedBox(height: 14),
        pw.Table(
          columnWidths: <int, pw.TableColumnWidth>{
            0: const pw.FlexColumnWidth(1.1),
            1: const pw.FlexColumnWidth(1.3),
          },
          border: pw.TableBorder(
            horizontalInside: pw.BorderSide(color: _lineColor, width: 0.7),
          ),
          children: rows.asMap().entries.map((MapEntry<int, List<String>> entry) {
            final List<String> row = entry.value;
            final bool isHighlighted = highlightLastRow && entry.key == rows.length - 1;
            return pw.TableRow(
              decoration: isHighlighted
                  ? pw.BoxDecoration(color: _surfaceBlue)
                  : null,
              children: <pw.Widget>[
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 9),
                  child: pw.Text(
                    row.first,
                    style: pw.TextStyle(
                      fontSize: 10.5,
                      color: _textMuted,
                      fontWeight: isHighlighted
                          ? pw.FontWeight.bold
                          : pw.FontWeight.normal,
                    ),
                  ),
                ),
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 9),
                  child: pw.Text(
                    row.length > 1 ? row[1] : '',
                    style: pw.TextStyle(
                      fontSize: 10.5,
                      fontWeight: isHighlighted
                          ? pw.FontWeight.bold
                          : pw.FontWeight.bold,
                      color: _textPrimary,
                    ),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }

  pw.Widget _buildFooterNote() {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: pw.BoxDecoration(
        color: _surfaceBlue,
        borderRadius: pw.BorderRadius.circular(14),
      ),
      child: pw.Text(
        'This invoice summary is generated digitally by Garage Hub for workshop records and customer service reference.',
        style: pw.TextStyle(
          color: _textMuted,
          fontSize: 9.5,
          lineSpacing: 2,
        ),
      ),
    );
  }

  String _valueOrFallback(String value) {
    final String trimmed = value.trim();
    return trimmed.isEmpty ? AppConstants.noInformationYet.tr : trimmed;
  }

  String _findRowValue(List<DetailInfoRow> rows, List<String> candidateLabels) {
    for (final DetailInfoRow row in rows) {
      final String label = row.label.trim().toLowerCase();
      for (final String candidate in candidateLabels) {
        if (label == candidate.trim().toLowerCase()) {
          return _valueOrFallback(row.value);
        }
      }
    }
    return AppConstants.noInformationYet.tr;
  }

  String _findVehicleNumber(JobCard jobCard) {
    return _findRowValue(jobCard.details.vehicleInfo, <String>[
      AppConstants.vehicleNumberLabelText.tr,
      'Vehicle Number',
      'Vehicle No.',
    ]);
  }

  String _buildFileName(JobCard jobCard) {
    final String safeId = (jobCard.jobId.isNotEmpty ? jobCard.jobId : jobCard.recordId)
        .replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    return '${safeId}_invoice.pdf';
  }
}
