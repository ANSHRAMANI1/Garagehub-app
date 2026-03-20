import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/storage_constants.dart';
import 'package:garage_hub/infrastructure/models/job_card_creation_model.dart';
import 'package:garage_hub/infrastructure/services/auth_service.dart';
import 'package:garage_hub/infrastructure/services/job_card_service.dart';
import 'package:garage_hub/infrastructure/shared/shared_preference_service.dart';

class ReceptionistStatusTone {
  final Color backgroundColor;
  final Color textColor;

  const ReceptionistStatusTone({
    required this.backgroundColor,
    required this.textColor,
  });
}

class ReceptionistStatItem {
  final String titleKey;
  final String subtitleKey;
  final int value;
  final IconData leadingIcon;
  final IconData trailingIcon;

  const ReceptionistStatItem({
    required this.titleKey,
    required this.subtitleKey,
    required this.value,
    required this.leadingIcon,
    required this.trailingIcon,
  });
}

class ReceptionistJobCardItem {
  final JobCardCreationModel jobCard;
  final String id;
  final String customerName;
  final String vehicleNumber;
  final String statusLabel;
  final int amount;
  final DateTime date;
  final ReceptionistStatusTone statusTone;

  const ReceptionistJobCardItem({
    required this.jobCard,
    required this.id,
    required this.customerName,
    required this.vehicleNumber,
    required this.statusLabel,
    required this.amount,
    required this.date,
    required this.statusTone,
  });
}

class ReceptionistBillingItem {
  final String idKey;
  final String customerNameKey;
  final String vehicleNumberKey;
  final String statusKey;
  final int amount;
  final DateTime date;
  final ReceptionistStatusTone statusTone;

  const ReceptionistBillingItem({
    required this.idKey,
    required this.customerNameKey,
    required this.vehicleNumberKey,
    required this.statusKey,
    required this.amount,
    required this.date,
    required this.statusTone,
  });
}

class HomeReceptionistController extends GetxController {
  final TextEditingController searchController = TextEditingController();
  final NumberFormat _currencyFormatter = NumberFormat.decimalPattern();
  final DateFormat _dateFormatter = DateFormat('dd MMM yyyy');
  final JobCardService _jobCardService = JobCardService();
  StreamSubscription<List<JobCardCreationModel>>? _jobCardSubscription;

  String userName = '';
  int selectedNavIndex = -1;
  ReceptionistHomeSection currentSection = ReceptionistHomeSection.home;

  final List<ReceptionistStatItem> stats = <ReceptionistStatItem>[];
  final List<ReceptionistJobCardItem> jobCards =
      <ReceptionistJobCardItem>[];
  final List<ReceptionistBillingItem> billingItems =
      <ReceptionistBillingItem>[];

  List<ReceptionistJobCardItem> filteredJobCards =
      <ReceptionistJobCardItem>[];
  List<ReceptionistBillingItem> filteredBillingItems =
      <ReceptionistBillingItem>[];

  @override
  void onInit() {
    super.onInit();
    _loadUserData();
    _loadDemoData();
    _listenJobCards();
    _applySearch();
    _applyInitialSection();
  }

