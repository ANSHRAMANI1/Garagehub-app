import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/storage_constants.dart';
import 'package:garage_hub/infrastructure/models/billing_estimate_model.dart';
import 'package:garage_hub/infrastructure/models/customer_record_model.dart';
import 'package:garage_hub/infrastructure/models/job_card_creation_model.dart';
import 'package:garage_hub/infrastructure/models/job_card_status.dart';
import 'package:garage_hub/infrastructure/models/receptionist_home_models.dart';
import 'package:garage_hub/infrastructure/services/auth_service.dart';
import 'package:garage_hub/infrastructure/services/customer_service.dart';
import 'package:garage_hub/infrastructure/services/job_card_service.dart';
import 'package:garage_hub/infrastructure/shared/shared_preference_service.dart';

class HomeReceptionistController extends GetxController {
  final TextEditingController searchController = TextEditingController();
  final NumberFormat _currencyFormatter = NumberFormat.decimalPattern();
  final DateFormat _dateFormatter = DateFormat('dd MMM yyyy');
  final JobCardService _jobCardService = JobCardService();
  StreamSubscription<List<JobCardCreationModel>>? _jobCardSubscription;
  StreamSubscription<List<CustomerRecordModel>>? _customerSubscription;

  String userName = '';
  int selectedNavIndex = -1;
  ReceptionistHomeSection currentSection = ReceptionistHomeSection.home;

  final List<ReceptionistStatItem> stats = <ReceptionistStatItem>[];
  final List<ReceptionistJobCardItem> jobCards = <ReceptionistJobCardItem>[];
  final List<ReceptionistBillingItem> billingItems =
      <ReceptionistBillingItem>[];
  final List<ReceptionistEarningMetric> earningMetrics =
      <ReceptionistEarningMetric>[];
  final List<ReceptionistPaymentRecord> paymentRecords =
      <ReceptionistPaymentRecord>[];
  final List<ReceptionistCustomerItem> customers = <ReceptionistCustomerItem>[];
  final List<ReceptionistInventoryItem> partItems =
      <ReceptionistInventoryItem>[];
  final List<ReceptionistInventoryItem> vendorItems =
      <ReceptionistInventoryItem>[];
  final List<ReceptionistInventoryItem> purchaseOrderItems =
      <ReceptionistInventoryItem>[];

  List<ReceptionistJobCardItem> filteredJobCards = <ReceptionistJobCardItem>[];
  List<ReceptionistBillingItem> filteredBillingItems =
      <ReceptionistBillingItem>[];
  List<ReceptionistCustomerItem> filteredCustomers =
      <ReceptionistCustomerItem>[];
  ReceptionistInventoryTab selectedInventoryTab = ReceptionistInventoryTab.part;

  @override
  void onInit() {
    super.onInit();
    _loadUserData();
    _loadDemoData();
    _listenJobCards();
    _listenCustomers();
    _applySearch();
    _applyInitialSection();
  }

