import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

class ReceptionistRecentCard extends StatelessWidget {
  const ReceptionistRecentCard({
    super.key,
    required this.idText,
    required this.statusText,
    required this.statusTextColor,
    required this.statusBackgroundColor,
    required this.customerName,
    required this.vehicleNumber,
    required this.amountText,
    required this.dateText,
    this.imageUrl,
    this.showStatusBadge = true,
  });

  final String idText;
  final String statusText;
  final Color statusTextColor;
  final Color statusBackgroundColor;
  final String customerName;
  final String vehicleNumber;
  final String amountText;
  final String dateText;
  final String? imageUrl;
  final bool showStatusBadge;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: screenWidth * 0.82,
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.055,
        vertical: screenHeight * 0.02,
      ),
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: ColorConstants.primaryBtnLightColor),
        boxShadow: [
          BoxShadow(
            color: ColorConstants.blackWithAlpha08,
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                idText,
                style: TextStyle(
                  fontSize: 17,
                  color: ColorConstants.black,
                  fontFamily: FontConstant.archivoBold,
                ),
              ),
              if (showStatusBadge)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.04,
                    vertical: screenHeight * 0.0065,
                  ),
                  decoration: BoxDecoration(
                    color: statusBackgroundColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: statusTextColor,
                      fontFamily: FontConstant.archivoMedium,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: screenHeight * 0.013),
          Divider(
            height: 1,
            thickness: 1,
            color: ColorConstants.primaryBtnLightColor,
          ),
          SizedBox(height: screenHeight * 0.013),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: screenHeight * 0.08,
                height: screenHeight * 0.08,
                decoration: BoxDecoration(
                  color: ColorConstants.primaryBtnLightColor,
                  shape: BoxShape.circle,
                ),
                child: (imageUrl != null && imageUrl!.isNotEmpty)
                    ? ClipOval(
                        child: CachedNetworkImage(
                          imageUrl: imageUrl!,
                          fit: BoxFit.cover,
                          width: screenWidth * 0.1,
                          height: screenWidth * 0.1,
                          placeholder: (_, __) => Icon(
                            Icons.person_outline,
                            color: ColorConstants.primaryBtnColor,
                            size: screenWidth * 0.05,
                          ),
                          errorWidget: (_, __, ___) => Icon(
                            Icons.person_outline,
                            color: ColorConstants.primaryBtnColor,
                            size: screenWidth * 0.05,
                          ),
                        ),
                      )
                    : Icon(
                        Icons.person_outline,
                        color: ColorConstants.primaryBtnColor,
                        size: screenWidth * 0.05,
                      ),
              ),
              SizedBox(width: screenWidth * 0.03),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customerName,
                      style: TextStyle(
                        fontSize: 22,
                        color: ColorConstants.black,
                        fontFamily: FontConstant.archivoMedium,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.004),
                    Text(
                      vehicleNumber,
                      style: TextStyle(
                        fontSize: 18,
                        color: ColorConstants.grey888,
                        fontFamily: FontConstant.archivoRegular,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    amountText,
                    style: TextStyle(
                      fontSize: 16.5,
                      color: ColorConstants.black,
                      fontFamily: FontConstant.archivoBold,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.007),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_month_outlined,
                        size: screenHeight * 0.018,
                        color: ColorConstants.primaryBtnColor,
                      ),
                      SizedBox(width: screenWidth * 0.008),
                      Text(
                        dateText,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: ColorConstants.grey888,
                          fontFamily: FontConstant.archivoRegular,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
