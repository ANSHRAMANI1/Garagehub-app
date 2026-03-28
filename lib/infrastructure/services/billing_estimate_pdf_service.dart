import 'dart:typed_data';

import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/models/billing_estimate_model.dart';
import 'package:garage_hub/infrastructure/services/pdf_download_helper.dart';

class BillingEstimatePdfService {
  BillingEstimatePdfService()
    : _currencyFormatter = NumberFormat.decimalPattern(),
      _dateFormatter = DateFormat('dd MMM yyyy, hh:mm a');

  static final PdfColor _brandBlue = PdfColor.fromHex('#0F4C81');
  static final PdfColor _surfaceBlue = PdfColor.fromHex('#FAFBFC');
  static final PdfColor _surfaceMuted = PdfColor.fromHex('#F6F8FA');
  static final PdfColor _lineColor = PdfColor.fromHex('#D7E3F1');
  static final PdfColor _textPrimary = PdfColor.fromHex('#1C2733');
  static final PdfColor _textMuted = PdfColor.fromHex('#6B7A89');

  final NumberFormat _currencyFormatter;
  final DateFormat _dateFormatter;

  Future<String?> saveEstimatePdf(BillingEstimateModel estimate) async {
    final Uint8List bytes = await buildEstimatePdfBytes(estimate);
    return savePdfBytes(bytes, _buildFileName(estimate));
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
          pw.SizedBox(height: 16),
          _buildSummaryStrip(estimate),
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
          _buildPartDetailsCard(estimate),
          pw.SizedBox(height: 18),
          _buildCostBreakdownCard(estimate),
          pw.SizedBox(height: 20),
          _buildFooterNote(),
        ],
      ),
    );

    return document.save();
  }

  pw.Widget _buildHeader(BillingEstimateModel estimate) {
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
                      AppConstants.estimateDetailsTitleText.tr,
                      style: pw.TextStyle(
                        color: _textPrimary,
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 6),
                    pw.Text(
                      'Prepared for service approval and customer confirmation.',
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
                width: 150,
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
                      AppConstants.estimateIdLabelText.tr,
                      _valueOrFallback(estimate.id),
                    ),
                    pw.SizedBox(height: 10),
                    _buildHeaderMeta(
                      AppConstants.dateText.tr,
                      _dateFormatter.format(estimate.createdAt),
                    ),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Container(
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: _surfaceMuted,
              border: pw.Border.all(color: _lineColor),
              borderRadius: pw.BorderRadius.circular(16),
            ),
            child: pw.Row(
              children: <pw.Widget>[
                pw.Expanded(
                  child: _buildStatusPill(
                    label: AppConstants.statusText.tr,
                    value: _valueOrFallback(_statusLabelForPdf(estimate.status)),
                    isApproved: estimate.status.toLowerCase() != 'rejected',
                  ),
                ),
                pw.SizedBox(width: 12),
                pw.Expanded(
                  child: _buildStatusPill(
                    label: AppConstants.totalLabelText.tr,
                    value: _formatCurrency(estimate.totalAmount),
                  ),
                ),
              ],
            ),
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

  pw.Widget _buildStatusPill({
    required String label,
    required String value,
    bool? isApproved,
  }) {
    final PdfColor background = isApproved == null
        ? PdfColors.white
        : isApproved
        ? PdfColor.fromHex('#F3FAF6')
        : PdfColor.fromHex('#FCF4F4');
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: pw.BoxDecoration(
        color: background,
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

  pw.Widget _buildSummaryStrip(BillingEstimateModel estimate) {
    return pw.Row(
      children: <pw.Widget>[
        pw.Expanded(
          child: _buildSummaryTile(
            'Part Price',
            _formatCurrency(estimate.partPrice),
          ),
        ),
        pw.SizedBox(width: 12),
        pw.Expanded(
          child: _buildSummaryTile(
            'Labor Cost',
            _formatCurrency(estimate.laborCost),
          ),
        ),
        pw.SizedBox(width: 12),
        pw.Expanded(
          child: _buildSummaryTile(
            'GST',
            '${_formatCurrency(estimate.gstAmount)} (18%)',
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

  pw.Widget _buildPartDetailsCard(BillingEstimateModel estimate) {
    return _buildSingleSectionCard(
      title: AppConstants.partsInformationText.tr,
      subtitle: 'Component and quantity selected for this estimate.',
      child: pw.Table(
        border: pw.TableBorder(
          horizontalInside: pw.BorderSide(color: _lineColor, width: 0.7),
        ),
        columnWidths: <int, pw.TableColumnWidth>{
          0: const pw.FlexColumnWidth(1.1),
          1: const pw.FlexColumnWidth(2.2),
          2: const pw.FlexColumnWidth(0.9),
          3: const pw.FlexColumnWidth(1.1),
        },
        children: <pw.TableRow>[
          _buildTableHeaderRow(<String>[
            AppConstants.partCodeLabelText.tr,
            AppConstants.partNameLabelText.tr,
            AppConstants.quantityRequiredLabelText.tr,
            AppConstants.priceLabelText.tr,
          ]),
          _buildTableValueRow(<String>[
            _valueOrFallback(estimate.partCode),
            _valueOrFallback(estimate.partName),
            estimate.quantityRequired.toString(),
            _formatCurrency(estimate.partPrice),
          ]),
        ],
      ),
    );
  }

  pw.Widget _buildCostBreakdownCard(BillingEstimateModel estimate) {
    return _buildSingleSectionCard(
      title: AppConstants.estimatedCostText.tr,
      subtitle: 'Final payable amount including taxes and labor.',
      child: pw.Column(
        children: <pw.Widget>[
          _buildAmountRow(
            AppConstants.partsCostLabelText.tr,
            _formatCurrency(estimate.partsCost),
          ),
          _buildAmountRow(
            AppConstants.laborCostLabelText.tr,
            _formatCurrency(estimate.laborCost),
          ),
          _buildAmountRow(
            AppConstants.gstLabelText.tr,
            '${_formatCurrency(estimate.gstAmount)} (18%)',
          ),
          pw.SizedBox(height: 12),
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: pw.BoxDecoration(
              color: _surfaceMuted,
              border: pw.Border.all(color: _lineColor),
              borderRadius: pw.BorderRadius.circular(14),
            ),
            child: pw.Row(
              children: <pw.Widget>[
                pw.Text(
                  AppConstants.totalLabelText.tr,
                  style: pw.TextStyle(
                    color: _textPrimary,
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Spacer(),
                pw.Text(
                  _formatCurrency(estimate.totalAmount),
                  style: pw.TextStyle(
                    color: _brandBlue,
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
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
        borderRadius: pw.BorderRadius.circular(20),
        border: pw.Border.all(color: _lineColor),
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

  pw.Widget _buildSectionTable(String title, List<List<String>> rows) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: <pw.Widget>[
        pw.Text(
          title,
          style: pw.TextStyle(
            fontSize: 13,
            fontWeight: pw.FontWeight.bold,
            color: _textPrimary,
          ),
        ),
        pw.SizedBox(height: 14),
        pw.Table(
          columnWidths: <int, pw.TableColumnWidth>{
            0: const pw.FlexColumnWidth(1.1),
            1: const pw.FlexColumnWidth(1.2),
          },
          border: pw.TableBorder(
            horizontalInside: pw.BorderSide(color: _lineColor, width: 0.7),
          ),
          children: rows.map((List<String> row) {
            return pw.TableRow(
              children: <pw.Widget>[
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 9),
                  child: pw.Text(
                    row[0],
                    style: pw.TextStyle(
                      fontSize: 10,
                      color: _textMuted,
                    ),
                  ),
                ),
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 9),
                  child: pw.Align(
                    alignment: pw.Alignment.centerRight,
                    child: pw.Text(
                      row[1],
                      textAlign: pw.TextAlign.right,
                      style: pw.TextStyle(
                        fontSize: 10.5,
                        color: _textPrimary,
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

  pw.TableRow _buildTableHeaderRow(List<String> values) {
    return pw.TableRow(
      decoration: pw.BoxDecoration(color: _surfaceBlue),
      children: values.map((String value) {
        return pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: pw.Text(
            value,
            style: pw.TextStyle(
              color: _textMuted,
              fontSize: 9.5,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        );
      }).toList(),
    );
  }

  pw.TableRow _buildTableValueRow(List<String> values) {
    return pw.TableRow(
      children: values.map((String value) {
        return pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          child: pw.Text(
            value,
            style: pw.TextStyle(
              color: _textPrimary,
              fontSize: 10.5,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        );
      }).toList(),
    );
  }

  pw.Widget _buildAmountRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 10),
      child: pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: pw.BoxDecoration(
          color: _surfaceBlue,
          borderRadius: pw.BorderRadius.circular(12),
        ),
        child: pw.Row(
          children: <pw.Widget>[
            pw.Text(
              label,
              style: pw.TextStyle(
                color: _textMuted,
                fontSize: 10,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.Spacer(),
            pw.Text(
              value,
              style: pw.TextStyle(
                color: _textPrimary,
                fontSize: 10.5,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  pw.Widget _buildFooterNote() {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: pw.BoxDecoration(
        color: _surfaceBlue,
        borderRadius: pw.BorderRadius.circular(14),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: <pw.Widget>[
          pw.Container(
            width: 8,
            height: 8,
            margin: const pw.EdgeInsets.only(top: 4),
            decoration: const pw.BoxDecoration(
              color: PdfColors.blueGrey,
              shape: pw.BoxShape.circle,
            ),
          ),
          pw.SizedBox(width: 8),
          pw.Expanded(
            child: pw.Text(
              'This estimate is generated digitally by Garage Hub and is intended for workshop approval, customer communication, and service planning.',
              style: pw.TextStyle(
                color: _textMuted,
                fontSize: 9.5,
                lineSpacing: 2,
              ),
            ),
          ),
        ],
      ),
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