  @override
  void onClose() {
    searchController.dispose();
    _jobCardSubscription?.cancel();
    _customerSubscription?.cancel();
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
    final DateTime now = DateTime.now();

    stats
      ..clear()
      ..addAll(<ReceptionistStatItem>[
        const ReceptionistStatItem(
          titleKey: AppConstants.totalCreatedJobsText,
          subtitleKey: AppConstants.thisMonthText,
          value: 72,
          leadingIcon: Icons.assignment_outlined,
          trailingIcon: Icons.trending_up_rounded,
        ),
        const ReceptionistStatItem(
          titleKey: AppConstants.totalCompleteJobsText,
          subtitleKey: AppConstants.thisMonthText,
          value: 72,
          leadingIcon: Icons.check_circle_outline,
          trailingIcon: Icons.trending_up_rounded,
        ),
        const ReceptionistStatItem(
          titleKey: AppConstants.totalPendingJobsText,
          subtitleKey: AppConstants.thisMonthText,
          value: 72,
          leadingIcon: Icons.pending_actions_outlined,
          trailingIcon: Icons.trending_up_rounded,
        ),
        const ReceptionistStatItem(
          titleKey: AppConstants.totalEarningText,
          subtitleKey: AppConstants.thisMonthText,
          value: 290000,
          leadingIcon: Icons.account_balance_wallet_outlined,
          trailingIcon: Icons.trending_up_rounded,
        ),
      ]);

    jobCards.clear();

    billingItems
      ..clear()
      ..addAll(<ReceptionistBillingItem>[
        _mapBillingToItem(
          BillingEstimateModel(
            id: AppConstants.sampleBillingIdText.tr,
            customerName: AppConstants.sampleCustomerNameText.tr,
            email: AppConstants.sampleEmailText.tr,
            mobileNumber: AppConstants.sampleMobileNumberText.tr,
            address: AppConstants.sampleAddressText.tr,
            brandName: AppConstants.sampleBrandNameText.tr,
            vehicleType: AppConstants.vehicleTypeSedanText.tr,
            vehicleNumber: AppConstants.sampleVehicleNumberText.tr,
            fuelType: AppConstants.fuelTypePetrolText.tr,
            vehicleMake: AppConstants.sampleVehicleMakeText.tr,
            yearOfManufacture: AppConstants.sampleVehicleYearText.tr,
            laborCost: 2850,
            partsCost: 5600,
            partName: AppConstants.samplePartNameText.tr,
            partCode: AppConstants.samplePartCodeText.tr,
            quantityRequired: 2,
            partPrice: 1200,
            status: 'rejected',
            createdAt: DateTime(now.year, now.month, 5),
          ),
        ),
        _mapBillingToItem(
          BillingEstimateModel(
            id: 'EST-0002',
            customerName: AppConstants.sampleCustomerNameText.tr,
            email: AppConstants.sampleEmailText.tr,
            mobileNumber: AppConstants.sampleMobileNumberText.tr,
            address: AppConstants.sampleAddressText.tr,
            brandName: AppConstants.sampleBrandNameText.tr,
            vehicleType: AppConstants.vehicleTypeSuvText.tr,
            vehicleNumber: AppConstants.sampleVehicleNumberText.tr,
            fuelType: AppConstants.fuelTypeDieselText.tr,
            vehicleMake: AppConstants.sampleVehicleMakeText.tr,
            yearOfManufacture: AppConstants.sampleVehicleYearText.tr,
            laborCost: 3500,
            partsCost: 4200,
            partName: AppConstants.samplePartNameText.tr,
            partCode: AppConstants.samplePartCodeText.tr,
            quantityRequired: 1,
            partPrice: 3200,
            status: 'approved',
            createdAt: DateTime(now.year, now.month, 8),
          ),
        ),
      ]);

    filteredBillingItems = List<ReceptionistBillingItem>.from(billingItems);

    earningMetrics
      ..clear()
      ..addAll(<ReceptionistEarningMetric>[
        ReceptionistEarningMetric(
          title: 'Total Earning',
          subtitle: 'This month',
          value: formatCurrency(290000),
          icon: Icons.account_balance_wallet_outlined,
        ),
        const ReceptionistEarningMetric(
          title: 'Total income',
          subtitle: 'This month',
          value: '72',
          icon: Icons.trending_up_rounded,
        ),
        const ReceptionistEarningMetric(
          title: 'Total expense',
          subtitle: 'This month',
          value: '72',
          icon: Icons.trending_down_rounded,
        ),
      ]);

    paymentRecords
      ..clear()
      ..addAll(<ReceptionistPaymentRecord>[
        ReceptionistPaymentRecord(
          customerName: 'Ravi Patel',
          timeLabel: '18.35',
          paymentMethod: 'Cash',
          paymentStatus: 'Paid',
          amount: 2000,
          timestamp: DateTime(now.year, now.month, now.day, 18, 35),
        ),
        ReceptionistPaymentRecord(
          customerName: 'Rakesh Kushwaha',
          timeLabel: '12.00',
          paymentMethod: 'Card',
          paymentStatus: 'Failed',
          amount: -200,
          timestamp: DateTime(now.year, now.month, now.day, 12, 0),
        ),
        ReceptionistPaymentRecord(
          customerName: 'Ravi Patel',
          timeLabel: '10.45',
          paymentMethod: 'Card',
          paymentStatus: 'Paid',
          amount: 3000,
          timestamp: DateTime(now.year, now.month, now.day, 10, 45),
        ),
        ReceptionistPaymentRecord(
          customerName: 'Ravi Patel',
          timeLabel: '9.00',
          paymentMethod: 'Check',
          paymentStatus: 'Paid',
          amount: 2500,
          timestamp: DateTime(now.year, now.month, now.day, 9, 0),
        ),
        ReceptionistPaymentRecord(
          customerName: 'Ravi Patel',
          timeLabel: '18.35',
          paymentMethod: 'Check',
          paymentStatus: 'Paid',
          amount: 2000,
          timestamp: DateTime(now.year, now.month, now.day - 1, 18, 35),
        ),
        ReceptionistPaymentRecord(
          customerName: 'Ravi Patel',
          timeLabel: '10.45',
          paymentMethod: 'Cash',
          paymentStatus: 'Failed',
          amount: -200,
          timestamp: DateTime(now.year, now.month, now.day - 1, 10, 45),
        ),
        ReceptionistPaymentRecord(
          customerName: 'Ravi Patel',
          timeLabel: '9.00',
          paymentMethod: 'Check',
          paymentStatus: 'Paid',
          amount: 2500,
          timestamp: DateTime(now.year, now.month, now.day - 1, 9, 0),
        ),
      ]);

    partItems
      ..clear()
      ..addAll(const <ReceptionistInventoryItem>[
        ReceptionistInventoryItem(
          code: 'PC-001',
          title: 'Engine Oil 5W30',
          subtitle: 'AutoLube Traders',
          status: 'Low stock',
          primaryMeta: '25 units',
          secondaryMeta: '05 Feb 2025',
          date: '05 Feb 2025',
          amount: 2450,
          details: <String, String>{
            'Date': '05 Feb 2025',
            'Part name': 'Engine Oil 5W30',
            'Category': 'Lubricants',
            'Vendor': 'AutoLube Traders',
            'Stock': '25 units',
            'Price': '₹450',
            'Manufacturer name': 'Servo (IOC)',
            'Warranty': '12 Month',
          },
        ),
        ReceptionistInventoryItem(
          code: 'PC-001',
          title: 'Engine Oil 5W30',
          subtitle: 'AutoLube Traders',
          status: 'In stock',
          primaryMeta: '25 units',
          secondaryMeta: '05 Feb 2025',
          date: '05 Feb 2025',
          amount: 2450,
          details: <String, String>{
            'Date': '05 Feb 2025',
            'Part name': 'Engine Oil 5W30',
            'Category': 'Lubricants',
            'Vendor': 'AutoLube Traders',
            'Stock': '25 units',
            'Price': '₹450',
            'Manufacturer name': 'Servo (IOC)',
            'Warranty': '12 Month',
          },
        ),
        ReceptionistInventoryItem(
          code: 'PC-001',
          title: 'Engine Oil 5W30',
          subtitle: 'AutoLube Traders',
          status: 'Out stock',
          primaryMeta: '25 units',
          secondaryMeta: '05 Feb 2025',
          date: '05 Feb 2025',
          amount: 2450,
          details: <String, String>{
            'Date': '05 Feb 2025',
            'Part name': 'Engine Oil 5W30',
            'Category': 'Lubricants',
            'Vendor': 'AutoLube Traders',
            'Stock': '25 units',
            'Price': '₹450',
            'Manufacturer name': 'Servo (IOC)',
            'Warranty': '12 Month',
          },
        ),
      ]);

    vendorItems
      ..clear()
      ..addAll(const <ReceptionistInventoryItem>[
        ReceptionistInventoryItem(
          code: 'V001',
          title: 'AutoSpare Distributors',
          subtitle: 'Ramesh Patel',
          headerSubtitle: 'ravi.patel@example.com',
          status: 'Available',
          primaryMeta: 'sales@autospare.in',
          secondaryMeta: '05 Feb 2025',
          date: '05 Feb 2025',
          amount: 9876543210,
          details: <String, String>{
            'Contact Person': 'Ramesh Patel',
            'Mobile no.': '9090909090',
            'Vendor name': 'AutoSpare Distributors',
            'Address': 'Katargam, surat',
            'Categories Supplied': 'Engine Oil, Filters, Brake Parts',
            'Gender': 'Male',
          },
        ),
        ReceptionistInventoryItem(
          code: 'V001',
          title: 'AutoSpare Distributors',
          subtitle: 'Ramesh Patel',
          headerSubtitle: 'ravi.patel@example.com',
          status: 'Available',
          primaryMeta: 'sales@autospare.in',
          secondaryMeta: '05 Feb 2025',
          date: '05 Feb 2025',
          amount: 9876543210,
          details: <String, String>{
            'Contact Person': 'Ramesh Patel',
            'Mobile no.': '9090909090',
            'Vendor name': 'AutoSpare Distributors',
            'Address': 'Katargam, surat',
            'Categories Supplied': 'Engine Oil, Filters, Brake Parts',
            'Gender': 'Male',
          },
        ),
        ReceptionistInventoryItem(
          code: 'V001',
          title: 'AutoSpare Distributors',
          subtitle: 'Ramesh Patel',
          headerSubtitle: 'ravi.patel@example.com',
          status: 'Available',
          primaryMeta: 'sales@autospare.in',
          secondaryMeta: '05 Feb 2025',
          date: '05 Feb 2025',
          amount: 9876543210,
          details: <String, String>{
            'Contact Person': 'Ramesh Patel',
            'Mobile no.': '9090909090',
            'Vendor name': 'AutoSpare Distributors',
            'Address': 'Katargam, surat',
            'Categories Supplied': 'Engine Oil, Filters, Brake Parts',
            'Gender': 'Male',
          },
        ),
      ]);

    purchaseOrderItems
      ..clear()
      ..addAll(const <ReceptionistInventoryItem>[
        ReceptionistInventoryItem(
          code: 'V001',
          title: 'TechSupply Co.',
          subtitle: 'Ramesh Patel',
          headerSubtitle: 'ravi.patel@example.com',
          status: 'Active',
          primaryMeta: 'sales@autospare.in',
          secondaryMeta: '05 Feb 2025',
          date: '05 Feb 2025',
          amount: 9876543210,
          details: <String, String>{
            'Purchase date': '05/16/2024',
            'Mobile no.': '9090909090',
            'Address': 'Katargam, surat',
            'Manufacturer name': 'Alpha Industries',
            'Part name': 'Servo (IOC)',
            'Price': '5000',
            'Quantity': '24',
            'Amount': '5000',
          },
        ),
        ReceptionistInventoryItem(
          code: 'V001',
          title: 'AutoSpare Distributors',
          subtitle: 'Ramesh Patel',
          headerSubtitle: 'ravi.patel@example.com',
          status: 'Inactive',
          primaryMeta: 'sales@autospare.in',
          secondaryMeta: '05 Feb 2025',
          date: '05 Feb 2025',
          amount: 9876543210,
          details: <String, String>{
            'Purchase date': '05/16/2024',
            'Mobile no.': '9090909090',
            'Address': 'Katargam, surat',
            'Manufacturer name': 'Alpha Industries',
            'Part name': 'Servo (IOC)',
            'Price': '5000',
            'Quantity': '24',
            'Amount': '5000',
          },
        ),
        ReceptionistInventoryItem(
          code: 'V001',
          title: 'AutoSpare Distributors',
          subtitle: 'Ramesh Patel',
          headerSubtitle: 'ravi.patel@example.com',
          status: 'Active',
          primaryMeta: 'sales@autospare.in',
          secondaryMeta: '05 Feb 2025',
          date: '05 Feb 2025',
          amount: 9876543210,
          details: <String, String>{
            'Purchase date': '05/16/2024',
            'Mobile no.': '9090909090',
            'Address': 'Katargam, surat',
            'Manufacturer name': 'Alpha Industries',
            'Part name': 'Servo (IOC)',
            'Price': '5000',
            'Quantity': '24',
            'Amount': '5000',
          },
        ),
      ]);
  }

