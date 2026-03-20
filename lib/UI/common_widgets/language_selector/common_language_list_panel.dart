import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/language_selector/common_language_tile.dart';
import 'package:garage_hub/UI/screens/language_selection_section/language_option.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

class CommonLanguageListPanel extends StatelessWidget {
  const CommonLanguageListPanel({
    super.key,
    required this.languages,
    required this.selectedLanguageId,
    required this.searchController,
    required this.onSearchChanged,
    required this.onSelectLanguage,
    this.showSearchField = true,
    this.wrapInSection = true,
    this.topListSpacing = 0,
  });

  final List<LanguageOption> languages;
  final String selectedLanguageId;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onSelectLanguage;
  final bool showSearchField;
  final bool wrapInSection;
  final double topListSpacing;

  @override
  Widget build(BuildContext context) {
    final Widget content = Column(
      children: <Widget>[
        if (showSearchField)
          Container(
            height: screenHeight * 0.06,
            decoration: BoxDecoration(
              color: ColorConstants.greyF5,
              borderRadius: wrapInSection
                  ? const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    )
                  : BorderRadius.circular(12),
              border: Border(
                bottom: BorderSide(color: ColorConstants.grayBorder),
              ),
            ),
            child: Row(
              children: <Widget>[
                SizedBox(width: screenWidth * 0.03),
                Icon(Icons.search, color: ColorConstants.blackIcon, size: 20),
                SizedBox(width: screenWidth * 0.02),
                Expanded(
                  child: TextField(
                    controller: searchController,
                    onChanged: onSearchChanged,
                    style: TextStyle(
                      color: ColorConstants.black,
                      fontSize: 14,
                      fontFamily: FontConstant.archivoRegular,
                    ),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: AppConstants.searchText.tr,
                      hintStyle: TextStyle(
                        color: ColorConstants.grey888,
                        fontSize: 14,
                        fontFamily: FontConstant.archivoRegular,
                      ),
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                SizedBox(width: screenWidth * 0.03),
              ],
            ),
          ),
        if (showSearchField) SizedBox(height: screenHeight * 0.005),
        Expanded(
          child: ListView.separated(
            padding: EdgeInsets.symmetric(
              horizontal: wrapInSection ? screenWidth * 0.02 : 0,
              vertical: screenHeight * 0.01,
            ).copyWith(top: screenHeight * topListSpacing),
            itemCount: languages.length,
            separatorBuilder: (_, __) => SizedBox(height: screenHeight * 0.01),
            itemBuilder: (BuildContext context, int index) {
              final LanguageOption lang = languages[index];
              return CommonLanguageTile(
                flag: lang.flag,
                name: lang.label,
                isSelected: selectedLanguageId == lang.id,
                onTap: () => onSelectLanguage(lang.id),
              );
            },
          ),
        ),
      ],
    );

    if (!wrapInSection) {
      return content;
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ColorConstants.grayBorder, width: 1.2),
      ),
      child: content,
    );
  }
}
