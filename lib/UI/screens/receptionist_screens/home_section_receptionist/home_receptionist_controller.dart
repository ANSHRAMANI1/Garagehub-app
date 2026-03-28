import 'dart:async';
import 'dart:developer';
import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/storage_constants.dart';
import 'package:garage_hub/infrastructure/models/billing_estimate_model.dart';
import 'package:garage_hub/infrastructure/models/customer_record_model.dart';
import 'package:garage_hub/infrastructure/models/inventory_record_models.dart';
import 'package:garage_hub/infrastructure/models/job_card_creation_model.dart';
import 'package:garage_hub/infrastructure/models/job_card_status.dart';
import 'package:garage_hub/infrastructure/models/receptionist_home_models.dart';
import 'package:garage_hub/infrastructure/services/auth_service.dart';
import 'package:garage_hub/infrastructure/services/billing_service.dart';
import 'package:garage_hub/infrastructure/services/customer_service.dart';
import 'package:garage_hub/infrastructure/services/inventory_service.dart';
import 'package:garage_hub/infrastructure/services/job_card_service.dart';
import 'package:garage_hub/infrastructure/services/pdf_download_helper.dart';
import 'package:garage_hub/infrastructure/shared/shared_preference_service.dart';

class HomeReceptionistController extends GetxController {
  static const String jobCardCanvasUpdateId = 'job_card_canvas';
  final TextEditingController searchController = TextEditingController();
  final ScrollController jobCardGridScrollController = ScrollController();
  final GlobalKey jobCardGridViewKey = GlobalKey();
  final NumberFormat _currencyFormatter = NumberFormat.decimalPattern();
  final DateFormat _dateFormatter = DateFormat('dd MMM yyyy');
  final JobCardService _jobCardService = JobCardService();
  final BillingService _billingService = BillingService.to;
  final InventoryService _inventoryService = InventoryService.to;
  StreamSubscription<List<JobCardCreationModel>>? _jobCardSubscription;
  StreamSubscription<List<CustomerRecordModel>>? _customerSubscription;
  StreamSubscription<List<BillingEstimateModel>>? _billingSubscription;
  StreamSubscription<List<PartRecordModel>>? _partSubscription;
  StreamSubscription<List<VendorRecordModel>>? _vendorSubscription;
  StreamSubscription<List<PurchaseOrderRecordModel>>?
  _purchaseOrderSubscription;

  String userName = '';
  int selectedNavIndex = -1;
  ReceptionistHomeSection currentSection = ReceptionistHomeSection.home;

  final List<ReceptionistStatItem> stats = <ReceptionistStatItem>[];
  final List<ReceptionistJobCardItem> jobCards = <ReceptionistJobCardItem>[];
  final List<ReceptionistBillingItem> billingItems =
      <ReceptionistBillingItem>[];
  final List<ReceptionistEarningItem> earningItems =
      <ReceptionistEarningItem>[];
  final List<ReceptionistEarningMetric> earningMetrics =
      <ReceptionistEarningMetric>[];
  final List<ReceptionistCustomerItem> customers = <ReceptionistCustomerItem>[];
  final List<ReceptionistInventoryItem> partItems =
      <ReceptionistInventoryItem>[];
  final List<ReceptionistInventoryItem> vendorItems =
      <ReceptionistInventoryItem>[];
  final List<ReceptionistInventoryItem> purchaseOrderItems =
      <ReceptionistInventoryItem>[];

  bool isSectionSearchVisible = false;
  List<ReceptionistJobCardItem> filteredJobCards = <ReceptionistJobCardItem>[];
  List<ReceptionistBillingItem> filteredBillingItems =
      <ReceptionistBillingItem>[];
  List<ReceptionistCustomerItem> filteredCustomers =
      <ReceptionistCustomerItem>[];
  List<ReceptionistInventoryItem> filteredPartItems =
      <ReceptionistInventoryItem>[];
  List<ReceptionistInventoryItem> filteredVendorItems =
      <ReceptionistInventoryItem>[];
  List<ReceptionistInventoryItem> filteredPurchaseOrderItems =
      <ReceptionistInventoryItem>[];
  List<ReceptionistEarningItem> filteredEarningItems =
      <ReceptionistEarningItem>[];
  String selectedJobCardFilter = 'All';
  String selectedBillingFilter = 'All';
  String selectedCustomerFilter = 'All';
  String selectedInventoryFilter = 'All';
  ReceptionistInventoryTab selectedInventoryTab = ReceptionistInventoryTab.part;
  bool isJobCardCanvasView = false;

  @override
  void onInit() {
    super.onInit();
    _loadUserData();
    _loadDemoData();
    _listenJobCards();
    _listenCustomers();
    _listenBillingEstimates();
    _listenInventory();
    _applySearch();
    _applyInitialSection();
  }

  @override
  void onClose() {
    searchController.dispose();
    jobCardGridScrollController.dispose();
    _jobCardSubscription?.cancel();
    _customerSubscription?.cancel();
    _billingSubscription?.cancel();
    _partSubscription?.cancel();
    _vendorSubscription?.cancel();
    _purchaseOrderSubscription?.cancel();
    super.onClose();
  }

  void _applyInitialSection() {
    final dynamic args = Get.arguments;
    if (args is Map && args['openJobCard'] == true) {
      selectedNavIndex = 0;
      currentSection = ReceptionistHomeSection.jobCard;
      update();
    }
  }

  Future<void> _loadUserData() async {
    try {
      final user = AuthService.to.firebaseUser.value;
      if (user != null) {
        userName = user.displayName ?? user.email ?? '';
      }
    } catch (e) {
      log('ReceptionistHome → Error loading user data: $e');
    }

    if (userName.trim().isEmpty) {
      final String? cachedName = await SharedPreferenceService.getStringValue(
        StorageConstants.userName,
      );
      if (cachedName != null && cachedName.trim().isNotEmpty) {
        userName = cachedName;
      }
    }

    if (userName.trim().isEmpty) {
      userName = AppConstants.defaultUserNameText.tr;
    }

    update();
  }