  void _listenJobCards() {
    _jobCardSubscription?.cancel();
    _jobCardSubscription = _jobCardService.watchJobCards().listen((
      List<JobCardCreationModel> data,
    ) {
      jobCards
        ..clear()
        ..addAll(data.map(_mapJobCardToItem));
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
          backgroundColor: ColorConstants.greyF5,
          textColor: ColorConstants.grey7F,
        );
      case 'approved':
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
    update();
  }

  void onHomeTap() {
    selectedNavIndex = -1;
    currentSection = ReceptionistHomeSection.home;
    update();
  }

  void onJobCardSearchTap() {}

  void onCustomerSearchTap() {}

  void onInventorySearchTap() {}

  void onEarningsSearchTap() {}

  void onJobCardFilterTap() {}

  void onCustomerFilterTap() {}

  void onInventoryFilterTap() {}

  void onCreateJobCardTap() {
    Get.toNamed(RoutesConstants.createJobCardScreen);
  }

  Future<void> onCreateEstimateTap() async {
    final dynamic result = await Get.toNamed(
      RoutesConstants.createBillingEstimateScreen,
    );
    final BillingEstimateModel? created =
        result is BillingEstimateModel ? result : null;
    if (created == null) {
      return;
    }

    final String estimateId =
        'EST-${(billingItems.length + 1).toString().padLeft(4, '0')}';
    final BillingEstimateModel estimate = created.copyWith(id: estimateId);
    billingItems.insert(0, _mapBillingToItem(estimate));
    filteredBillingItems = List<ReceptionistBillingItem>.from(billingItems);
    selectedNavIndex = 3;
    currentSection = ReceptionistHomeSection.billing;
    update();
  }

  void onCreateCustomerTap() {
    Get.toNamed(RoutesConstants.createCustomerScreen);
  }

  void onInventoryTabChanged(ReceptionistInventoryTab tab) {
    selectedInventoryTab = tab;
    update();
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
    if (query.isEmpty) {
      filteredJobCards = List<ReceptionistJobCardItem>.from(jobCards);
      filteredBillingItems = List<ReceptionistBillingItem>.from(billingItems);
      filteredCustomers = List<ReceptionistCustomerItem>.from(customers);
      return;
    }

    filteredJobCards = jobCards.where((ReceptionistJobCardItem card) {
      return card.id.toLowerCase().contains(query) ||
          card.customerName.toLowerCase().contains(query) ||
          card.vehicleNumber.toLowerCase().contains(query) ||
          card.statusLabel.toLowerCase().contains(query);
    }).toList();

    filteredBillingItems = billingItems.where((ReceptionistBillingItem item) {
      return item.id.toLowerCase().contains(query) ||
          item.customerName.toLowerCase().contains(query) ||
          item.vehicleNumber.toLowerCase().contains(query) ||
          item.statusLabel.toLowerCase().contains(query);
    }).toList();

    filteredCustomers = customers.where((ReceptionistCustomerItem customer) {
      final String label = customerLabel(customer).toLowerCase();
      return label.contains(query) ||
          customer.name.toLowerCase().contains(query) ||
          customer.email.toLowerCase().contains(query) ||
          customer.mobileNumber.toLowerCase().contains(query) ||
          customer.vehicleNumber.toLowerCase().contains(query);
    }).toList();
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
        return partItems;
      case ReceptionistInventoryTab.vendor:
        return vendorItems;
      case ReceptionistInventoryTab.purchaseOrder:
        return purchaseOrderItems;
    }
  }

