import 'package:flutter/material.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/home_section_inventory_manager/home_inventory_manager_controller.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

class InventoryManagerJobInventoryCard extends StatelessWidget {
  const InventoryManagerJobInventoryCard({
    super.key,
    required this.item,
  });

  final JobBasedInventoryItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: screenHeight * 0.014),
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.045,
        vertical: screenHeight * 0.016,
      ),
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE1D7CF)),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  item.jobCardNumber,
                  style: TextStyle(
                    fontSize: 16,
                    color: ColorConstants.grey8F,
                    fontFamily: FontConstant.archivoMedium,
                  ),
                ),
              ),
              Container(
                width: screenWidth * 0.27,
                padding: const EdgeInsets.symmetric(vertical: 4),
                decoration: BoxDecoration(
                  color: ColorConstants.greyF5,
                  borderRadius: BorderRadius.circular(999),
                ),
                alignment: Alignment.center,
                child: Text(
                  item.priorityLabel,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: ColorConstants.grey7F,
                    fontFamily: FontConstant.archivoMedium,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.012),
          Divider(height: 1, color: const Color(0xFFF0F0F0)),
          SizedBox(height: screenHeight * 0.01),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      item.partNumber,
                      style: TextStyle(
                        fontSize: 14.5,
                        color: ColorConstants.grey7F,
                        fontFamily: FontConstant.archivoMedium,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.004),
                    Row(
                      children: <Widget>[
                        const Icon(
                          Icons.subdirectory_arrow_right_rounded,
                          size: 16,
                          color: ColorConstants.greyBB,
                        ),
                        Expanded(
                          child: Text(
                            item.partName,
                            style: TextStyle(
                              fontSize: 13,
                              color: ColorConstants.greyBB,
                              fontFamily: FontConstant.archivoRegular,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.only(top: screenHeight * 0.018),
                child: Text(
                  'Quantity : ${item.quantity}',
                  style: TextStyle(
                    fontSize: 13,
                    color: ColorConstants.grey8F,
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
}