  void _loadDemoData() {
    stats
      ..clear()
      ..addAll(<ReceptionistStatItem>[
        const ReceptionistStatItem(
          titleKey: AppConstants.totalCreatedJobsText,
          subtitleKey: AppConstants.thisMonthText,
          value: 0,
          leadingIcon: Icons.assignment_outlined,
          trailingIcon: Icons.trending_up_rounded,
        ),
        const ReceptionistStatItem(
          titleKey: AppConstants.totalCompleteJobsText,
          subtitleKey: AppConstants.thisMonthText,
          value: 0,
          leadingIcon: Icons.check_circle_outline,
          trailingIcon: Icons.trending_up_rounded,
        ),
        const ReceptionistStatItem(
          titleKey: AppConstants.totalPendingJobsText,
          subtitleKey: AppConstants.thisMonthText,
          value: 0,
          leadingIcon: Icons.pending_actions_outlined,
          trailingIcon: Icons.trending_up_rounded,
        ),
        const ReceptionistStatItem(
          titleKey: AppConstants.totalEarningText,
          subtitleKey: AppConstants.thisMonthText,
          value: 0,
          leadingIcon: Icons.account_balance_wallet_outlined,
          trailingIcon: Icons.trending_up_rounded,
        ),
      ]);

    jobCards.clear();

    billingItems.clear();
    filteredBillingItems = List<ReceptionistBillingItem>.from(billingItems);

    earningMetrics
      ..clear()
      ..addAll(<ReceptionistEarningMetric>[
        ReceptionistEarningMetric(
          title: 'Total Earning',
          subtitle: 'This month',
          value: formatCurrency(0),
          icon: Icons.account_balance_wallet_outlined,
        ),
        ReceptionistEarningMetric(
          title: 'Paid jobs',
          subtitle: 'This month',
          value: '0',
          icon: Icons.trending_up_rounded,
        ),
        ReceptionistEarningMetric(
          title: 'Pending collection',
          subtitle: 'This month',
          value: formatCurrency(0),
          icon: Icons.trending_down_rounded,
        ),
      ]);

    filteredPartItems = List<ReceptionistInventoryItem>.from(partItems);
    filteredVendorItems = List<ReceptionistInventoryItem>.from(vendorItems);
    filteredPurchaseOrderItems = List<ReceptionistInventoryItem>.from(
      purchaseOrderItems,
    );
    filteredEarningItems = List<ReceptionistEarningItem>.from(earningItems);
  }

  void _listenJobCards() {
    _jobCardSubscription?.cancel();
    _jobCardSubscription = _jobCardService.watchJobCards().listen((
      List<JobCardCreationModel> data,
    ) {
      final List<ReceptionistJobCardItem> mappedItems =
          data.map(_mapJobCardToItem).toList()..sort(_compareJobCardItems);
      jobCards
        ..clear()
        ..addAll(mappedItems);
      _syncEarningsFromJobCards(data);
      _applySearch();
      update();
    });
  }

  void _listenCustomers() {
    _customerSubscription?.cancel();
    _customerSubscription = CustomerService.to.watchCustomers().listen((
      List<CustomerRecordModel> data,
    ) {
      customers
        ..clear()
        ..addAll(data);
      _applySearch();
      update();
    });
  }

  void _listenBillingEstimates() {
    _billingSubscription?.cancel();
    _billingSubscription = _billingService.watchEstimates().listen((
      List<BillingEstimateModel> data,
    ) {
      billingItems
        ..clear()
        ..addAll(data.map(_mapBillingToItem));
      _applySearch();
      update();
    });
  }

  void _listenInventory() {
    _partSubscription?.cancel();
    _vendorSubscription?.cancel();
    _purchaseOrderSubscription?.cancel();

    _partSubscription = _inventoryService.watchParts().listen((
      List<PartRecordModel> data,
    ) {
      partItems
        ..clear()
        ..addAll(data.map(_mapPartToItem));
      _applySearch();
      update();
    });

    _vendorSubscription = _inventoryService.watchVendors().listen((
      List<VendorRecordModel> data,
    ) {
      vendorItems
        ..clear()
        ..addAll(data.map(_mapVendorToItem));
      _applySearch();
      update();
    });

    _purchaseOrderSubscription = _inventoryService.watchPurchaseOrders().listen(
      (List<PurchaseOrderRecordModel> data) {
        purchaseOrderItems
          ..clear()
          ..addAll(data.map(_mapPurchaseOrderToItem));
        _applySearch();
        update();
      },
    );
  }

  ReceptionistJobCardItem _mapJobCardToItem(JobCardCreationModel model) {
    final ReceptionistStatusTone tone = _statusToneForCode(model.statusEnum);
    final int amount =
        _parseAmount(model.laborCost) + _parseAmount(model.partsCost);

    final DateTime date = model.createdAt ?? DateTime.now();

    return ReceptionistJobCardItem(
      jobCard: model,
      id: model.jobCardNumber.isNotEmpty ? model.jobCardNumber : model.id,
      customerName: model.customerName,
      vehicleNumber: model.vehicleNumber,
      statusLabel: model.statusEnum.label,
      amount: amount,
      date: date,
      statusTone: tone,
    );
  }

  ReceptionistBillingItem _mapBillingToItem(BillingEstimateModel estimate) {
    final ReceptionistStatusTone tone = _billingStatusToneForCode(
      estimate.status,
    );
    return ReceptionistBillingItem(
      estimate: estimate,
      id: estimate.id,
      customerName: estimate.customerName,
      vehicleNumber: estimate.vehicleNumber,
      statusLabel: _billingStatusLabelForCode(estimate.status),
      amount: estimate.totalAmount,
      date: estimate.createdAt,
      statusTone: tone,
    );
  }

  ReceptionistInventoryItem _mapPartToItem(PartRecordModel model) {
    final String stockLabel = '${model.stockQuantity} units';
    return ReceptionistInventoryItem(
      documentId: model.documentId,
      code: model.code,
      title: model.partName,
      subtitle: model.vendorName,
      imagePath: model.imageUrl,
      status: _inventoryStockStatus(stockLabel),
      primaryMeta: stockLabel,
      secondaryMeta: model.date,
      date: model.date,
      amount: model.price,
      details: <String, String>{
        'Date': model.date,
        'Part name': model.partName,
        'Category': model.category,
        'Vendor': model.vendorName,
        'Stock': stockLabel,
        'Price': _formatRupee(model.price.toString()),
        'Manufacturer name': model.manufacturerName,
        'Warranty': model.warranty,
      },
    );
  }