  @override
  void onClose() {
    searchController.dispose();
    _jobCardSubscription?.cancel();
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
      final String? cachedName =
          await SharedPreferenceService.getStringValue(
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
    const ReceptionistStatusTone neutralStatus = ReceptionistStatusTone(
      backgroundColor: ColorConstants.greyF5,
      textColor: ColorConstants.grey7F,
    );
    final DateTime now = DateTime.now();


    stats
      ..clear()
      ..addAll(
        <ReceptionistStatItem>[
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
        ],
      );

    jobCards.clear();

    billingItems
      ..clear()
      ..addAll(
        <ReceptionistBillingItem>[
          ReceptionistBillingItem(
            idKey: AppConstants.sampleBillingIdText,
            customerNameKey: AppConstants.sampleCustomerNameText,
            vehicleNumberKey: AppConstants.sampleVehicleNumberText,
            statusKey: AppConstants.rejectedStatusText,
            amount: 2450,
            date: DateTime(now.year, now.month, 5),
            statusTone: neutralStatus,
          ),
          ReceptionistBillingItem(
            idKey: AppConstants.sampleJobIdText,
            customerNameKey: AppConstants.sampleCustomerNameText,
            vehicleNumberKey: AppConstants.sampleVehicleNumberText,
            statusKey: AppConstants.testingStatusText,
            amount: 2450,
            date: DateTime(now.year, now.month, 5),
            statusTone: neutralStatus,
          ),
        ],
      );
  }

  void _listenJobCards() {
    _jobCardSubscription?.cancel();
    _jobCardSubscription =
        _jobCardService.watchJobCards().listen((List<JobCardCreationModel> data) {
      jobCards
        ..clear()
        ..addAll(data.map(_mapJobCardToItem));
      _applySearch();
      update();
    });
  }

  ReceptionistJobCardItem _mapJobCardToItem(JobCardCreationModel model) {
    final ReceptionistStatusTone tone = _statusToneForCode(model.status);
    final int amount =
        _parseAmount(model.laborCost) + _parseAmount(model.partsCost);

    final DateTime date = model.createdAt ?? DateTime.now();

    return ReceptionistJobCardItem(
      jobCard: model,
      id: model.jobCardNumber.isNotEmpty ? model.jobCardNumber : model.id,
      customerName: model.customerName,
      vehicleNumber: model.vehicleNumber,
      statusLabel: _statusLabelForCode(model.status),
      amount: amount,
      date: date,
      statusTone: tone,
    );
  }

  int _parseAmount(String value) {
    final String cleaned = value.replaceAll(RegExp('[^0-9]'), '');
    return int.tryParse(cleaned) ?? 0;
  }

  String _statusLabelForCode(String status) {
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

  ReceptionistStatusTone _statusToneForCode(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return const ReceptionistStatusTone(
          backgroundColor: ColorConstants.greyF5,
          textColor: ColorConstants.grey7F,
        );
      case 'testing':
        return const ReceptionistStatusTone(
          backgroundColor: ColorConstants.greyF5,
          textColor: ColorConstants.grey7F,
        );
      case 'pending':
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

  void onJobCardFilterTap() {}

  void onCreateJobCardTap() {
    Get.toNamed(RoutesConstants.createJobCardScreen);
  }

  void onJobCardItemTap(ReceptionistJobCardItem item) {
    Get.toNamed(
      RoutesConstants.receptionistJobCardDetailsScreen,
      arguments: {
        'jobCard': item.jobCard,
      },
    );
  }

  void onSeeAllJobs() {
    selectedNavIndex = 0;
    currentSection = ReceptionistHomeSection.jobCard;
    update();
  }

  void onSeeAllBilling() {}

  void _applySearch() {
    final String query = searchController.text.trim().toLowerCase();
    if (query.isEmpty) {
      filteredJobCards = List<ReceptionistJobCardItem>.from(jobCards);
      filteredBillingItems = List<ReceptionistBillingItem>.from(billingItems);
      return;
    }

    filteredJobCards = jobCards.where((ReceptionistJobCardItem card) {
      return card.id.toLowerCase().contains(query) ||
          card.customerName.toLowerCase().contains(query) ||
          card.vehicleNumber.toLowerCase().contains(query) ||
          card.statusLabel.toLowerCase().contains(query);
    }).toList();

    filteredBillingItems = billingItems.where((ReceptionistBillingItem item) {
      return item.idKey.tr.toLowerCase().contains(query) ||
          item.customerNameKey.tr.toLowerCase().contains(query) ||
          item.vehicleNumberKey.tr.toLowerCase().contains(query) ||
          item.statusKey.tr.toLowerCase().contains(query);
    }).toList();
  }

  String formatCurrency(int amount) {
    return '${AppConstants.currencySymbol.tr}${_currencyFormatter.format(amount)}';
  }

  String formatDate(DateTime date) {
    return _dateFormatter.format(date);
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
