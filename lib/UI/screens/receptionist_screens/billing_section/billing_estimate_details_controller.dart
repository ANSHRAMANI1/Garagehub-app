import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:intl/intl.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/models/billing_estimate_model.dart';
import 'package:garage_hub/infrastructure/services/billing_estimate_pdf_service.dart';
import 'package:share_plus/share_plus.dart';

class BillingEstimateDetailsController extends GetxController {
  final NumberFormat _currencyFormatter = NumberFormat.decimalPattern();
  final BillingEstimatePdfService _pdfService = BillingEstimatePdfService();
  late final BillingEstimateModel estimate;
  bool isExporting = false;

  @override
  void onInit() {
    super.onInit();
    final dynamic args = Get.arguments;
    if (args is Map<String, dynamic> &&
        args['estimate'] is BillingEstimateModel) {
      estimate = args['estimate'] as BillingEstimateModel;
      return;
    }

    estimate = BillingEstimateModel(
      id: 'EST-0001',
      customerName: 'Ravi Patel',
      email: 'ravi.patel@gmail.com',
      mobileNumber: '9898099873',
      address: 'Katargam, Surat',
      brandName: 'Maruti Suzuki',
      vehicleType: 'Sedan',
      vehicleNumber: 'GJ 01 BD 1234',
      fuelType: 'Petrol',
      vehicleMake: 'Swift VXi',
      yearOfManufacture: '2018',
      laborCost: 2850,
      partsCost: 5600,
      partName: 'Engine Oil 5W30',
      partCode: 'PC-001',
      quantityRequired: 2,
      partPrice: 1200,
    );
  }

  String formatCurrency(int amount) {
    return '${AppConstants.currencySymbol.tr}${_currencyFormatter.format(amount)}';
  }

  String get statusLabel {
    switch (estimate.status.toLowerCase()) {
      case 'rejected':
        return AppConstants.rejectedStatusText.tr;
      case 'approved':
      default:
        return AppConstants.approvedStatusText.tr;
    }
  }

  String get gstLabel => '18%';

  void onBackTap() {
    Get.back<void>();
  }

  void onHomeTap() {
    Get.offAllNamed(RoutesConstants.homeReceptionistScreen);
  }

  void onSearchTap() {}

  Future<void> onShareTap() async {
    if (isExporting) {
      return;
    }

    Get.snackbar(AppConstants.share.tr, AppConstants.sharePrepare.tr);
    isExporting = true;
    update();

    try {
      final String subject =
          '${AppConstants.estimateDetailsTitleText.tr} ${estimate.id}';
      if (kIsWeb) {
        final Uint8List bytes = await _pdfService.buildEstimatePdfBytes(
          estimate,
        );
        await SharePlus.instance.share(
          ShareParams(
            files: <XFile>[
              XFile.fromData(
                bytes,
                mimeType: 'application/pdf',
                name: '${estimate.id}_invoice.pdf',
              ),
            ],
            subject: subject,
            text: subject,
          ),
        );
      } else {
        final String? filePath = await _pdfService.saveEstimatePdf(estimate);
        if (filePath == null || filePath.trim().isEmpty) {
          throw StateError('Unable to save estimate PDF');
        }
        await SharePlus.instance.share(
          ShareParams(
            files: <XFile>[XFile(filePath)],
            subject: subject,
            text: subject,
          ),
        );
      }
    } catch (_) {
      Get.snackbar(
        AppConstants.errorText.tr,
        AppConstants.estimatePdfShareFailedText.tr,
        backgroundColor: ColorConstants.red,
        colorText: ColorConstants.white,
      );
    } finally {
      isExporting = false;
      update();
    }
  }

  Future<void> onDownloadTap() async {
    if (isExporting) {
      return;
    }

    Get.snackbar(
      AppConstants.downloadInvoiceText.tr,
      AppConstants.downloadPreparingText.tr,
    );
    isExporting = true;
    update();

    try {
      final String? filePath = await _pdfService.saveEstimatePdf(estimate);
      if (filePath == null || filePath.trim().isEmpty) {
        throw StateError('Unable to save estimate PDF');
      }
      Get.snackbar(
        AppConstants.successText.tr,
        kIsWeb
            ? '${AppConstants.estimatePdfSavedText.tr} Browser download started.'
            : AppConstants.estimatePdfSavedText.tr,
        backgroundColor: ColorConstants.green,
        colorText: ColorConstants.white,
      );
    } catch (_) {
      Get.snackbar(
        AppConstants.errorText.tr,
        AppConstants.estimatePdfDownloadFailedText.tr,
        backgroundColor: ColorConstants.red,
        colorText: ColorConstants.white,
      );
    } finally {
      isExporting = false;
      update();
    }
  }
}