  ReceptionistInventoryItem _mapVendorToItem(VendorRecordModel model) {
    return ReceptionistInventoryItem(
      documentId: model.documentId,
      code: model.code,
      title: model.vendorName,
      subtitle: model.contactPersonName,
      imagePath: model.logoUrl,
      headerSubtitle: model.email,
      status: 'Available',
      primaryMeta: model.email,
      secondaryMeta: formatDate(
        model.updatedAt ?? model.createdAt ?? DateTime.now(),
      ),
      date: formatDate(model.updatedAt ?? model.createdAt ?? DateTime.now()),
      amount: _parseAmount(model.mobileNumber),
      details: <String, String>{
        'Contact Person': model.contactPersonName,
        'Mobile no.': model.mobileNumber,
        'Vendor name': model.vendorName,
        'Address': model.address,
        'Categories Supplied': model.categories.join(', '),
        'Gender': model.gender,
      },
    );
  }

  ReceptionistInventoryItem _mapPurchaseOrderToItem(
    PurchaseOrderRecordModel model,
  ) {
    final String status = model.status.trim().isEmpty
        ? 'In Transit'
        : model.status.trim();
    return ReceptionistInventoryItem(
      documentId: model.documentId,
      code: model.code,
      title: model.vendorName,
      subtitle: model.partName,
      headerSubtitle: model.email,
      status: status,
      primaryMeta: model.email,
      secondaryMeta: model.purchaseDate,
      date: model.purchaseDate,
      amount: model.amount,
      details: <String, String>{
        'Purchase date': model.purchaseDate,
        'Status': status,
        'Mobile no.': model.mobileNumber,
        'Address': model.address,
        'Manufacturer name': model.manufacturerName,
        'Part name': model.partName,
        'Price': model.price.toString(),
        'Quantity': model.quantity.toString(),
        'Amount': _formatRupee(model.amount.toString()),
      },
    );
  }

  void _syncEarningsFromJobCards(List<JobCardCreationModel> data) {
    final List<JobCardCreationModel> completedJobs = data.where((
      JobCardCreationModel jobCard,
    ) {
      return jobCard.statusEnum == JobCardStatus.completed;
    }).toList()
      ..sort(
        (JobCardCreationModel a, JobCardCreationModel b) =>
            (b.completedAt ?? b.createdAt ?? DateTime.now()).compareTo(
              a.completedAt ?? a.createdAt ?? DateTime.now(),
            ),
      );

    earningItems
      ..clear()
      ..addAll(completedJobs.map(_mapJobCardToEarningItem));

    _rebuildEarningMetrics(completedJobs);
    _rebuildStats(data, completedJobs);
  }

  ReceptionistEarningItem _mapJobCardToEarningItem(JobCardCreationModel model) {
    final String paymentStatus = _normalizedPaymentStatus(model.paymentStatus);
    return ReceptionistEarningItem(
      jobCard: model,
      id: model.jobCardNumber.isNotEmpty ? model.jobCardNumber : model.id,
      customerName: model.customerName,
      vehicleNumber: model.vehicleNumber,
      paymentStatus: paymentStatus,
      paymentMethod: model.paymentMethod.trim(),
      amount: _parseAmount(model.laborCost) + _parseAmount(model.partsCost),
      completedAt: model.completedAt ?? model.createdAt ?? DateTime.now(),
      paymentUpdatedAt: model.paymentUpdatedAt,
      statusTone: _earningStatusTone(paymentStatus),
    );
  }

  void _rebuildEarningMetrics(List<JobCardCreationModel> completedJobs) {
    final DateTime now = DateTime.now();
    final List<JobCardCreationModel> thisMonthJobs = completedJobs.where((
      JobCardCreationModel jobCard,
    ) {
      final DateTime date = jobCard.completedAt ?? jobCard.createdAt ?? now;
      return date.year == now.year && date.month == now.month;
    }).toList();

    int totalEarnings = 0;
    int pendingCollection = 0;
    int paidJobs = 0;

    for (final JobCardCreationModel jobCard in thisMonthJobs) {
      final int amount = _parseAmount(jobCard.laborCost) + _parseAmount(jobCard.partsCost);
      totalEarnings += amount;
      if (_normalizedPaymentStatus(jobCard.paymentStatus) == 'paid') {
        paidJobs += 1;
      } else {
        pendingCollection += amount;
      }
    }

    earningMetrics
      ..clear()
      ..addAll(<ReceptionistEarningMetric>[
        ReceptionistEarningMetric(
          title: 'Total earnings',
          subtitle: 'Completed this month',
          value: formatCurrency(totalEarnings),
          icon: Icons.account_balance_wallet_outlined,
        ),
        ReceptionistEarningMetric(
          title: 'Paid jobs',
          subtitle: 'Closed this month',
          value: paidJobs.toString(),
          icon: Icons.trending_up_rounded,
        ),
        ReceptionistEarningMetric(
          title: 'Pending collection',
          subtitle: 'Unpaid completed jobs',
          value: formatCurrency(pendingCollection),
          icon: Icons.pending_actions_outlined,
        ),
      ]);
  }

  void _rebuildStats(
    List<JobCardCreationModel> allJobs,
    List<JobCardCreationModel> completedJobs,
  ) {
    final DateTime now = DateTime.now();
    final List<JobCardCreationModel> thisMonthJobs = allJobs.where((
      JobCardCreationModel jobCard,
    ) {
      final DateTime date = jobCard.createdAt ?? now;
      return date.year == now.year && date.month == now.month;
    }).toList();
    final int completedThisMonth = completedJobs.where((JobCardCreationModel jobCard) {
      final DateTime date = jobCard.completedAt ?? jobCard.createdAt ?? now;
      return date.year == now.year && date.month == now.month;
    }).length;
    final int pendingThisMonth = thisMonthJobs.where((JobCardCreationModel jobCard) {
      return jobCard.statusEnum != JobCardStatus.completed;
    }).length;
    final int totalEarning = completedJobs.fold<int>(0, (
      int total,
      JobCardCreationModel jobCard,
    ) {
      return total + _parseAmount(jobCard.laborCost) + _parseAmount(jobCard.partsCost);
    });

    stats
      ..clear()
      ..addAll(<ReceptionistStatItem>[
        ReceptionistStatItem(
          titleKey: AppConstants.totalCreatedJobsText,
          subtitleKey: AppConstants.thisMonthText,
          value: thisMonthJobs.length,
          leadingIcon: Icons.assignment_outlined,
          trailingIcon: Icons.trending_up_rounded,
        ),
        ReceptionistStatItem(
          titleKey: AppConstants.totalCompleteJobsText,
          subtitleKey: AppConstants.thisMonthText,
          value: completedThisMonth,
          leadingIcon: Icons.check_circle_outline,
          trailingIcon: Icons.trending_up_rounded,
        ),
        ReceptionistStatItem(
          titleKey: AppConstants.totalPendingJobsText,
          subtitleKey: AppConstants.thisMonthText,
          value: pendingThisMonth,
          leadingIcon: Icons.pending_actions_outlined,
          trailingIcon: Icons.trending_up_rounded,
        ),
        ReceptionistStatItem(
          titleKey: AppConstants.totalEarningText,
          subtitleKey: AppConstants.thisMonthText,
          value: totalEarning,
          leadingIcon: Icons.account_balance_wallet_outlined,
          trailingIcon: Icons.trending_up_rounded,
        ),
      ]);
  }

