import 'dart:io';

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:garage_hub/UI/common_widgets/common_app_bar.dart';
import 'package:garage_hub/UI/screens/common_screens/job_card_details_section/widgets/add_note_bottom_sheet.dart';
import 'package:garage_hub/UI/screens/common_screens/job_card_details_section/widgets/customer_action_bar.dart';
import 'package:garage_hub/UI/screens/common_screens/job_card_details_section/widgets/decline_reason_selector.dart';
import 'package:get/get.dart';
import 'package:insta_image_viewer/insta_image_viewer.dart';
import 'package:garage_hub/UI/common_widgets/app_text_field.dart';
import 'package:garage_hub/UI/common_widgets/common_info_card.dart';
import 'package:garage_hub/UI/common_widgets/common_label_value_row.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/models/job_card_details_model.dart';
import 'package:garage_hub/infrastructure/models/job_card_status.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

import 'job_card_details_controller.dart';

class JobCardDetailsScreen extends GetView<JobCardDetailsController> {
  const JobCardDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<JobCardDetailsController>(
      init: JobCardDetailsController(),
      builder: (JobCardDetailsController controller) {
        return Scaffold(
          backgroundColor: ColorConstants.backgroundColor,
          appBar: CommonAppBar(title: 'Job card Details', onBack: Get.back),
          body: SafeArea(
            top: false,
            child: SingleChildScrollView(
              controller: controller.scrollController,
              padding: EdgeInsets.fromLTRB(
                w * 0.06,
                h * 0.010,
                w * 0.06,
                h * 0.024,
              ),
              child: Column(
                children: [
                  _TopSection(controller: controller),
                  if (!controller.isCustomerView)
                    CommonInfoCard(
                      title: 'Customer information',
                      showBorder: true,
                      showShadow: true,
                      child: _InfoSectionRows(
                        items: controller.details.customerInfo,
                      ),
                    )
                  else
                    CommonInfoCard(
                      title: 'Garage Details',
                      showBorder: true,
                      showShadow: true,
                      child: _InfoSectionRows(
                        items: controller.details.customerInfo,
                      ),
                    ),
                  CommonInfoCard(
                    title: 'Vehicle information',
                    showBorder: true,
                    showShadow: true,
                    child: _InfoSectionRows(
                      items: controller.details.vehicleInfo,
                    ),
                  ),
                  CommonInfoCard(
                    title: 'Work Requested Details',
                    showBorder: true,
                    showShadow: false,
                    child: _WorkRequestedSection(
                      details: controller.details.workDetails,
                    ),
                  ),
                  if (controller.canEditSuggestedRepair)
                    _SuggestedRepairEditorCard(controller: controller),
                  if (controller.hasSuggestedRepairData)
                    CommonInfoCard(
                      title: AppConstants.recommendedServicesText.tr,
                      showBorder: true,
                      showShadow: true,
                      child: _InfoSectionRows(
                        items: controller.suggestedRepairInfo,
                      ),
                    ),
                  if (controller.showSavedDeclineReasons)
                    CommonInfoCard(
                      title: 'Decline Reasons',
                      showBorder: true,
                      showShadow: true,
                      child: _DeclineReasonsSection(
                        reasons: controller.selectedDeclineReasons.toList(),
                      ),
                    ),
                  if (controller.savedNotes.isNotEmpty)
                    CommonInfoCard(
                      title: 'Notes',
                      showBorder: true,
                      showShadow: true,
                      child: _NotesSection(items: controller.savedNotes),
                    ),
                  CommonInfoCard(
                    title: 'Parts information',
                    showBorder: true,
                    showShadow: true,
                    child: _InfoSectionRows(
                      items: controller.details.partsInfo,
                    ),
                  ),
                  CommonInfoCard(
                    title: 'Estimated Cost',
                    showBorder: true,
                    showShadow: true,
                    child: _EstimatedCostSection(
                      items: controller.details.estimatedCost,
                    ),
                  ),
                  if (controller.showCustomerApprovalActions) ...[
                    SizedBox(height: h * 0.016),
                    DeclineReasonSelector(
                      isOpen: controller.showDeclineReasons,
                      reasons: controller.declineReasons,
                      selected: controller.selectedDeclineReasons,
                      onToggleOpen: controller.toggleDeclineReasons,
                      onReasonToggle: controller.toggleDeclineReason,
                    ),
                    SizedBox(height: h * 0.018),
                    CustomerActionBar(
                      onApprove: () => controller.onCustomerApprove(),
                      onDecline: () => controller.onCustomerDecline(),
                      isLoading: controller.isActionLoading(
                        JobCardStatus.estimateApproved.value,
                      ) ||
                          controller.isActionLoading(
                            JobCardStatus.estimationDeclined.value,
                          ),
                    ),
                  ],
                  if (controller.isCustomerView &&
                      controller.isCompletedStatus) ...[
                    SizedBox(height: h * 0.018),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed:
                            controller.isInvoiceDownloading ? null : controller.onDownloadInvoice,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ColorConstants.primaryBtnColor,
                          foregroundColor: ColorConstants.primaryBtnTextColor,
                          elevation: 0,
                          padding: EdgeInsets.symmetric(vertical: h * 0.017),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            fontFamily: FontConstant.archivoMedium,
                          ),
                        ),
                        child: controller.isInvoiceDownloading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(AppConstants.downloadInvoiceText.tr),
                      ),
                    ),
                  ],
                  if (controller.showBottomMechanicPrimaryAction) ...[
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: controller.isActionInProgress
                            ? null
                            : controller.showCompleteTestingAction
                                ? controller.onCompleteTestingTap
                                : () => _showAddNoteBottomSheet(controller),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ColorConstants.primaryBtnColor,
                          foregroundColor: ColorConstants.primaryBtnTextColor,
                          elevation: 0,
                          padding: EdgeInsets.symmetric(vertical: h * 0.017),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: controller.isActionLoading(
                                JobCardStatus.completed.value,
                              )
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                controller.showCompleteTestingAction
                                    ? 'Complete Testing'
                                    : 'Add notes',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: FontConstant.archivoMedium,
                                ),
                              ),
                      ),
                    ),
                    if (controller.showSendForApprovalAction) ...[
                      SizedBox(height: h * 0.012),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: controller.isSavingSuggestedRepair
                                  || controller.isActionInProgress
                              ? null
                              : controller.onSendForApprovalTap,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ColorConstants.primaryBtnColor,
                            foregroundColor: ColorConstants.primaryBtnTextColor,
                            elevation: 0,
                            padding: EdgeInsets.symmetric(vertical: h * 0.017),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: controller.isActionLoading(
                                  JobCardStatus.sentForApproval.value,
                                )
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Send for Approval',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    fontFamily: FontConstant.archivoMedium,
                                  ),
                                ),
                        ),
                      ),
                    ],
                    if (controller.showSendForTestingAction) ...[
                      SizedBox(height: h * 0.012),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: controller.isActionInProgress
                              ? null
                              : controller.onSendForTestingTap,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ColorConstants.primaryBtnColor,
                            foregroundColor: ColorConstants.primaryBtnTextColor,
                            elevation: 0,
                            padding: EdgeInsets.symmetric(vertical: h * 0.017),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: controller.isActionLoading(
                                  JobCardStatus.testing.value,
                                )
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Send for Testing',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    fontFamily: FontConstant.archivoMedium,
                                  ),
                                ),
                        ),
                      ),
                    ],
                    if (controller.showSendPartRequestAction) ...[
                      SizedBox(height: h * 0.012),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: controller.isActionInProgress
                              ? null
                              : controller.onSendPartRequestTap,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ColorConstants.primaryBtnColor,
                            foregroundColor: ColorConstants.primaryBtnTextColor,
                            elevation: 0,
                            padding: EdgeInsets.symmetric(vertical: h * 0.017),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: controller.isActionLoading('send_part_request')
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Send part request',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    fontFamily: FontConstant.archivoMedium,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ],
                  if (controller.showApprovePartRequestAction) ...[
                    SizedBox(height: h * 0.018),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: controller.isActionInProgress
                            ? null
                            : controller.onApprovePartRequestTap,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ColorConstants.primaryBtnColor,
                          foregroundColor: ColorConstants.primaryBtnTextColor,
                          elevation: 0,
                          padding: EdgeInsets.symmetric(vertical: h * 0.017),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: controller.isActionLoading('approve_part_request')
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Approve part request',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: FontConstant.archivoMedium,
                                ),
                              ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showAddNoteBottomSheet(JobCardDetailsController controller) {
    controller.prepareAddNoteSheet();
    Get.bottomSheet<void>(
      AddNoteBottomSheet(controller: controller),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.55),
    );
  }
}

