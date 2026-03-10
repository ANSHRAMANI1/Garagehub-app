import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:garage_hub/UI/commons/text_widgets/base/custom_base_text_widget.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';

class CommonNoDataView extends StatelessWidget {
  const CommonNoDataView({
    super.key,
    required this.image,
    required this.title,
    required this.description,
  });

  final String image;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context,constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(
                minHeight: constraints.maxHeight
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: 126,
                      child: SvgPicture.asset(image, height: 126),
                    ),
                    CustomBaseTextWidget(
                      title: title,
                      fontSize: 16,
                      titleColor: ColorConstants.primaryTextColor,
                      fontFamily: FontConstant.archivoSemiBold,
                    ),
                    CustomBaseTextWidget(
                      title: description,
                      fontSize: 14,
                      titleColor: ColorConstants.disabledColor,
                      fontFamily: FontConstant.archivoRegular,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }
    );
  }
}