  int _parseAmount(String value) {
    final String cleaned = value.replaceAll(RegExp('[^0-9]'), '');
    return int.tryParse(cleaned) ?? 0;
  }

  ReceptionistStatusTone _statusToneForCode(JobCardStatus status) {
    switch (status) {
      case JobCardStatus.completed:
        return const ReceptionistStatusTone(
          backgroundColor: ColorConstants.greyF5,
          textColor: ColorConstants.grey7F,
        );
      case JobCardStatus.testing:
      case JobCardStatus.workInProgress:
        return const ReceptionistStatusTone(
          backgroundColor: ColorConstants.greyF5,
          textColor: ColorConstants.grey7F,
        );
      case JobCardStatus.sentForApproval:
      case JobCardStatus.estimationDeclined:
      case JobCardStatus.jobCardCreated:
      case JobCardStatus.diagnosisStarted:
      case JobCardStatus.estimateApproved:
        return const ReceptionistStatusTone(
          backgroundColor: ColorConstants.greyF5,
          textColor: ColorConstants.grey7F,
        );
    }
  }

  String _billingStatusLabelForCode(String status) {
    switch (status.toLowerCase()) {
      case 'rejected':
        return AppConstants.rejectedStatusText.tr;
      case 'approved':
      default:
        return AppConstants.approvedStatusText.tr;
    }
  }

  ReceptionistStatusTone _billingStatusToneForCode(String status) {
    switch (status.toLowerCase()) {
      case 'rejected':
        return const ReceptionistStatusTone(
          backgroundColor: ColorConstants.primaryBtnLightColor,
          textColor: ColorConstants.primaryBtnColor,
        );
      case 'approved':
      default:
        return const ReceptionistStatusTone(
          backgroundColor: ColorConstants.primaryBtnLightColor,
          textColor: ColorConstants.primaryBtnColor,
        );
    }
  }

  ReceptionistStatusTone _earningStatusTone(String status) {
    switch (status) {
      case 'paid':
        return const ReceptionistStatusTone(
          backgroundColor: ColorConstants.primaryBtnLightColor,
          textColor: ColorConstants.primaryBtnColor,
        );
      case 'unpaid':
      default:
        return const ReceptionistStatusTone(
          backgroundColor: ColorConstants.greyF5,
          textColor: ColorConstants.grey7F,
        );
    }
  }

  void onSearchChanged(String value) {
    _applySearch();
    update();
  }

  void onNavTap(int index) {
    selectedNavIndex = index;
    currentSection = ReceptionistHomeSection.values[index + 1];
    _resetSectionSearch();
    update();
  }

  void onHomeTap() {
    selectedNavIndex = -1;
    currentSection = ReceptionistHomeSection.home;
    _resetSectionSearch();
    update();
  }

  void onJobCardSearchTap() {
    _toggleSectionSearch();
  }

  void onCustomerSearchTap() {
    _toggleSectionSearch();
  }

  void onInventorySearchTap() {
    _toggleSectionSearch();
  }

  void onBillingSearchTap() {
    _toggleSectionSearch();
  }

  void onEarningsSearchTap() {
    _toggleSectionSearch();
  }

  void onJobCardFilterTap() {}

  void onCustomerFilterTap() {}

  void onInventoryFilterTap() {}

  void onCreateJobCardTap() {
    Get.toNamed(RoutesConstants.createJobCardScreen);
  }

  void onDropdownSettingsTap() {
    Get.toNamed(RoutesConstants.dropdownSettingsScreen);
  }

  Future<void> onCreateEstimateTap() async {
    final dynamic result = await Get.toNamed(
      RoutesConstants.createBillingEstimateScreen,
    );
    final String? message = result is Map
        ? result['message']?.toString()
        : null;
    if (message == null || message.trim().isEmpty) {
      return;
    }
    selectedNavIndex = 3;
    currentSection = ReceptionistHomeSection.billing;
    Get.snackbar(
      AppConstants.successText.tr,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: ColorConstants.greenSuccess,
      colorText: ColorConstants.white,
    );
    update();
  }

  void onCreateCustomerTap() {
    Get.toNamed(RoutesConstants.createCustomerScreen);
  }

  void onInventoryTabChanged(ReceptionistInventoryTab tab) {
    selectedInventoryTab = tab;
    selectedInventoryFilter = 'All';
    _applySearch();
    update();
  }

  void setJobCardFilter(String value) {
    selectedJobCardFilter = value;
    _applySearch();
    update();
  }

  void setJobCardView(bool useCanvasView) {
    if (isJobCardCanvasView == useCanvasView) {
      return;
    }
    isJobCardCanvasView = useCanvasView;
    update();
  }

  void setBillingFilter(String value) {
    selectedBillingFilter = value;
    _applySearch();
    update();
  }

  void setCustomerFilter(String value) {
    selectedCustomerFilter = value;
    _applySearch();
    update();
  }

  void setInventoryFilter(String value) {
    selectedInventoryFilter = value;
    _applySearch();
    update();
  }

  void _toggleSectionSearch() {
    isSectionSearchVisible = !isSectionSearchVisible;
    if (!isSectionSearchVisible) {
      searchController.clear();
      _applySearch();
    }
    update();
  }

  void _resetSectionSearch() {
    isSectionSearchVisible = false;
    searchController.clear();
    _applySearch();
  }