class _TopSection extends StatelessWidget {
  const _TopSection({required this.controller});

  final JobCardDetailsController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: EdgeInsets.only(top: h * 0.012, bottom: h * 0.014),
            child: _TopActionChip(
              label: 'Status Timeline',
              onTap: controller.onStatusTimelineTap,
            ),
          ),
        ),
        if (!controller.isCustomerView) _SummaryCard(controller: controller),
        _MetaInformationRow(controller: controller),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.controller});

  final JobCardDetailsController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: h * 0.014),
      padding: EdgeInsets.fromLTRB(w * 0.04, h * 0.022, w * 0.04, h * 0.020),
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ColorConstants.primaryBtnMediumLightColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    controller.headingStatusLabel,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                      fontFamily: FontConstant.archivoMedium,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: w * 0.05,
                      vertical: h * 0.013,
                    ),
                    decoration: BoxDecoration(
                      color: ColorConstants.primaryBtnLightColor,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.access_time_rounded,
                          size: h * 0.030,
                          color: ColorConstants.authLinkTextColor,
                        ),
                        SizedBox(width: w * 0.020),
                        Text(
                          controller.elapsedTimeLabel,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: ColorConstants.authLinkTextColor,
                            fontFamily: FontConstant.archivoBold,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(width: w * 0.03),
              _ProgressRing(
                label: controller.progressLabel,
                value: controller.progressValue,
              ),
            ],
          ),
          if (controller.showDiagnosisAction) ...[
            SizedBox(height: h * 0.020),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: controller.isActionInProgress
                    ? null
                    : controller.onStartDiagnosisTap,
                icon: controller.isActionLoading(
                        JobCardStatus.diagnosisStarted.value,
                      )
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(
                        controller.isDiagnosisRunning
                            ? Icons.stop_rounded
                            : Icons.play_arrow_rounded,
                        size: 14,
                      ),
                label: Text(
                  controller.isDiagnosisRunning
                      ? 'Stop Diagnosis'
                      : 'Start Diagnosis',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorConstants.primaryBtnColor,
                  foregroundColor: ColorConstants.primaryBtnTextColor,
                  elevation: 0,
                  padding: EdgeInsets.symmetric(vertical: h * 0.017),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    fontFamily: FontConstant.archivoMedium,
                  ),
                ),
              ),
            ),
          ],
          if (controller.showRepairAction) ...[
            SizedBox(height: h * 0.020),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: controller.isActionInProgress
                    ? null
                    : controller.onStartRepairTap,
                icon: controller.isActionLoading(
                        JobCardStatus.workInProgress.value,
                      )
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(
                        controller.isRepairRunning
                            ? Icons.stop_rounded
                            : Icons.play_arrow_rounded,
                        size: 14,
                      ),
                label: Text(
                  controller.isRepairRunning
                      ? 'Stop Repairing'
                      : 'Start Repairing',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorConstants.primaryBtnColor,
                  foregroundColor: ColorConstants.primaryBtnTextColor,
                  elevation: 0,
                  padding: EdgeInsets.symmetric(vertical: h * 0.017),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    fontFamily: FontConstant.archivoMedium,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MetaInformationRow extends StatelessWidget {
  const _MetaInformationRow({required this.controller});

  final JobCardDetailsController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: h * 0.014),
      padding: EdgeInsets.symmetric(horizontal: w * 0.04, vertical: h * 0.018),
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF666666),
                  fontFamily: FontConstant.archivoMedium,
                  fontWeight: FontWeight.w500,
                ),
                children: [
                  const TextSpan(text: 'Job card ID:  '),
                  TextSpan(
                    text: controller.jobCard.jobId,
                    style: const TextStyle(
                      fontSize: 18,
                      color: Colors.black,
                      fontFamily: FontConstant.archivoBold,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            constraints: BoxConstraints(minWidth: w * 0.30),
            padding: EdgeInsets.symmetric(
              horizontal: w * 0.038,
              vertical: h * 0.011,
            ),
            decoration: BoxDecoration(
              color: ColorConstants.primaryBtnLightColor,
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: Text(
              controller.currentStatusLabel,
              style: const TextStyle(
                fontSize: 12,
                color: ColorConstants.authLinkTextColor,
                fontWeight: FontWeight.w600,
                fontFamily: FontConstant.archivoMedium,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SuggestedRepairEditorCard extends StatelessWidget {
  const _SuggestedRepairEditorCard({required this.controller});

  final JobCardDetailsController controller;

  @override
  Widget build(BuildContext context) {
    return CommonInfoCard(
      title: 'Suggested Repair Draft',
      showBorder: true,
      showShadow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FieldLabel(label: AppConstants.recommendedServiceLabelText.tr),
          AppTextField(
            controller: controller.suggestedRepairController,
            hintText: AppConstants.recommendedServiceHintText.tr,
            onChanged: (_) => controller.update(),
          ),
          SizedBox(height: h * 0.014),
          _FieldLabel(label: AppConstants.recommendationReasonLabelText.tr),
          _MultilineInput(
            controller: controller.recommendationReasonController,
            hintText: AppConstants.recommendationReasonHintText.tr,
            onChanged: (_) => controller.update(),
          ),
          SizedBox(height: h * 0.014),
          Row(
            children: [
              Expanded(
                child: _LabeledTextField(
                  label: AppConstants.laborCostLabelText.tr,
                  controller: controller.laborCostController,
                  hintText: AppConstants.laborCostHintText.tr,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => controller.update(),
                ),
              ),
              SizedBox(width: w * 0.03),
              Expanded(
                child: _LabeledTextField(
                  label: AppConstants.partsCostLabelText.tr,
                  controller: controller.partsCostController,
                  hintText: AppConstants.partsCostHintText.tr,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => controller.update(),
                ),
              ),
            ],
          ),
          SizedBox(height: h * 0.014),
          Row(
            children: [
              Expanded(
                child: _LabeledTextField(
                  label: AppConstants.partNameLabelText.tr,
                  controller: controller.partNameController,
                  hintText: AppConstants.partNameLabelText.tr,
                  onChanged: (_) => controller.update(),
                ),
              ),
              SizedBox(width: w * 0.03),
              Expanded(
                child: _LabeledTextField(
                  label: AppConstants.partCodeLabelText.tr,
                  controller: controller.partCodeController,
                  hintText: AppConstants.partCodeLabelText.tr,
                  onChanged: (_) => controller.update(),
                ),
              ),
            ],
          ),
          SizedBox(height: h * 0.014),
          Row(
            children: [
              Expanded(
                child: _LabeledTextField(
                  label: AppConstants.quantityRequiredLabelText.tr,
                  controller: controller.quantityRequiredController,
                  hintText: AppConstants.quantityRequiredLabelText.tr,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => controller.update(),
                ),
              ),
              SizedBox(width: w * 0.03),
              Expanded(
                child: _LabeledTextField(
                  label: AppConstants.priceLabelText.tr,
                  controller: controller.partPriceController,
                  hintText: AppConstants.priceLabelText.tr,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => controller.update(),
                ),
              ),
            ],
          ),
          SizedBox(height: h * 0.018),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: controller.isSavingSuggestedRepair
                  ? null
                  : controller.onSaveSuggestedRepairTap,
              style: OutlinedButton.styleFrom(
                foregroundColor: ColorConstants.authLinkTextColor,
                side: BorderSide(color: ColorConstants.primaryBtnColor),
                padding: EdgeInsets.symmetric(vertical: h * 0.016),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                controller.isSavingSuggestedRepair
                    ? 'Saving...'
                    : 'Save Suggested Repair',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  fontFamily: FontConstant.archivoMedium,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: h * 0.008),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: ColorConstants.authLinkTextColor,
          fontFamily: FontConstant.archivoMedium,
        ),
      ),
    );
  }
}

class _LabeledTextField extends StatelessWidget {
  const _LabeledTextField({
    required this.label,
    required this.controller,
    required this.hintText,
    this.keyboardType = TextInputType.text,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final String hintText;
  final TextInputType keyboardType;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(label: label),
        AppTextField(
          controller: controller,
          hintText: hintText,
          keyboardType: keyboardType,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _MultilineInput extends StatelessWidget {
  const _MultilineInput({
    required this.controller,
    required this.hintText,
    this.onChanged,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      minLines: 3,
      maxLines: 5,
      onChanged: onChanged,
      style: const TextStyle(
        fontSize: 14.5,
        color: Colors.black,
        fontFamily: FontConstant.archivoRegular,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(
          fontSize: 14.5,
          color: ColorConstants.greyBB,
          fontFamily: FontConstant.archivoRegular,
        ),
        filled: true,
        fillColor: ColorConstants.white,
        contentPadding: EdgeInsets.symmetric(
          horizontal: w * 0.04,
          vertical: h * 0.018,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: ColorConstants.primaryBtnLightColor,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: ColorConstants.primaryBtnLightColor,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: ColorConstants.grey888),
        ),
      ),
    );
  }
}

class _InfoSectionRows extends StatelessWidget {
  const _InfoSectionRows({required this.items});

  final List<DetailInfoRow> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: items.asMap().entries.map((entry) {
        final bool isLast = entry.key == items.length - 1;
        return CommonLabelValueRow(
          label: entry.value.label,
          value: entry.value.value,
          bottomSpacing: isLast ? 0 : null,
        );
      }).toList(),
    );
  }
}

class _WorkRequestedSection extends StatelessWidget {
  const _WorkRequestedSection({required this.details});

  final WorkRequestedDetails details;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CommonLabelValueRow(
          label: 'Service Type',
          value: details.serviceType,
          bottomSpacing: h * 0.005,
        ),
        Padding(
          padding: EdgeInsets.only(bottom: h * 0.012),
          child: Text(
            details.serviceName,
            style: const TextStyle(
              fontSize: 10.5,
              height: 1.45,
              color: Colors.black,
              fontFamily: FontConstant.archivoMedium,
            ),
          ),
        ),
        const Text(
          'Customer Complaint',
          style: TextStyle(
            fontSize: 10.5,
            color: Color(0xFF666666),
            fontFamily: FontConstant.archivoMedium,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: h * 0.004),
        Text(
          details.complaint,
          style: const TextStyle(
            fontSize: 10.5,
            height: 1.45,
            color: Colors.black,
            fontFamily: FontConstant.archivoMedium,
          ),
        ),
        SizedBox(height: h * 0.012),
        const Text(
          'Image',
          style: TextStyle(
            fontSize: 10.5,
            color: Color(0xFF666666),
            fontFamily: FontConstant.archivoMedium,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: h * 0.008),
        Row(
          children: List<Widget>.generate(_imageCount(details), (index) {
            final bool hasUrl =
                details.imageUrls.isNotEmpty &&
                index < details.imageUrls.length;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: index == _imageCount(details) - 1 ? 0 : w * 0.025,
                ),
                child: hasUrl
                    ? _NetworkImageCard(imageUrl: details.imageUrls[index])
                    : const _ImagePlaceholderCard(),
              ),
            );
          }),
        ),
      ],
    );
  }

  int _imageCount(WorkRequestedDetails details) {
    if (details.imageUrls.isNotEmpty) {
      return details.imageUrls.length;
    }
    return details.imageCount;
  }
}

class _EstimatedCostSection extends StatelessWidget {
  const _EstimatedCostSection({required this.items});

  final List<CostInfoRow> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: items.asMap().entries.map((entry) {
        final CostInfoRow item = entry.value;
        final bool isLast = entry.key == items.length - 1;
        return CommonLabelValueRow(
          label: item.label,
          value: item.value,
          labelStyle: TextStyle(
            fontSize: item.isHighlighted ? 11 : 10.5,
            color: item.isHighlighted ? Colors.black : const Color(0xFF666666),
            fontFamily: item.isHighlighted
                ? FontConstant.archivoBold
                : FontConstant.archivoMedium,
            fontWeight: item.isHighlighted ? FontWeight.w700 : FontWeight.w500,
          ),
          valueStyle: TextStyle(
            fontSize: item.isHighlighted ? 11 : 10.5,
            color: Colors.black,
            fontFamily: item.isHighlighted
                ? FontConstant.archivoBold
                : FontConstant.archivoMedium,
            fontWeight: FontWeight.w700,
          ),
          bottomSpacing: isLast ? 0 : null,
        );
      }).toList(),
    );
  }
}

