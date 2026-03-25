import 'package:flutter/material.dart';
import 'package:garage_hub/UI/common_widgets/common_app_bar.dart';
import 'package:garage_hub/UI/common_widgets/language_selector/common_language_list_panel.dart';
import 'package:garage_hub/UI/common_widgets/primary_action_button.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/models/language_option.dart';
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
      appBar: CommonAppBar(
        title: title,
        onBack: onBack,
        actionItems: trailingIcon == null
            ? const <CommonAppBarAction>[]
            : <CommonAppBarAction>[
                CommonAppBarAction(
                  icon: trailingIcon!,
                  onTap: onTrailingTap ?? () {},
                ),
              ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: <Widget>[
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