  void onInventoryItemTap(ReceptionistInventoryItem item) {
    switch (selectedInventoryTab) {
      case ReceptionistInventoryTab.part:
        Get.toNamed(
          RoutesConstants.partDetailsScreen,
          arguments: <String, dynamic>{'item': item},
        );
        break;
      case ReceptionistInventoryTab.vendor:
        Get.toNamed(
          RoutesConstants.vendorDetailsScreen,
          arguments: <String, dynamic>{'item': item},
        );
        break;
      case ReceptionistInventoryTab.purchaseOrder:
        Get.toNamed(
          RoutesConstants.purchaseOrderDetailsScreen,
          arguments: <String, dynamic>{'item': item},
        );
        break;
    }
  }

  void onJobCardItemTap(ReceptionistJobCardItem item) {
    Get.toNamed(
      RoutesConstants.receptionistJobCardDetailsScreen,
      arguments: {'jobCard': item.jobCard},
    );
  }

  bool get canReorderJobCards =>
      !isJobCardCanvasView && canArrangeJobCards;

  bool get canArrangeJobCards =>
      searchController.text.trim().isEmpty &&
      selectedJobCardFilter.toLowerCase() == 'all';

  List<ReceptionistJobCardItem> get displayedJobCards => filteredJobCards;

  Future<void> reorderJobCards(int oldIndex, int newIndex) async {
    if (!canReorderJobCards) {
      return;
    }

    final List<ReceptionistJobCardItem> reorderedItems =
        List<ReceptionistJobCardItem>.from(jobCards);
    if (oldIndex < 0 ||
        oldIndex >= reorderedItems.length ||
        newIndex < 0 ||
        newIndex > reorderedItems.length) {
      return;
    }

    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    final ReceptionistJobCardItem movedItem = reorderedItems.removeAt(oldIndex);
    reorderedItems.insert(newIndex, movedItem);

    await _persistJobCardOrder(reorderedItems);
  }

  Future<void> persistJobCardOrder(
    List<ReceptionistJobCardItem> orderedItems,
  ) async {
    if (!canArrangeJobCards) {
      return;
    }
    await _persistJobCardOrder(orderedItems);
  }

  void onCustomerItemTap(ReceptionistCustomerItem item) {
    Get.toNamed(
      RoutesConstants.customerDetailsScreen,
      arguments: <String, dynamic>{
        'customerId': item.documentId,
        'customerEmail': item.email,
      },
    );
  }

  void onBillingItemTap(ReceptionistBillingItem item) {
    Get.toNamed(
      RoutesConstants.billingEstimateDetailsScreen,
      arguments: <String, dynamic>{'estimate': item.estimate},
    );
  }

  void onSeeAllJobs() {
    selectedNavIndex = 0;
    currentSection = ReceptionistHomeSection.jobCard;
    update();
  }

  void onSeeAllBilling() {
    selectedNavIndex = 3;
    currentSection = ReceptionistHomeSection.billing;
    update();
  }

  Future<ReceptionistCustomerItem?> findCustomerByEmail(String email) {
    return CustomerService.to.getCustomerByEmail(email);
  }

  Future<ReceptionistCustomerItem?> findCustomerByDocumentId(
    String documentId,
  ) {
    return CustomerService.to.getCustomerByDocumentId(documentId);
  }

  Future<bool> isDuplicateCustomerEmail({
    required String email,
    String currentDocumentId = '',
  }) async {
    final ReceptionistCustomerItem? existing = await findCustomerByEmail(
      email.trim(),
    );
    if (existing == null) {
      return false;
    }
    if (currentDocumentId.trim().isNotEmpty &&
        existing.documentId == currentDocumentId.trim()) {
      return false;
    }
    return true;
  }

  Future<ReceptionistCustomerItem> saveCustomer({
    String documentId = '',
    String previousEmail = '',
    required String name,
    required String email,
    required String mobileNumber,
    required String alternateMobileNumber,
    required String address,
    required String dateOfBirth,
    required String gender,
    String vehicleNumber = '',
    String photoUrl = '',
    String bio = '',
  }) async {
    final ReceptionistCustomerItem savedCustomer = await CustomerService.to
        .saveCustomer(
          ReceptionistCustomerItem(
            documentId: documentId.trim(),
            emailKey: CustomerRecordModel.normalizeEmail(email),
            email: email.trim(),
            linkedUserUid: '',
            name: name,
            mobileNumber: mobileNumber,
            alternateMobileNumber: alternateMobileNumber,
            address: address,
            dateOfBirth: dateOfBirth,
            gender: gender,
            vehicleNumber: vehicleNumber,
            photoUrl: photoUrl,
            bio: bio,
            createdAt: null,
            updatedAt: null,
          ),
          previousEmail: previousEmail,
          source: 'receptionist_app',
        );

    return savedCustomer;
  }

  String customerLabel(ReceptionistCustomerItem customer) {
    final int index = customers.indexWhere(
      (ReceptionistCustomerItem item) => item.emailKey == customer.emailKey,
    );
    if (index < 0) {
      return 'CTM001';
    }
    return 'CTM${(index + 1).toString().padLeft(3, '0')}';
  }

  String customerDisplayName(ReceptionistCustomerItem customer) {
    return customer.name.trim().isEmpty
        ? AppConstants.defaultUserNameText.tr
        : customer.name.trim();
  }

  String customerDisplayValue(String value) {
    return value.trim().isEmpty
        ? AppConstants.noInformationYet.tr
        : value.trim();
  }

  void onEditCustomerTap(ReceptionistCustomerItem customer) {
    Get.toNamed(
      RoutesConstants.createCustomerScreen,
      arguments: <String, dynamic>{
        'customerId': customer.documentId,
        'customerEmail': customer.email,
        'isEdit': true,
      },
    );
  }

