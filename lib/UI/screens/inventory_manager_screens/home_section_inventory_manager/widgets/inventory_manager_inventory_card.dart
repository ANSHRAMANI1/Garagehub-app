import 'package:flutter/material.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/home_section_inventory_manager/home_inventory_manager_controller.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

class InventoryManagerInventoryCard extends StatelessWidget {
  const InventoryManagerInventoryCard({
    super.key,
    required this.item,
  });

  final InventoryOverviewItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: screenWidth * 0.42,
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
            item.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.5,
              color: ColorConstants.grey7F,
              fontFamily: FontConstant.archivoRegular,
            ),
          ),
          SizedBox(height: screenHeight * 0.01),
          Expanded(
            child: Center(child: _buildIllustration()),
          ),
          SizedBox(height: screenHeight * 0.01),
          Row(
            children: <Widget>[
              Text(
                '${item.units} units',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: ColorConstants.black,
                  fontFamily: FontConstant.archivoMedium,
                ),
              ),
              const Spacer(),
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

  Widget _buildIllustration() {
    if (item.imageUrl.trim().isNotEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.02,
          vertical: screenHeight * 0.004,
        ),
        child: Image.network(
          item.imageUrl,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => _buildPlaceholderIllustration(),
        ),
      );
    }
    return _buildPlaceholderIllustration();
  }

  Widget _buildPlaceholderIllustration() {
    if (item.icon == 'spark') {
      return Transform.rotate(
        angle: 0.45,
        child: Icon(
          Icons.bolt_rounded,
          size: screenHeight * 0.06,
          color: ColorConstants.grey9B,
        ),
      );
    }

    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        Container(
          width: screenWidth * 0.15,
          height: screenHeight * 0.085,
          decoration: BoxDecoration(
            color: const Color(0xFFF3F3F3),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ColorConstants.greyD5),
          ),
        ),
        Icon(
          Icons.oil_barrel_outlined,
          size: screenHeight * 0.048,
          color: ColorConstants.grey8F,
        ),
      ],
    );
  }
}
