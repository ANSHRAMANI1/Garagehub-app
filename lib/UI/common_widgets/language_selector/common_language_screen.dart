import 'package:flutter/material.dart';
import 'package:garage_hub/UI/common_widgets/common_back_button.dart';
import 'package:garage_hub/UI/common_widgets/language_selector/common_language_header.dart';
import 'package:garage_hub/UI/common_widgets/language_selector/common_language_list_panel.dart';
import 'package:garage_hub/UI/common_widgets/primary_action_button.dart';
import 'package:garage_hub/UI/screens/language_selection_section/language_option.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

class CommonLanguageScreen extends StatelessWidget {
  const CommonLanguageScreen({
    super.key,
    required this.title,
    required this.languages,
    required this.selectedLanguageId,
    required this.searchController,
    required this.onSearchChanged,
    required this.onSelectLanguage,
    required this.buttonText,
    required this.onButtonPressed,
    this.onBack,
    this.trailingIcon,
    this.onTrailingTap,
    this.topSection,
    this.showSearchField = true,
    this.contentPadding,
    this.useMaterialAppBar = false,
    this.listWrappedInSection = true,
    this.topListSpacing = 0,
  });

  final String title;
  final List<LanguageOption> languages;
  final String selectedLanguageId;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onSelectLanguage;
  final String buttonText;
  final VoidCallback onButtonPressed;
  final VoidCallback? onBack;
  final IconData? trailingIcon;
  final VoidCallback? onTrailingTap;
  final Widget? topSection;
  final bool showSearchField;
  final EdgeInsetsGeometry? contentPadding;
  final bool useMaterialAppBar;
  final bool listWrappedInSection;
  final double topListSpacing;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants.backgroundColor,
      appBar: useMaterialAppBar
          ? AppBar(
              backgroundColor: ColorConstants.backgroundColor,
              surfaceTintColor: Colors.transparent,
              elevation: 6,
              shadowColor: Colors.black.withValues(alpha: 0.2),
              leadingWidth: screenWidth * 0.14,
              leading: Padding(
                padding: EdgeInsets.only(left: screenWidth * 0.05),
                child: CommonBackButton(
                  onTap: onBack,
                  size: screenHeight * 0.04,
                  iconSize: 15,
                  backgroundColor: ColorConstants.sectionBgGrey,
                  iconColor: ColorConstants.blackIcon,
                ),
              ),
              titleSpacing: screenWidth * 0.035,
              title: Text(
                title,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: ColorConstants.black,
                  fontFamily: FontConstant.archivoBold,
                ),
              ),
              actions: trailingIcon != null
                  ? <Widget>[
                      Padding(
                        padding: EdgeInsets.only(right: screenWidth * 0.05),
                        child: InkWell(
                          onTap: onTrailingTap,
                          child: Container(
                            height: screenHeight * 0.04,
                            width: screenHeight * 0.04,
                            decoration: BoxDecoration(
                              color: ColorConstants.sectionBgGrey,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Icon(
                                trailingIcon,
                                color: ColorConstants.blackIcon,
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ]
                  : null,
            )
          : null,
      body: SafeArea(
        top: !useMaterialAppBar,
        child: Column(
          children: <Widget>[
            if (!useMaterialAppBar)
              CommonLanguageHeader(
                title: title,
                onBack: onBack,
                trailingIcon: trailingIcon,
                onTrailingTap: onTrailingTap,
              ),
            Expanded(
              child: Padding(
                padding:
                    contentPadding ??
                    EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (topSection != null) topSection!,
                    Expanded(
                      child: CommonLanguageListPanel(
                        languages: languages,
                        selectedLanguageId: selectedLanguageId,
                        searchController: searchController,
                        onSearchChanged: onSearchChanged,
                        onSelectLanguage: onSelectLanguage,
                        showSearchField: showSearchField,
                        wrapInSection: listWrappedInSection,
                        topListSpacing: topListSpacing,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.05,
                vertical: screenHeight * 0.02,
              ),
              child: PrimaryActionButton(
                onPressed: onButtonPressed,
                text: buttonText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