  void _applySearch() {
    final String query = searchController.text.trim().toLowerCase();
    filteredJobCards = jobCards.where((ReceptionistJobCardItem card) {
      if (!_matchesJobCardFilter(card)) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return card.id.toLowerCase().contains(query) ||
          card.customerName.toLowerCase().contains(query) ||
          card.vehicleNumber.toLowerCase().contains(query) ||
          card.statusLabel.toLowerCase().contains(query);
    }).toList()..sort(_compareJobCardItems);

    filteredBillingItems = billingItems.where((ReceptionistBillingItem item) {
      if (!_matchesBillingFilter(item)) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return item.id.toLowerCase().contains(query) ||
          item.customerName.toLowerCase().contains(query) ||
          item.vehicleNumber.toLowerCase().contains(query) ||
          item.statusLabel.toLowerCase().contains(query);
    }).toList();

    filteredEarningItems = earningItems.where((ReceptionistEarningItem item) {
      if (query.isEmpty) {
        return true;
      }
      return item.id.toLowerCase().contains(query) ||
          item.customerName.toLowerCase().contains(query) ||
          item.vehicleNumber.toLowerCase().contains(query) ||
          item.paymentStatus.toLowerCase().contains(query) ||
          item.paymentMethod.toLowerCase().contains(query);
    }).toList();

    filteredCustomers = customers.where((ReceptionistCustomerItem customer) {
      if (!_matchesCustomerFilter(customer)) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      final String label = customerLabel(customer).toLowerCase();
      return label.contains(query) ||
          customer.name.toLowerCase().contains(query) ||
          customer.email.toLowerCase().contains(query) ||
          customer.mobileNumber.toLowerCase().contains(query) ||
          customer.vehicleNumber.toLowerCase().contains(query);
    }).toList();

    filteredPartItems = partItems.where((ReceptionistInventoryItem item) {
      if (!_matchesInventoryFilter(item)) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return item.code.toLowerCase().contains(query) ||
          item.title.toLowerCase().contains(query) ||
          item.subtitle.toLowerCase().contains(query) ||
          item.status.toLowerCase().contains(query) ||
          item.primaryMeta.toLowerCase().contains(query) ||
          item.secondaryMeta.toLowerCase().contains(query) ||
          item.details.values.any(
            (String value) => value.toLowerCase().contains(query),
          );
    }).toList();

    filteredVendorItems = vendorItems.where((ReceptionistInventoryItem item) {
      if (!_matchesInventoryFilter(item)) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return item.code.toLowerCase().contains(query) ||
          item.title.toLowerCase().contains(query) ||
          item.subtitle.toLowerCase().contains(query) ||
          item.status.toLowerCase().contains(query) ||
          item.primaryMeta.toLowerCase().contains(query) ||
          item.secondaryMeta.toLowerCase().contains(query) ||
          item.details.values.any(
            (String value) => value.toLowerCase().contains(query),
          );
    }).toList();

    filteredPurchaseOrderItems = purchaseOrderItems.where((
      ReceptionistInventoryItem item,
    ) {
      if (!_matchesInventoryFilter(item)) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return item.code.toLowerCase().contains(query) ||
          item.title.toLowerCase().contains(query) ||
          item.subtitle.toLowerCase().contains(query) ||
          item.status.toLowerCase().contains(query) ||
          item.primaryMeta.toLowerCase().contains(query) ||
          item.secondaryMeta.toLowerCase().contains(query) ||
          item.details.values.any(
            (String value) => value.toLowerCase().contains(query),
          );
    }).toList();

  }

  bool _matchesJobCardFilter(ReceptionistJobCardItem card) {
    final String filter = selectedJobCardFilter.toLowerCase();
    if (filter == 'all') {
      return true;
    }
    final String status = card.statusLabel.toLowerCase();
    switch (filter) {
      case 'pending':
        return status.contains('job card created') ||
            status.contains('diagnosis') ||
            status.contains('approval');
      case 'on working':
        return status.contains('work in progress') ||
            status.contains('testing');
      case 'completed':
        return status.contains('completed');
      default:
        return true;
    }
  }

  bool _matchesBillingFilter(ReceptionistBillingItem item) {
    final String filter = selectedBillingFilter.toLowerCase();
    if (filter == 'all') {
      return true;
    }
    return item.statusLabel.toLowerCase() == filter;
  }

  bool _matchesCustomerFilter(ReceptionistCustomerItem customer) {
    final String filter = selectedCustomerFilter.toLowerCase();
    if (filter == 'all') {
      return true;
    }
    return customer.gender.toLowerCase() == filter;
  }

  bool _matchesInventoryFilter(ReceptionistInventoryItem item) {
    final String filter = selectedInventoryFilter.toLowerCase();
    if (filter == 'all') {
      return true;
    }
    return item.status.toLowerCase() == filter;
  }

  String formatCurrency(int amount) {
    return '${AppConstants.currencySymbol.tr}${_currencyFormatter.format(amount)}';
  }

  String formatDate(DateTime date) {
    return _dateFormatter.format(date);
  }

  String formatCustomerBirthDate(String value) {
    if (value.trim().isEmpty) {
      return AppConstants.noInformationYet.tr;
    }
    return value.trim();
  }

  String inventoryTabLabel(ReceptionistInventoryTab tab) {
    switch (tab) {
      case ReceptionistInventoryTab.part:
        return 'Part';
      case ReceptionistInventoryTab.vendor:
        return 'Vendor';
      case ReceptionistInventoryTab.purchaseOrder:
        return 'Purchase Order';
    }
  }

  String inventoryActionLabel() {
    switch (selectedInventoryTab) {
      case ReceptionistInventoryTab.part:
        return 'Add Part';
      case ReceptionistInventoryTab.vendor:
        return 'Add new vendor';
      case ReceptionistInventoryTab.purchaseOrder:
        return 'Add purchase order';
    }
  }

  List<ReceptionistInventoryItem> currentInventoryItems() {
    switch (selectedInventoryTab) {
      case ReceptionistInventoryTab.part:
        return filteredPartItems;
      case ReceptionistInventoryTab.vendor:
        return filteredVendorItems;
      case ReceptionistInventoryTab.purchaseOrder:
        return filteredPurchaseOrderItems;
    }
  }

  Future<void> onCreateInventoryItemTap() async {
    dynamic result;
    switch (selectedInventoryTab) {
      case ReceptionistInventoryTab.part:
        result = await Get.toNamed(RoutesConstants.addPartScreen);
        break;
      case ReceptionistInventoryTab.vendor:
        result = await Get.toNamed(RoutesConstants.addVendorScreen);
        break;
      case ReceptionistInventoryTab.purchaseOrder:
        result = await Get.toNamed(RoutesConstants.addPurchaseOrderScreen);
        break;
    }
    final String? message = result is Map
        ? result['message']?.toString()
        : null;
    if (message != null && message.trim().isNotEmpty) {
      Get.snackbar(
        AppConstants.successText.tr,
        message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: ColorConstants.greenSuccess,
        colorText: ColorConstants.white,
      );
    }
  }