  void onCreateInventoryItemTap() {
    switch (selectedInventoryTab) {
      case ReceptionistInventoryTab.part:
        Get.toNamed(RoutesConstants.addPartScreen);
        break;
      case ReceptionistInventoryTab.vendor:
        Get.toNamed(RoutesConstants.addVendorScreen);
        break;
      case ReceptionistInventoryTab.purchaseOrder:
        Get.toNamed(RoutesConstants.addPurchaseOrderScreen);
        break;
    }
  }

  ReceptionistInventoryItem createPartItem({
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
  }) {
    final int amount = _parseAmount(price);
    final String code = existingItem?.code ?? _nextInventoryCode('PC', partItems);
    final String normalizedStock = stock.trim().isEmpty ? '0 units' : stock.trim();
    final String normalizedPrice = _formatRupee(price);
    final String status = _inventoryStockStatus(normalizedStock);
    final ReceptionistInventoryItem item = ReceptionistInventoryItem(
      code: code,
      title: partName.trim(),
      subtitle: vendorName.trim(),
      imagePath: imagePath.trim(),
      status: status,
      primaryMeta: normalizedStock,
      secondaryMeta: date.trim(),
      date: date.trim(),
      amount: amount,
      details: <String, String>{
        'Date': date.trim(),
        'Part name': partName.trim(),
        'Category': category.trim(),
        'Vendor': vendorName.trim(),
        'Stock': normalizedStock,
        'Price': normalizedPrice,
        'Manufacturer name': manufacturerName.trim(),
        'Warranty': warranty.trim(),
      },
    );

    _upsertInventoryItem(partItems, item, existingItem: existingItem);
    update();
    return item;
  }

