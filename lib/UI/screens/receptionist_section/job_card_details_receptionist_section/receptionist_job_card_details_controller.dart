import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/models/job_card_creation_model.dart';

class ReceptionistJobCardDetailsController extends GetxController {
  final NumberFormat _currencyFormatter = NumberFormat.decimalPattern();
  final DateFormat _dateFormatter = DateFormat('dd MMM yyyy');

  late JobCardCreationModel jobCard;

  @override
  void onInit() {
    super.onInit();
    final dynamic args = Get.arguments;
    if (args is Map && args['jobCard'] is JobCardCreationModel) {
      jobCard = args['jobCard'] as JobCardCreationModel;
    } else {
      jobCard = JobCardCreationModel(
        jobCardNumber: AppConstants.sampleJobIdText.tr,
        status: 'completed',
        customerName: AppConstants.sampleCustomerNameText.tr,
        vehicleNumber: AppConstants.sampleVehicleNumberText.tr,
      );
    }
  }

  void onBackTap() {
    Get.back();
  }

  void onHomeTap() {
    Get.offAllNamed(RoutesConstants.homeReceptionistScreen);
  }

  void onSearchTap() {}

  void onStatusTimelineTap() {}

  String get formattedAmount {
    final int total =
        _parseAmount(jobCard.laborCost) + _parseAmount(jobCard.partsCost);
    return '${AppConstants.currencySymbol.tr}${_currencyFormatter.format(total)}';
  }

  String get formattedLaborCost =>
      _formatCurrency(jobCard.laborCost);

  String get formattedPartsCost =>
      _formatCurrency(jobCard.partsCost);

  String get formattedTotalCost => formattedAmount;

  String get formattedAssignedDate {
    final DateTime? parsed = _parseAssignedDate(jobCard.assignedDateTime);
    return _dateFormatter.format(
      parsed ?? jobCard.createdAt ?? DateTime.now(),
    );
  }

  String get jobCardId =>
      jobCard.jobCardNumber.isNotEmpty ? jobCard.jobCardNumber : jobCard.id;

  String get statusLabel => _statusLabel(jobCard.status);

  String get customerName => jobCard.customerName;

  String get vehicleNumber => jobCard.vehicleNumber;

  String _statusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return AppConstants.completedStatusText.tr;
      case 'testing':
        return AppConstants.testingStatusText.tr;
      case 'pending':
      default:
        return AppConstants.pendingStatusText.tr;
    }
  }

  int _parseAmount(String value) {
    final String cleaned = value.replaceAll(RegExp('[^0-9]'), '');
    return int.tryParse(cleaned) ?? 0;
  }

  String _formatCurrency(String value) {
    final int amount = _parseAmount(value);
    if (amount == 0) {
      return AppConstants.noInformationYet.tr;
    }
    return '${AppConstants.currencySymbol.tr}${_currencyFormatter.format(amount)}';
  }

  DateTime? _parseAssignedDate(String raw) {
    if (raw.trim().isEmpty) {
      return null;
    }
    try {
      return DateFormat('dd-MM-yyyy').parse(raw);
    } catch (_) {
      return null;
    }
  }
}