  Future<ReceptionistInventoryItem> savePart({
    ReceptionistInventoryItem? existingItem,
    required String date,
    required String partName,
    required String category,
    required String vendorName,
    required String stock,
    required String price,
    required String manufacturerName,
    required String warranty,
    String imagePath = '',
    dynamic imageFile,
    dynamic imageBytes,
    String? imageFileName,
  }) async {
    final String normalizedStock = stock.trim().isEmpty ? '0' : stock.trim();
    final PartRecordModel saved = await _inventoryService.savePart(
      PartRecordModel(
        documentId: existingItem?.documentId ?? '',
        code: existingItem?.code ?? _nextInventoryCode('PC', partItems),
        date: date.trim(),
        partName: partName.trim(),
        category: category.trim(),
        vendorName: vendorName.trim(),
        stockQuantity: _parseAmount(normalizedStock),
        price: _parseAmount(price),
        manufacturerName: manufacturerName.trim(),
        warranty: warranty.trim(),
        imageUrl: imagePath.trim(),
        createdAt: null,
        updatedAt: null,
      ),
      imageFile: imageFile,
      imageBytes: imageBytes,
      imageFileName: imageFileName,
    );
    return _mapPartToItem(saved);
  }

  Future<ReceptionistInventoryItem> saveVendor({
    ReceptionistInventoryItem? existingItem,
    required String contactPersonName,
    required String vendorName,
    required String mobileNumber,
    required String email,
    required String address,
    required List<String> categories,
    required String gender,
    String logoUrl = '',
    dynamic logoFile,
    dynamic logoBytes,
    String? logoFileName,
  }) async {
    final VendorRecordModel saved = await _inventoryService.saveVendor(
      VendorRecordModel(
        documentId: existingItem?.documentId ?? '',
        code: existingItem?.code ?? _nextInventoryCode('V', vendorItems),
        contactPersonName: contactPersonName.trim(),
        vendorName: vendorName.trim(),
        mobileNumber: mobileNumber.trim(),
        email: email.trim(),
        address: address.trim(),
        categories: categories
            .map((String value) => value.trim())
            .where((String value) => value.isNotEmpty)
            .toList(),
        gender: gender.trim(),
        logoUrl: logoUrl.trim(),
        createdAt: null,
        updatedAt: null,
      ),
      logoFile: logoFile,
      logoBytes: logoBytes,
      logoFileName: logoFileName,
    );
    return _mapVendorToItem(saved);
  }

  Future<void> deletePart(ReceptionistInventoryItem item) async {
    await _inventoryService.deletePart(item.documentId);
  }

  Future<void> deleteVendor(ReceptionistInventoryItem item) async {
    await _inventoryService.deleteVendor(item.documentId);
  }