class _DeclineReasonsSection extends StatelessWidget {
  const _DeclineReasonsSection({required this.reasons});

  final List<String> reasons;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: w * 0.025,
      runSpacing: h * 0.012,
      children: reasons
          .map(
            (String reason) => Container(
              padding: EdgeInsets.symmetric(
                horizontal: w * 0.032,
                vertical: h * 0.010,
              ),
              decoration: BoxDecoration(
                color: ColorConstants.primaryBtnLightColor,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: ColorConstants.primaryBtnMediumLightColor,
                ),
              ),
              child: Text(
                reason,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: ColorConstants.authLinkTextColor,
                  fontFamily: FontConstant.archivoMedium,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _NotesSection extends StatelessWidget {
  const _NotesSection({required this.items});

  final List<JobCardNote> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: items.asMap().entries.map((entry) {
        final JobCardNote item = entry.value;
        final bool isLast = entry.key == items.length - 1;
        return Container(
          width: double.infinity,
          margin: EdgeInsets.only(bottom: isLast ? 0 : h * 0.016),
          padding: EdgeInsets.symmetric(
            horizontal: w * 0.035,
            vertical: w * 0.035,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFF8F8F8),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: ColorConstants.primaryBtnLightColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (item.createdLabel != null) ...[
                Text(
                  item.createdLabel!,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF666666),
                    fontFamily: FontConstant.archivoMedium,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: h * 0.010),
              ],
              if (item.note.isNotEmpty)
                Text(
                  item.note,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: Colors.black,
                    fontFamily: FontConstant.archivoMedium,
                  ),
                ),
              if (item.imagePath != null) ...[
                if (item.note.isNotEmpty) SizedBox(height: h * 0.014),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: _NoteImage(imagePath: item.imagePath!),
                ),
              ],
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _NoteImage extends StatelessWidget {
  const _NoteImage({required this.imagePath});

  final String imagePath;

  @override
  Widget build(BuildContext context) {
    if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
      return SizedBox(
        width: double.infinity,
        height: h * 0.18,
        child: InstaImageViewer(
          imageUrl: imagePath,
          backgroundColor: Colors.black,
          backgroundIsTransparent: false,
          child: CachedNetworkImage(
            imageUrl: imagePath,
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
            placeholder: (_, __) => const _ImagePlaceholderCard(),
            errorWidget: (_, __, ___) => const _ImagePlaceholderCard(),
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      height: h * 0.18,
      child: InstaImageViewer(
        backgroundColor: Colors.black,
        backgroundIsTransparent: false,
        child: _AdaptiveImage(
          imageProvider: FileImage(File(imagePath)),
          thumbnailFit: BoxFit.cover,
        ),
      ),
    );
  }
}

class _TopActionChip extends StatelessWidget {
  const _TopActionChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: w * 0.05,
          vertical: h * 0.014,
        ),
        decoration: BoxDecoration(
          color: ColorConstants.primaryBtnColor,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.access_time_rounded,
              color: Colors.white,
              size: 20,
            ),
            SizedBox(width: w * 0.020),
            Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                fontFamily: FontConstant.archivoMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({required this.label, required this.value});

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: w * 0.19,
      height: w * 0.19,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: w * 0.19,
            height: w * 0.19,
            child: CircularProgressIndicator(
              value: value,
              strokeWidth: 6,
              strokeCap: StrokeCap.round,
              backgroundColor: ColorConstants.primaryBtnLightColor,
              valueColor: const AlwaysStoppedAnimation<Color>(
                ColorConstants.primaryBtnColor,
              ),
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Colors.black,
              fontFamily: FontConstant.archivoMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _ImagePlaceholderCard extends StatelessWidget {
  const _ImagePlaceholderCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: h * 0.085,
      decoration: BoxDecoration(
        color: ColorConstants.primaryBtnLightColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        Icons.image_outlined,
        color: ColorConstants.authLinkTextColor,
        size: h * 0.022,
      ),
    );
  }
}

class _NetworkImageCard extends StatelessWidget {
  const _NetworkImageCard({required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: h * 0.12,
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ColorConstants.primaryBtnLightColor),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: InstaImageViewer(
          imageUrl: imageUrl,
          backgroundColor: Colors.black,
          backgroundIsTransparent: false,
          child: CachedNetworkImage(
            imageUrl: imageUrl,
            fit: BoxFit.cover,
            placeholder: (_, __) => const _ImagePlaceholderCard(),
            errorWidget: (_, __, ___) => const _ImagePlaceholderCard(),
          ),
        ),
      ),
    );
  }
}

class _AdaptiveImage extends StatelessWidget {
  const _AdaptiveImage({
    required this.imageProvider,
    this.thumbnailFit = BoxFit.cover,
  });

  final ImageProvider imageProvider;
  final BoxFit thumbnailFit;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool isFullscreen = constraints.maxHeight > h * 0.3;
        return Image(
          image: imageProvider,
          width: double.infinity,
          height: double.infinity,
          fit: isFullscreen ? BoxFit.contain : thumbnailFit,
        );
      },
    );
  }
}