  ReceptionistInventoryItem createVendorItem({
    ReceptionistInventoryItem? existingItem,
    required String contactPersonName,
    required String vendorName,
    required String mobileNumber,
    required String email,
    required String address,
    required List<String> categories,
    required String gender,
  }) {
    final String code = existingItem?.code ?? _nextInventoryCode('V', vendorItems);
    final String categoryLabel = categories.join(', ');
    final ReceptionistInventoryItem item = ReceptionistInventoryItem(
      code: code,
      title: vendorName.trim(),
      subtitle: contactPersonName.trim(),
      headerSubtitle: email.trim(),
      status: 'Available',
      primaryMeta: email.trim(),
      secondaryMeta: formatDate(DateTime.now()),
      date: formatDate(DateTime.now()),
      amount: _parseAmount(mobileNumber),
      details: <String, String>{
        'Contact Person': contactPersonName.trim(),
        'Mobile no.': mobileNumber.trim(),
        'Vendor name': vendorName.trim(),
        'Address': address.trim(),
        'Categories Supplied': categoryLabel,
        'Gender': gender.trim(),
      },
    );

    _upsertInventoryItem(vendorItems, item, existingItem: existingItem);
    update();
    return item;
  }

  ReceptionistInventoryItem createPurchaseOrderItem({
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
  }) {
    final int unitPrice = _parseAmount(price);
    final int quantityValue = int.tryParse(quantity.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    final int totalAmount = unitPrice * quantityValue;
    final String code =
        existingItem?.code ?? _nextInventoryCode('PUR', purchaseOrderItems);
    final ReceptionistInventoryItem item = ReceptionistInventoryItem(
      code: code,
      title: vendorName.trim(),
      subtitle: partName.trim(),
      headerSubtitle: email.trim(),
      status: 'Active',
      primaryMeta: email.trim(),
      secondaryMeta: purchaseDate.trim(),
      date: purchaseDate.trim(),
      amount: totalAmount,
      details: <String, String>{
        'Purchase date': purchaseDate.trim(),
        'Mobile no.': mobileNumber.trim(),
        'Address': address.trim(),
        'Manufacturer name': manufacturerName.trim(),
        'Part name': partName.trim(),
        'Price': _formatPlainNumber(price),
        'Quantity': quantityValue.toString(),
        'Amount': _formatRupee(totalAmount.toString()),
      },
    );

    _upsertInventoryItem(
      purchaseOrderItems,
      item,
      existingItem: existingItem,
    );
    update();
    return item;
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

  void _upsertInventoryItem(
    List<ReceptionistInventoryItem> target,
    ReceptionistInventoryItem item, {
    ReceptionistInventoryItem? existingItem,
  }) {
    if (existingItem != null) {
      final int existingIndex = target.indexWhere(
        (ReceptionistInventoryItem current) => identical(current, existingItem),
      );
      if (existingIndex >= 0) {
        target[existingIndex] = item;
        return;
      }
    }
    target.insert(0, item);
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
    final int quantity = int.tryParse(stock.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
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

  String _formatPlainNumber(String value) {
    return _parseAmount(value).toString();
  }

  void onExportEarningsTap() {
    Get.snackbar('Export', 'Export list feature coming soon.');
  }

  List<ReceptionistPaymentRecord> paymentRecordsForDay(DateTime day) {
    return paymentRecords.where((ReceptionistPaymentRecord record) {
      return record.timestamp.year == day.year &&
          record.timestamp.month == day.month &&
          record.timestamp.day == day.day;
    }).toList()
      ..sort(
        (ReceptionistPaymentRecord a, ReceptionistPaymentRecord b) =>
            b.timestamp.compareTo(a.timestamp),
      );
  }

  int paymentTotalForDay(DateTime day) {
    return paymentRecordsForDay(day).fold<int>(
      0,
      (int total, ReceptionistPaymentRecord record) => total + record.amount,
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