  Future<ReceptionistInventoryItem> savePurchaseOrder({
    ReceptionistInventoryItem? existingItem,
    required String purchaseDate,
    required String vendorName,
    required String mobileNumber,
    required String email,
    required String address,
    required String manufacturerName,
    required String partName,
    required String price,
    required String quantity,
  }) async {
    final int unitPrice = _parseAmount(price);
    final int quantityValue =
        int.tryParse(quantity.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    final PurchaseOrderRecordModel saved = await _inventoryService
        .savePurchaseOrder(
          PurchaseOrderRecordModel(
            documentId: existingItem?.documentId ?? '',
            code:
                existingItem?.code ??
                _nextInventoryCode('PUR', purchaseOrderItems),
            purchaseDate: purchaseDate.trim(),
            vendorName: vendorName.trim(),
            mobileNumber: mobileNumber.trim(),
            email: email.trim(),
            address: address.trim(),
            manufacturerName: manufacturerName.trim(),
            partName: partName.trim(),
            price: unitPrice,
            quantity: quantityValue,
            amount: unitPrice * quantityValue,
            status: existingItem?.status.trim().isNotEmpty == true
                ? existingItem!.status.trim()
                : 'In Transit',
            createdAt: null,
            updatedAt: null,
          ),
        );
    return _mapPurchaseOrderToItem(saved);
  }

  List<String> availableVendorNames() {
    return vendorItems
        .map((ReceptionistInventoryItem item) => item.title.trim())
        .where((String name) => name.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
  }

  List<String> availablePartNames() {
    return partItems
        .map((ReceptionistInventoryItem item) => item.title.trim())
        .where((String name) => name.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
  }

  ReceptionistInventoryItem? findVendorByName(String name) {
    final String query = name.trim().toLowerCase();
    for (final ReceptionistInventoryItem item in vendorItems) {
      if (item.title.trim().toLowerCase() == query) {
        return item;
      }
    }
    return null;
  }

  ReceptionistInventoryItem? findPartByName(String name) {
    final String query = name.trim().toLowerCase();
    for (final ReceptionistInventoryItem item in partItems) {
      if (item.title.trim().toLowerCase() == query) {
        return item;
      }
    }
    return null;
  }

  String nextPurchaseOrderCode() {
    return _nextInventoryCode('PUR', purchaseOrderItems);
  }

  String _nextInventoryCode(
    String prefix,
    List<ReceptionistInventoryItem> items,
  ) {
    int maxValue = 0;
    for (final ReceptionistInventoryItem item in items) {
      final Match? match = RegExp(r'(\d+)$').firstMatch(item.code);
      final int parsed = int.tryParse(match?.group(1) ?? '') ?? 0;
      if (parsed > maxValue) {
        maxValue = parsed;
      }
    }

    final int nextValue = maxValue + 1;
    switch (prefix) {
      case 'PC':
        return 'PC-${nextValue.toString().padLeft(3, '0')}';
      case 'PUR':
        return 'PUR-${nextValue.toString().padLeft(4, '0')}';
      default:
        return '$prefix${nextValue.toString().padLeft(3, '0')}';
    }
  }

  String _inventoryStockStatus(String stock) {
    final int quantity =
        int.tryParse(stock.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    if (quantity <= 0) {
      return 'Out stock';
    }
    if (quantity <= 10) {
      return 'Low stock';
    }
    return 'In stock';
  }

  String _formatRupee(String value) {
    final int amount = _parseAmount(value);
    return '${AppConstants.currencySymbol.tr}$amount';
  }

  int _compareJobCardItems(
    ReceptionistJobCardItem a,
    ReceptionistJobCardItem b,
  ) {
    if (a.orderPriority != null && b.orderPriority != null) {
      return a.orderPriority!.compareTo(b.orderPriority!);
    }
    if (a.orderPriority != null || b.orderPriority != null) {
      return a.orderPriority != null ? -1 : 1;
    }
    return b.date.compareTo(a.date);
  }

  Future<void> _persistJobCardOrder(
    List<ReceptionistJobCardItem> orderedItems,
  ) async {
    final Map<String, int> orderPriorityUpdates = <String, int>{};

    for (int index = 0; index < orderedItems.length; index++) {
      orderPriorityUpdates[orderedItems[index].jobCard.id] = index;
    }

    final List<ReceptionistJobCardItem> nextItems =
        orderedItems
            .map(
              (ReceptionistJobCardItem item) => _mapJobCardToItem(
                JobCardCreationModel.fromJson(<String, dynamic>{
                  ...item.jobCard.toJson(),
                  'orderPriority': orderPriorityUpdates[item.jobCard.id],
                }, id: item.jobCard.id),
              ),
            )
            .toList()
          ..sort(_compareJobCardItems);

    jobCards
      ..clear()
      ..addAll(nextItems);
    _applySearch();
    update();

    try {
      await _jobCardService.updateJobCardOrderPriorities(orderPriorityUpdates);
    } catch (e) {
      log('ReceptionistHome → Error updating job card order: $e');
      _listenJobCards();
      Get.snackbar('Error', 'Unable to update job card order');
    }
  }

  Future<void> onExportEarningsTap() async {
    if (filteredEarningItems.isEmpty) {
      Get.snackbar('Export', 'No earnings data available to export.');
      return;
    }

    Get.snackbar('Export', 'Preparing earnings export...');

    try {
      final Uint8List bytes = _buildEarningsExcelBytes();
      final String timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final String fileName = 'receptionist_earnings_$timestamp.xlsx';
      final String? filePath = await saveFileBytes(
        bytes,
        fileName,
        mimeType:
            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      );

      if (filePath == null || filePath.trim().isEmpty) {
        throw StateError('Unable to save export file.');
      }

      Get.snackbar(
        AppConstants.successText.tr,
        'Earnings list exported successfully.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: ColorConstants.greenSuccess,
        colorText: ColorConstants.white,
      );
    } catch (e) {
      log('ReceptionistHome → Error exporting earnings list: $e');
      Get.snackbar(
        AppConstants.errorText.tr,
        'Unable to export earnings list right now.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Uint8List _buildEarningsExcelBytes() {
    final Excel excel = Excel.createExcel();
    final Sheet sheet = excel['Earnings'];

    sheet.appendRow(<CellValue>[
      TextCellValue('Job Card ID'),
      TextCellValue('Customer Name'),
      TextCellValue('Vehicle Number'),
      TextCellValue('Amount'),
      TextCellValue('Payment Status'),
      TextCellValue('Payment Method'),
      TextCellValue('Completed At'),
      TextCellValue('Payment Updated At'),
    ]);

    for (final ReceptionistEarningItem item in filteredEarningItems) {
      sheet.appendRow(<CellValue>[
        TextCellValue(item.id),
        TextCellValue(item.customerName),
        TextCellValue(item.vehicleNumber),
        IntCellValue(item.amount),
        TextCellValue(earningStatusLabel(item.paymentStatus)),
        TextCellValue(
          item.paymentMethod.trim().isEmpty ? '-' : item.paymentMethod.trim(),
        ),
        TextCellValue(formatDate(item.completedAt)),
        TextCellValue(
          item.paymentUpdatedAt == null ? '-' : formatDate(item.paymentUpdatedAt!),
        ),
      ]);
    }

    final List<int>? bytes = excel.encode();
    if (bytes == null || bytes.isEmpty) {
      throw StateError('Unable to build earnings spreadsheet.');
    }
    return Uint8List.fromList(bytes);
  }

  String earningStatusLabel(String status) {
    switch (_normalizedPaymentStatus(status)) {
      case 'paid':
        return 'Paid';
      case 'unpaid':
      default:
        return 'Unpaid';
    }
  }

  String earningSubtitle(ReceptionistEarningItem item) {
    final String completedLabel = 'Completed ${formatDate(item.completedAt)}';
    if (_normalizedPaymentStatus(item.paymentStatus) != 'paid' ||
        item.paymentMethod.trim().isEmpty ||
        item.paymentUpdatedAt == null) {
      return completedLabel;
    }
    return 'Paid by ${item.paymentMethod} on ${formatDate(item.paymentUpdatedAt!)}';
  }

  Future<void> updateEarningPaymentStatus(
    ReceptionistEarningItem item, {
    required String status,
    String paymentMethod = '',
  }) async {
    try {
      await _jobCardService.updatePaymentDetails(
        item.jobCard.id,
        paymentStatus: status,
        paymentMethod: paymentMethod,
      );
      Get.snackbar(
        AppConstants.successText.tr,
        'Payment status updated to ${earningStatusLabel(status)}.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: ColorConstants.greenSuccess,
        colorText: ColorConstants.white,
      );
    } catch (e) {
      log('ReceptionistHome → Error updating payment status: $e');
      Get.snackbar(
        AppConstants.errorText.tr,
        'Unable to update payment status right now.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  String _normalizedPaymentStatus(String status) {
    final String normalized = status.trim().toLowerCase();
    if (normalized == 'paid') {
      return 'paid';
    }
    return 'unpaid';
  }

  int totalPaidAmount() {
    return earningItems.fold<int>(
      0,
      (int total, ReceptionistEarningItem item) => total + (
        _normalizedPaymentStatus(item.paymentStatus) == 'paid' ? item.amount : 0
      ),
    );
  }

  int totalPendingAmount() {
    return earningItems.fold<int>(
      0,
      (int total, ReceptionistEarningItem item) => total + (
        _normalizedPaymentStatus(item.paymentStatus) == 'paid' ? 0 : item.amount
      ),
    );
  }

  Future<void> refreshData() async {
    try {
      await _loadUserData();
      _listenJobCards();
      _listenCustomers();
      _applySearch();
      update();
      await Future<void>.delayed(const Duration(milliseconds: 350));
    } catch (e) {
      log('ReceptionistHome → Error refreshing data: $e');
    }
  }
}

enum ReceptionistHomeSection {
  home,
  jobCard,
  customer,
  inventory,
  billing,
  earnings,
}
