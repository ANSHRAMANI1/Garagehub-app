import 'dart:io';
import 'dart:typed_data';

import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/models/billing_estimate_model.dart';

class BillingEstimatePdfService {
  BillingEstimatePdfService()
    : _currencyFormatter = NumberFormat.decimalPattern(),
      _dateFormatter = DateFormat('dd MMM yyyy, hh:mm a');

  final NumberFormat _currencyFormatter;
  final DateFormat _dateFormatter;

  Future<File> saveEstimatePdf(BillingEstimateModel estimate) async {
    final Directory targetDirectory = await _resolveDownloadDirectory();
    if (!targetDirectory.existsSync()) {
      await targetDirectory.create(recursive: true);
    }

    final File pdfFile = File(
      '${targetDirectory.path}/${_buildFileName(estimate)}',
    );
    final Uint8List bytes = await buildEstimatePdfBytes(estimate);
    await pdfFile.writeAsBytes(bytes, flush: true);
    return pdfFile;
  }

  Future<Uint8List> buildEstimatePdfBytes(BillingEstimateModel estimate) async {
    final pw.Document document = pw.Document();

    document.addPage(
      pw.MultiPage(
        pageTheme: const pw.PageTheme(
          pageFormat: PdfPageFormat.a4,
          margin: pw.EdgeInsets.all(28),
        ),
        build: (pw.Context context) => <pw.Widget>[
          _buildHeader(estimate),
          pw.SizedBox(height: 18),
          _buildDualSection(
            leftTitle: AppConstants.customerInformationText.tr,
            rightTitle: AppConstants.vehicleInformationText.tr,
            leftRows: <List<String>>[
              <String>[
                AppConstants.customerNameLabelText.tr,
                _valueOrFallback(estimate.customerName),
              ],
              <String>[
                AppConstants.emailLabelText.tr,
                _valueOrFallback(estimate.email),
              ],
              <String>[
                AppConstants.mobileNumberLabelText.tr,
                _valueOrFallback(estimate.mobileNumber),
              ],
              <String>[
                AppConstants.addressLabelText.tr,
                _valueOrFallback(estimate.address),
              ],
            ],
            rightRows: <List<String>>[
              <String>[
                AppConstants.brandNameLabelText.tr,
                _valueOrFallback(estimate.brandName),
              ],
              <String>[
                AppConstants.vehicleTypeLabelText.tr,
                _valueOrFallback(estimate.vehicleType),
              ],
              <String>[
                AppConstants.vehicleNumberLabelText.tr,
                _valueOrFallback(estimate.vehicleNumber),
              ],
              <String>[
                AppConstants.fuelTypeLabelText.tr,
                _valueOrFallback(estimate.fuelType),
              ],
              <String>[
                AppConstants.vehicleMakeLabelText.tr,
                _valueOrFallback(estimate.vehicleMake),
              ],
              <String>[
                AppConstants.yearOfManufactureLabelText.tr,
                _valueOrFallback(estimate.yearOfManufacture),
              ],
            ],
          ),
          pw.SizedBox(height: 18),
          _buildDualSection(
            leftTitle: AppConstants.partsInformationText.tr,
            rightTitle: AppConstants.estimatedCostText.tr,
            leftRows: <List<String>>[
              <String>[
                AppConstants.partCodeLabelText.tr,
                _valueOrFallback(estimate.partCode),
              ],
              <String>[
                AppConstants.partNameLabelText.tr,
                _valueOrFallback(estimate.partName),
              ],
              <String>[
                AppConstants.quantityRequiredLabelText.tr,
                estimate.quantityRequired.toString(),
              ],
              <String>[
                AppConstants.priceLabelText.tr,
                _formatCurrency(estimate.partPrice),
              ],
            ],
            rightRows: <List<String>>[
              <String>[
                AppConstants.laborCostLabelText.tr,
                _formatCurrency(estimate.laborCost),
              ],
              <String>[
                AppConstants.partsCostLabelText.tr,
                _formatCurrency(estimate.partsCost),
              ],
              <String>[
                AppConstants.gstLabelText.tr,
                '${_formatCurrency(estimate.gstAmount)} (18%)',
              ],
              <String>[
                AppConstants.totalLabelText.tr,
                _formatCurrency(estimate.totalAmount),
              ],
            ],
          ),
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

  pw.Widget _buildHeader(BillingEstimateModel estimate) {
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
            AppConstants.estimateDetailsTitleText.tr,
            style: const pw.TextStyle(color: PdfColors.white, fontSize: 12),
          ),
          pw.SizedBox(height: 16),
          pw.Wrap(
            spacing: 24,
            runSpacing: 8,
            children: <pw.Widget>[
              _buildHeaderMeta(
                AppConstants.estimateIdLabelText.tr,
                _valueOrFallback(estimate.id),
              ),
              _buildHeaderMeta(
                AppConstants.statusText.tr,
                _valueOrFallback(_statusLabelForPdf(estimate.status)),
              ),
              _buildHeaderMeta(
                AppConstants.dateText.tr,
                _dateFormatter.format(estimate.createdAt),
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
            1: const pw.FlexColumnWidth(1.2),
          },
          border: pw.TableBorder.symmetric(
            inside: pw.BorderSide(color: PdfColor.fromHex('#F0F0F0')),
          ),
          children: rows.map((List<String> row) {
            return pw.TableRow(
              children: <pw.Widget>[
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 8),
                  child: pw.Text(
                    row[0],
                    style: const pw.TextStyle(
                      fontSize: 10,
                      color: PdfColors.grey700,
                    ),
                  ),
                ),
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 8),
                  child: pw.Align(
                    alignment: pw.Alignment.centerRight,
                    child: pw.Text(
                      row[1],
                      textAlign: pw.TextAlign.right,
                      style: pw.TextStyle(
                        fontSize: 10.5,
                        fontWeight: row[0] == AppConstants.totalLabelText.tr
                            ? pw.FontWeight.bold
                            : pw.FontWeight.normal,
                      ),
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

  String _formatCurrency(int amount) {
    return 'INR ${_currencyFormatter.format(amount)}';
  }

  String _statusLabelForPdf(String status) {
    switch (status.toLowerCase()) {
      case 'rejected':
        return AppConstants.rejectedStatusText.tr;
      case 'approved':
      default:
        return AppConstants.approvedStatusText.tr;
    }
  }

  String _valueOrFallback(String value) {
    final String trimmed = value.trim();
    return trimmed.isEmpty ? AppConstants.noInformationYet.tr : trimmed;
  }

  String _buildFileName(BillingEstimateModel estimate) {
    final String safeId = (estimate.id.isEmpty ? 'estimate' : estimate.id)
        .replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    return '${safeId}_invoice.pdf';
  }
}
