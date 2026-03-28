import 'package:flutter/material.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/home_section_inventory_manager/home_inventory_manager_controller.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

class InventoryManagerVendorCard extends StatelessWidget {
  const InventoryManagerVendorCard({
    super.key,
    required this.item,
  });

  final VendorItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: screenWidth * 0.46,
      padding: EdgeInsets.fromLTRB(
        screenWidth * 0.035,
        screenHeight * 0.014,
        screenWidth * 0.035,
        screenHeight * 0.014,
      ),
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ColorConstants.greyE8),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: ColorConstants.blackWithAlpha06,
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            item.vendorName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.5,
              color: ColorConstants.grey7F,
              fontFamily: FontConstant.archivoRegular,
            ),
          ),
          SizedBox(height: screenHeight * 0.006),
          Text(
            item.category,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              color: ColorConstants.grey9B,
              fontFamily: FontConstant.archivoRegular,
            ),
          ),
          SizedBox(height: screenHeight * 0.012),
          Expanded(
            child: Center(
              child: item.imageUrl.trim().isNotEmpty
                  ? Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.02,
                        vertical: screenHeight * 0.004,
                      ),
                      child: Image.network(
                        item.imageUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) =>
                            _buildBrandFallback(item.brandLabel),
                      ),
                    )
                  : _buildBrandFallback(item.brandLabel),
            ),
          ),
          SizedBox(height: screenHeight * 0.01),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  item.brandLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: ColorConstants.black,
                    fontFamily: FontConstant.archivoMedium,
                  ),
                ),
              ),
              SizedBox(width: screenWidth * 0.02),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: ColorConstants.primaryBtnLightColor,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  item.statusLabel,
                  style: TextStyle(
                    fontSize: 9.5,
                    color: ColorConstants.grey7F,
                    fontFamily: FontConstant.archivoRegular,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBrandFallback(String brandLabel) {
    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        Container(
          width: screenWidth * 0.145,
          height: screenHeight * 0.078,
          decoration: BoxDecoration(
            color: ColorConstants.primaryBtnLightColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: ColorConstants.primaryBtnMediumLightColor),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.storefront_rounded,
              size: screenHeight * 0.02,
              color: ColorConstants.primaryBtnColor,
            ),
            SizedBox(height: screenHeight * 0.003),
            SizedBox(
              width: screenWidth * 0.11,
              child: Text(
                brandLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 9.5,
                  color: ColorConstants.primaryBtnColor,
                  fontFamily: FontConstant.archivoMedium,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
