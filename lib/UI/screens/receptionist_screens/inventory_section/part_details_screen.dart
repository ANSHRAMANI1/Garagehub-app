import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/common_back_button.dart';
import 'package:garage_hub/UI/common_widgets/outlined_action_button.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';
import 'package:garage_hub/infrastructure/models/receptionist_home_models.dart';

class PartDetailsScreen extends StatelessWidget {
  const PartDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ReceptionistInventoryItem item =
        (Get.arguments as Map?)?['item'] as ReceptionistInventoryItem;

    return Scaffold(
      backgroundColor: ColorConstants.sectionBgGrey,
      appBar: AppBar(
        backgroundColor: ColorConstants.backgroundColor,
        surfaceTintColor: ColorConstants.transparent,
        elevation: 3,
        shadowColor: ColorConstants.blackWithAlpha15,
        scrolledUnderElevation: 3,
        leadingWidth: screenWidth * 0.12,
        leading: Padding(
          padding: EdgeInsets.only(left: screenWidth * 0.035),
          child: CommonBackButton(onTap: Get.back),
        ),
        titleSpacing: 0,
        title: Text(
          'Part details',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: ColorConstants.black,
            fontFamily: FontConstant.archivoBold,
          ),
        ),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.search_outlined)),
          IconButton(
            onPressed: () => Get.offAllNamed(RoutesConstants.homeReceptionistScreen),
            icon: const Icon(Icons.home_outlined),
          ),
          SizedBox(width: screenWidth * 0.01),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          screenWidth * 0.03,
          screenHeight * 0.02,
          screenWidth * 0.03,
          screenHeight * 0.03,
        ),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: SizedBox(
                width: screenWidth * 0.22,
                child: OutlinedActionButton(
                  onPressed: () => Get.toNamed(
                    RoutesConstants.addPartScreen,
                    arguments: <String, dynamic>{'item': item},
                  ),
                  text: 'Edit',
                  height: screenHeight * 0.045,
                  borderRadius: 24,
                  icon: const Icon(Icons.edit_outlined),
                ),
              ),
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
              color: ColorConstants.greyF5,
              borderRadius: BorderRadius.circular(50),
            ),
            child: Text(
              status,
              style: TextStyle(
                fontSize: 11,
                color: ColorConstants.grey888,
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
      color: ColorConstants.grey888,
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
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (!isLast)
                Divider(height: 1, thickness: 1, color: ColorConstants.greyF5),
            ],
          );
        }).toList(),
      ),
    );
  }
}
