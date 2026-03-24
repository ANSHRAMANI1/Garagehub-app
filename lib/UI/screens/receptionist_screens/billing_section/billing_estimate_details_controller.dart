import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/models/billing_estimate_model.dart';

class BillingEstimateDetailsController extends GetxController {
  final NumberFormat _currencyFormatter = NumberFormat.decimalPattern();
  late final BillingEstimateModel estimate;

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

  void onShareTap() {
    Get.snackbar(AppConstants.share.tr, AppConstants.sharePrepare.tr);
  }

  void onDownloadTap() {
    Get.snackbar(
      AppConstants.downloadInvoiceText.tr,
      AppConstants.downloadPreparingText.tr,
    );
  }
}
