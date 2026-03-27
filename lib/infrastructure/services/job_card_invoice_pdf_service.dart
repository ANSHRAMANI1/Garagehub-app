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
          _buildDualSection(
            leftTitle: AppConstants.partsInformationText.tr,
            rightTitle: AppConstants.estimatedCostText.tr,
            leftRows: jobCard.details.partsInfo
                .map((DetailInfoRow row) => <String>[row.label, row.value])
                .toList(),
            rightRows: jobCard.details.estimatedCost
                .map((CostInfoRow row) => <String>[row.label, row.value])
                .toList(),
          ),
          if (jobCard.details.workDetails.complaint.trim().isNotEmpty) ...[
            pw.SizedBox(height: 18),
            _buildWideSection(
              title: AppConstants.workRequestedDetailsText.tr,
              rows: <List<String>>[
                <String>[
                  AppConstants.serviceTypeLabelText.tr,
                  _valueOrFallback(jobCard.details.workDetails.serviceType),
                ],
                <String>[
                  AppConstants.customerComplaintLabelText.tr,
                  _valueOrFallback(jobCard.details.workDetails.complaint),
                ],
              ],
            ),
          ],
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
      padding: const pw.EdgeInsets.all(20),
      decoration: pw.BoxDecoration(
        borderRadius: pw.BorderRadius.circular(16),
        color: PdfColor.fromHex('#015198'),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: <pw.Widget>[
          pw.Text(
            'Garage Hub',
            style: pw.TextStyle(
              color: PdfColors.white,
              fontSize: 24,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            AppConstants.downloadInvoiceText.tr,
            style: const pw.TextStyle(color: PdfColors.white, fontSize: 12),
          ),
          pw.SizedBox(height: 16),
          pw.Wrap(
            spacing: 24,
            runSpacing: 8,
            children: <pw.Widget>[
              _buildHeaderMeta('Job Card ID', _valueOrFallback(jobCard.jobId)),
              _buildHeaderMeta(
                AppConstants.statusText.tr,
                _valueOrFallback(jobCard.status.label),
              ),
              _buildHeaderMeta(
                AppConstants.dateText.tr,
                _dateFormatter.format(DateTime.now()),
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
            color: PdfColors.white,
            fontSize: 10,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 3),
        pw.Text(
          value,
          style: const pw.TextStyle(color: PdfColors.white, fontSize: 11),
        ),
      ],
    );
  }

  pw.Widget _buildDualSection({
    required String leftTitle,
    required String rightTitle,
    required List<List<String>> leftRows,
    required List<List<String>> rightRows,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(18),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        border: pw.Border.all(color: PdfColor.fromHex('#E0EFFE')),
        borderRadius: pw.BorderRadius.circular(16),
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

  pw.Widget _buildWideSection({
    required String title,
    required List<List<String>> rows,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(18),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        border: pw.Border.all(color: PdfColor.fromHex('#E0EFFE')),
        borderRadius: pw.BorderRadius.circular(16),
      ),
      child: _buildSectionTable(title, rows),
    );
  }

  pw.Widget _buildSectionTable(String title, List<List<String>> rows) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: <pw.Widget>[
        pw.Text(
          title,
          style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 12),
        pw.Table(
          columnWidths: <int, pw.TableColumnWidth>{
            0: const pw.FlexColumnWidth(1.1),
            1: const pw.FlexColumnWidth(1.3),
          },
          border: pw.TableBorder.symmetric(
            inside: pw.BorderSide(color: PdfColor.fromHex('#F0F0F0')),
          ),
          children: rows.map((List<String> row) {
            return pw.TableRow(
              children: <pw.Widget>[
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 7),
                  child: pw.Text(
                    row.first,
                    style: pw.TextStyle(
                      fontSize: 10.5,
                      color: PdfColor.fromHex('#4A4A4A'),
                    ),
                  ),
                ),
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 7),
                  child: pw.Text(
                    row.length > 1 ? row[1] : '',
                    style: pw.TextStyle(
                      fontSize: 10.5,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColor.fromHex('#111111'),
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

  String _valueOrFallback(String value) {
    final String trimmed = value.trim();
    return trimmed.isEmpty ? AppConstants.noInformationYet.tr : trimmed;
  }

  String _buildFileName(JobCard jobCard) {
    final String safeId = (jobCard.jobId.isNotEmpty ? jobCard.jobId : jobCard.recordId)
        .replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    return '${safeId}_invoice.pdf';
  }
}
