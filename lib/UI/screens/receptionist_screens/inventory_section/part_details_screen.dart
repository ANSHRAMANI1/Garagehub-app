import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/common_app_bar.dart';
import 'package:garage_hub/UI/common_widgets/outlined_action_button.dart';
import 'package:garage_hub/UI/screens/receptionist_screens/home_section_receptionist/home_receptionist_controller.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';
import 'package:garage_hub/infrastructure/models/receptionist_home_models.dart';

class PartDetailsScreen extends StatefulWidget {
  const PartDetailsScreen({super.key});

  @override
  State<PartDetailsScreen> createState() => _PartDetailsScreenState();
}

class _PartDetailsScreenState extends State<PartDetailsScreen> {
  final HomeReceptionistController homeController =
      Get.find<HomeReceptionistController>();

  bool isDeleting = false;

  ReceptionistInventoryItem get item =>
      (Get.arguments as Map?)?['item'] as ReceptionistInventoryItem;

  Future<void> _deletePart() async {
    if (isDeleting || item.documentId.trim().isEmpty) {
      return;
    }

    final bool? shouldDelete = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete part'),
        content: Text('Delete ${item.title} from inventory?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text(
              'Delete',
              style: TextStyle(color: ColorConstants.redError),
            ),
          ),
        ],
      ),
    );

    if (shouldDelete != true) {
      return;
    }

    setState(() {
      isDeleting = true;
    });

    try {
      await homeController.deletePart(item);
      if (!mounted) {
        return;
      }
      Get.back<void>();
      Get.snackbar(
        'Success',
        'Part deleted successfully.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: ColorConstants.greenSuccess,
        colorText: ColorConstants.white,
      );
    } catch (_) {
      Get.snackbar(
        'Error',
        'Unable to delete part right now.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      if (mounted) {
        setState(() {
          isDeleting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants.backgroundColor,
      appBar: CommonAppBar(
        title: 'Part details',
        onBack: Get.back,
        toolbarHeight: kToolbarHeight + (screenHeight * 0.02),
        toolbarContentPadding: EdgeInsets.only(top: screenHeight * 0.012),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          screenWidth * 0.05,
          screenHeight * 0.01,
          screenWidth * 0.05,
          screenHeight * 0.03,
        ),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: OutlinedActionButton(
                    onPressed: () => Get.toNamed(
                      RoutesConstants.addPartScreen,
                      arguments: <String, dynamic>{'item': item},
                    ),
                    text: 'Edit',
                    height: screenHeight * 0.045,
                    borderRadius: 24,
                    borderColor: ColorConstants.primaryBtnColor,
                    textColor: ColorConstants.primaryBtnColor,
                    icon: const Icon(
                      Icons.edit_outlined,
                      color: ColorConstants.primaryBtnColor,
                    ),
                  ),
                ),
                SizedBox(width: screenWidth * 0.03),
                Expanded(
                  child: OutlinedActionButton(
                    onPressed: _deletePart,
                    text: isDeleting ? 'Deleting...' : 'Delete',
                    height: screenHeight * 0.045,
                    borderRadius: 24,
                    isDisabled: isDeleting,
                    borderColor: ColorConstants.redError,
                    textColor: ColorConstants.redError,
                    icon: const Icon(
                      Icons.delete_outline,
                      color: ColorConstants.redError,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: screenHeight * 0.016),
            _StatusRow(codeLabel: 'Part Code', code: item.code, status: item.status),
            SizedBox(height: screenHeight * 0.016),
            _ImageBox(imagePath: item.imagePath),
            SizedBox(height: screenHeight * 0.016),
            _DetailsCard(details: item.details),
          ],
        ),
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.codeLabel,
    required this.code,
    required this.status,
  });

  final String codeLabel;
  final String code;
  final String status;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.03,
        vertical: screenHeight * 0.014,
      ),
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: ColorConstants.blackWithAlpha08,
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          RichText(
            text: TextSpan(
              text: '$codeLabel   ',
              style: TextStyle(
                color: ColorConstants.grey888,
                fontSize: 14,
                fontFamily: FontConstant.archivoRegular,
              ),
              children: <TextSpan>[
                TextSpan(
                  text: code,
                  style: TextStyle(
                    color: ColorConstants.black,
                    fontWeight: FontWeight.w600,
                    fontFamily: FontConstant.archivoMedium,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.03,
              vertical: screenHeight * 0.008,
            ),
            decoration: BoxDecoration(
              color: ColorConstants.primaryBtnLightColor,
              borderRadius: BorderRadius.circular(50),
            ),
            child: Text(
              status,
              style: TextStyle(
                fontSize: 11,
                color: ColorConstants.primaryBtnColor,
                fontFamily: FontConstant.archivoMedium,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ImageBox extends StatelessWidget {
  const _ImageBox({required this.imagePath});

  final String imagePath;

  @override
  Widget build(BuildContext context) {
    final bool hasImage = imagePath.trim().isNotEmpty;
    final bool hasRemoteImage =
        imagePath.trim().startsWith('http://') ||
        imagePath.trim().startsWith('https://');
    return Container(
      height: screenHeight * 0.23,
      decoration: BoxDecoration(
        color: ColorConstants.primaryBtnLightColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ColorConstants.primaryBtnMediumLightColor),
        boxShadow: [
          BoxShadow(
            color: ColorConstants.blackWithAlpha08,
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      child: hasImage
          ? (!kIsWeb && !hasRemoteImage
              ? Image.file(
                  File(imagePath),
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _ImagePlaceholder(),
                )
              : Image.network(
                  imagePath,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _ImagePlaceholder(),
                ))
          : _ImagePlaceholder(),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.image_outlined,
      size: screenHeight * 0.06,
      color: ColorConstants.primaryBtnColor,
    );
  }
}

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({required this.details});
  final Map<String, String> details;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.03,
        vertical: screenHeight * 0.014,
      ),
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: ColorConstants.blackWithAlpha08,
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: details.entries.map((MapEntry<String, String> entry) {
          final bool isLast = entry.key == details.entries.last.key;
          return Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(vertical: screenHeight * 0.011),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.key,
                        style: TextStyle(
                          fontSize: 13,
                          color: ColorConstants.grey888,
                          fontFamily: FontConstant.archivoRegular,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        entry.value,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 15,
                          color: ColorConstants.black,
                          fontFamily: FontConstant.archivoMedium,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (!isLast)
                Divider(
                  color: ColorConstants.primaryBtnBorderColor,
                  height: 1,
                ),
            ],
          );
        }).toList(),
      ),
    );
  }
}
