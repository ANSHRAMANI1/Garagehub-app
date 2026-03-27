import 'package:flutter/material.dart';
import 'package:garage_hub/UI/common_widgets/common_icon_button.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

class CommonAppBarAction {
  const CommonAppBarAction({
    this.icon,
    this.onTap,
    this.child,
    this.iconColor,
    this.backgroundColor,
    this.borderColor,
    this.size,
    this.iconSize,
  }) : assert(icon != null || child != null, 'Provide either icon or child.');

  final IconData? icon;
  final VoidCallback? onTap;
  final Widget? child;
  final Color? iconColor;
  final Color? backgroundColor;
  final Color? borderColor;
  final double? size;
  final double? iconSize;
}

class CommonAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CommonAppBar({
    super.key,
    required this.title,
    this.onBack,
    this.actionItems = const <CommonAppBarAction>[],
    this.backgroundColor,
    this.shadowColor,
    this.elevation = 0,
    this.scrolledUnderElevation,
    this.titleTextStyle,
    this.titleChild,
    this.titleSpacing = 0,
    this.bottomChild,
    this.bottomHeight,
    this.bottomPadding,
    this.leadingPadding,
    this.actionsPadding,
    this.showBackButton = true,
    this.backButtonSize,
    this.backButtonIconSize,
    this.backIcon = Icons.arrow_back_ios_new_rounded,
    this.backButtonBackgroundColor,
    this.backButtonBorderColor,
    this.backButtonIconColor,
    this.leadingChild,
    this.toolbarHeight,
    this.toolbarContentPadding,
  });

  final String title;
  final VoidCallback? onBack;
  final List<CommonAppBarAction> actionItems;
  final Color? backgroundColor;
  final Color? shadowColor;
  final double elevation;
  final double? scrolledUnderElevation;
  final TextStyle? titleTextStyle;
  final Widget? titleChild;
  final double titleSpacing;
  final Widget? bottomChild;
  final double? bottomHeight;
  final EdgeInsetsGeometry? bottomPadding;
  final EdgeInsetsGeometry? leadingPadding;
  final EdgeInsetsGeometry? actionsPadding;
  final bool showBackButton;
  final double? backButtonSize;
  final double? backButtonIconSize;
  final IconData backIcon;
  final Color? backButtonBackgroundColor;
  final Color? backButtonBorderColor;
  final Color? backButtonIconColor;
  final Widget? leadingChild;
  final double? toolbarHeight;
  final EdgeInsetsGeometry? toolbarContentPadding;

  @override
  Size get preferredSize =>
      Size.fromHeight(
        (toolbarHeight ?? (kToolbarHeight + screenHeight * 0.01)) +
            (bottomChild == null ? 0 : (bottomHeight ?? (screenHeight * 0.09))),
      );

  @override
  Widget build(BuildContext context) {
    final Color resolvedBackgroundColor =
        backgroundColor ?? ColorConstants.backgroundColor;
    final double resolvedButtonSize = backButtonSize ?? (screenHeight * 0.058);
    final double resolvedBackIconSize = backButtonIconSize ?? 22;
    final EdgeInsetsGeometry resolvedLeadingPadding =
        leadingPadding ?? EdgeInsets.only(left: screenWidth * 0.035);
    final EdgeInsetsGeometry resolvedActionsPadding =
        actionsPadding ?? EdgeInsets.only(right: screenWidth * 0.035);
    final EdgeInsetsGeometry resolvedToolbarContentPadding =
        toolbarContentPadding ?? EdgeInsets.zero;
    final double titleLeftInset =
        showBackButton ? 0 : screenWidth * 0.035;
    final EdgeInsetsGeometry resolvedBottomPadding = bottomPadding ??
        EdgeInsets.fromLTRB(
          screenWidth * 0.05,
          0,
          screenWidth * 0.05,
          screenHeight * 0.018,
        );
    final Widget resolvedLeadingChild =
        leadingChild ??
        CommonIconButton(
          onTap: onBack,
          size: resolvedButtonSize,
          iconSize: resolvedBackIconSize,
          icon: backIcon,
          backgroundColor: backButtonBackgroundColor ?? ColorConstants.white,
          iconColor: backButtonIconColor ?? ColorConstants.black,
          borderColor: backButtonBorderColor ?? const Color(0xFFDDEAFE),
          borderWidth: 1,
          borderRadius: resolvedButtonSize * 0.32,
        );
    final List<Widget> resolvedActionWidgets = actionItems
        .map(
          (CommonAppBarAction action) => CommonIconButton(
            onTap: action.onTap,
            icon: action.icon,
            size: action.size ?? resolvedButtonSize,
            iconSize: action.iconSize ?? 24,
            backgroundColor: action.backgroundColor ?? ColorConstants.white,
            borderColor:
                action.borderColor ?? ColorConstants.primaryBtnBorderColor,
            iconColor: action.iconColor ?? ColorConstants.black,
            borderRadius: (action.size ?? resolvedButtonSize) * 0.32,
            child: action.child,
          ),
        )
        .toList();
    final double actionSpacing = screenWidth * 0.02;
    final double trailingWidth = actionItems.isEmpty
        ? 0
        : resolvedActionWidgets.fold<double>(
              0,
              (double total, Widget _) => total + resolvedButtonSize,
            ) +
            (actionSpacing * (actionItems.length - 1));

    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: resolvedBackgroundColor,
      surfaceTintColor: Colors.transparent,
      elevation: elevation,
      shadowColor: shadowColor ?? Colors.transparent,
      scrolledUnderElevation: scrolledUnderElevation ?? 0,
      toolbarHeight: toolbarHeight,
      bottom: bottomChild == null
          ? null
          : PreferredSize(
              preferredSize: Size.fromHeight(
                bottomHeight ?? (screenHeight * 0.09),
              ),
              child: Padding(
                padding: resolvedBottomPadding,
                child: bottomChild!,
              ),
            ),
      titleSpacing: titleSpacing,
      title: Padding(
        padding: resolvedToolbarContentPadding.add(
          EdgeInsets.only(left: titleSpacing + titleLeftInset),
        ),
        child: Row(
          children: <Widget>[
            if (showBackButton)
              Padding(
                padding: resolvedLeadingPadding,
                child: SizedBox(
                  width: resolvedButtonSize,
                  child: resolvedLeadingChild,
                ),
              ),
            if (showBackButton) SizedBox(width: screenWidth * 0.03),
            Expanded(
              child: titleChild ??
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: titleTextStyle ??
                        TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: ColorConstants.black,
                          fontFamily: FontConstant.archivoBold,
                        ),
                  ),
            ),
            if (actionItems.isNotEmpty) SizedBox(width: screenWidth * 0.03),
            if (actionItems.isNotEmpty)
              Padding(
                padding: resolvedActionsPadding,
                child: SizedBox(
                  width: trailingWidth,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: <Widget>[
                      for (int i = 0; i < resolvedActionWidgets.length; i++) ...<Widget>[
                        SizedBox(
                          width: resolvedButtonSize,
                          child: resolvedActionWidgets[i],
                        ),
                        if (i < resolvedActionWidgets.length - 1)
                          SizedBox(width: actionSpacing),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
