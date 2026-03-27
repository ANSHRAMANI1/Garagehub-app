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
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ColorConstants.greyE0),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: ColorConstants.blackWithAlpha06,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: <Widget>[
          Align(
            alignment: Alignment.topRight,
            child: Container(
              margin: const EdgeInsets.all(10),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: ColorConstants.primaryBtnLightColor,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                item.statusLabel,
                style: TextStyle(
                  fontSize: 11,
                  color: ColorConstants.grey7F,
                  fontFamily: FontConstant.archivoRegular,
                ),
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: item.imageUrl.trim().isNotEmpty
                  ? Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.05,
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
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              screenWidth * 0.03,
              screenHeight * 0.01,
              screenWidth * 0.03,
              screenHeight * 0.01,
            ),
            decoration: const BoxDecoration(
              color: ColorConstants.primaryBtnColor,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(18)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  item.vendorName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: ColorConstants.white,
                    fontFamily: FontConstant.archivoMedium,
                  ),
                ),
                SizedBox(height: screenHeight * 0.003),
                Row(
                  children: <Widget>[
                    const Icon(
                      Icons.subdirectory_arrow_right_rounded,
                      size: 14,
                      color: Color(0xFFD0D0D0),
                    ),
                    Expanded(
                      child: Text(
                        item.category,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: const Color(0xFFD0D0D0),
                          fontFamily: FontConstant.archivoRegular,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBrandFallback(String brandLabel) {
    return Text(
      brandLabel,
      style: TextStyle(
        fontSize: 28,
        fontStyle: FontStyle.italic,
        fontWeight: FontWeight.w700,
        color: ColorConstants.grey8F,
        fontFamily: FontConstant.archivoBold,
      ),
    );
  }
}
