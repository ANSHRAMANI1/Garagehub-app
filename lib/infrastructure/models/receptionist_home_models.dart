import 'package:flutter/material.dart';
import 'package:garage_hub/infrastructure/models/billing_estimate_model.dart';
import 'package:garage_hub/infrastructure/models/customer_record_model.dart';
import 'package:garage_hub/infrastructure/models/job_card_creation_model.dart';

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
  int? get orderPriority => jobCard.orderPriority;
}

class ReceptionistBillingItem {
  final BillingEstimateModel estimate;
  final String id;
  final String customerName;
  final String vehicleNumber;
  final String statusLabel;
  final int amount;
  final DateTime date;
  final ReceptionistStatusTone statusTone;

  const ReceptionistBillingItem({
    required this.estimate,
    required this.id,
    required this.customerName,
    required this.vehicleNumber,
    required this.statusLabel,
    required this.amount,
    required this.date,
    required this.statusTone,
  });
}

class ReceptionistEarningMetric {
  final String title;
  final String subtitle;
  final String value;
  final IconData icon;

  const ReceptionistEarningMetric({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.icon,
  });
}

class ReceptionistEarningItem {
  final JobCardCreationModel jobCard;
  final String id;
  final String customerName;
  final String vehicleNumber;
  final String paymentStatus;
  final String paymentMethod;
  final int amount;
  final DateTime completedAt;
  final DateTime? paymentUpdatedAt;
  final ReceptionistStatusTone statusTone;

  const ReceptionistEarningItem({
    required this.jobCard,
    required this.id,
    required this.customerName,
    required this.vehicleNumber,
    required this.paymentStatus,
    required this.paymentMethod,
    required this.amount,
    required this.completedAt,
    required this.paymentUpdatedAt,
    required this.statusTone,
  });
}

class ReceptionistInventoryItem {
  final String documentId;
  final String code;
  final String title;
  final String subtitle;
  final String imagePath;
  final String headerSubtitle;
  final String status;
  final String primaryMeta;
  final String secondaryMeta;
  final String date;
  final int amount;
  final Map<String, String> details;

  const ReceptionistInventoryItem({
    this.documentId = '',
    required this.code,
    required this.title,
    required this.subtitle,
    this.imagePath = '',
    this.headerSubtitle = '',
    required this.status,
    required this.primaryMeta,
    required this.secondaryMeta,
    required this.date,
    this.details = const <String, String>{},
    this.amount = 0,
  });
}

typedef ReceptionistCustomerItem = CustomerRecordModel;

enum ReceptionistInventoryTab { part, vendor, purchaseOrder }
