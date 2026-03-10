// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

class MyCustomColors extends ThemeExtension<MyCustomColors> {
  final Color? brandColor;
  final Color? loginUpperBgColor;
  final Color? onBoardTitleColor;
  final Color? onBoardDescColor;
  final Color? onBoardProfileColor;
  final Color? customTextFieldFilledColor;
  final Color? customTextFieldActiveFilledColor;
  final Color? customTextFieldErrorFilledColor;
  final Color? customTextFieldBorderColor;
  final Color? customTextFieldActiveBorderColor;
  final Color? customTextFieldHintTextColor;
  final Color? customTextFieldPrefixIconColor;
  final Color? customTextFieldTextColor;
  final Color? primaryButtonBgColor;
  final Color? primaryButtonTextColor;
  final Color? secondaryButtonBgColor;
  final Color? secondaryButtonTextColor;
  final Color? errorColor;
  final Color? toggleColor;
  final Color? selectionInActiveColor;
  final Color? successColor;
  final Color? blueColor;
  final Color? purpuleColor;
  final Color? lightPurpleColor;
  final Color? mediumPurpleColor;
  final Color? greenColor;
  final Color? redColor;
  final Color? warningColor;
  final Color? yellowColor;

  const MyCustomColors({
    this.brandColor,
    this.loginUpperBgColor,
    this.onBoardTitleColor,
    this.onBoardDescColor,
    this.onBoardProfileColor,
    this.customTextFieldFilledColor,
    this.customTextFieldActiveFilledColor,
    this.customTextFieldErrorFilledColor,
    this.customTextFieldBorderColor,
    this.customTextFieldActiveBorderColor,
    this.customTextFieldHintTextColor,
    this.customTextFieldPrefixIconColor,
    this.customTextFieldTextColor,
    this.primaryButtonBgColor,
    this.primaryButtonTextColor,
    this.secondaryButtonBgColor,
    this.secondaryButtonTextColor,
    this.errorColor,
    this.toggleColor,
    this.selectionInActiveColor,
    this.successColor,
    this.blueColor,
    this.purpuleColor,
    this.lightPurpleColor,
    this.mediumPurpleColor,
    this.greenColor,
    this.redColor,
    this.warningColor,
    this.yellowColor,
  });

  @override
  MyCustomColors copyWith({
    Color? brandColor,
    Color? loginUpperBgColor,
    Color? onBoardTitleColor,
    Color? onBoardDescColor,
    Color? onBoardProfileColor,
    Color? customTextFieldFilledColor,
    Color? customTextFieldActiveFilledColor,
    Color? customTextFieldErrorFilledColor,
    Color? customTextFieldBorderColor,
    Color? customTextFieldActiveBorderColor,
    Color? customTextFieldHintTextColor,
    Color? customTextFieldPrefixIconColor,
    Color? customTextFieldTextColor,
    Color? primaryButtonBgColor,
    Color? primaryButtonTextColor,
    Color? secondaryButtonBgColor,
    Color? secondaryButtonTextColor,
    Color? errorColor,
    Color? toggleColor,
    Color? selectionInActiveColor,
    Color? successColor,
    Color? blueColor,
    Color? purpuleColor,
    Color? lightPurpleColor,
    Color? mediumPurpleColor,
    Color? greenColor,
    Color? redColor,
    Color? warningColor,
    Color? yellowColor,
  }) {
    return MyCustomColors(
      brandColor: brandColor ?? this.brandColor,
      loginUpperBgColor: loginUpperBgColor ?? this.loginUpperBgColor,
      onBoardTitleColor: onBoardTitleColor ?? this.onBoardTitleColor,
      onBoardDescColor: onBoardDescColor ?? this.onBoardDescColor,
      onBoardProfileColor: onBoardProfileColor ?? this.onBoardProfileColor,
      customTextFieldFilledColor:
      customTextFieldFilledColor ?? this.customTextFieldFilledColor,
      customTextFieldActiveFilledColor:
      customTextFieldActiveFilledColor ??
          this.customTextFieldActiveFilledColor,
      customTextFieldErrorFilledColor:
      customTextFieldErrorFilledColor ??
          this.customTextFieldErrorFilledColor,
      customTextFieldBorderColor:
      customTextFieldBorderColor ?? this.customTextFieldBorderColor,
      customTextFieldActiveBorderColor:
      customTextFieldActiveBorderColor ??
          this.customTextFieldActiveBorderColor,
      customTextFieldHintTextColor:
      customTextFieldHintTextColor ?? this.customTextFieldHintTextColor,
      customTextFieldPrefixIconColor:
      customTextFieldPrefixIconColor ?? this.customTextFieldPrefixIconColor,
      customTextFieldTextColor:
      customTextFieldTextColor ?? this.customTextFieldTextColor,
      primaryButtonBgColor: primaryButtonBgColor ?? this.primaryButtonBgColor,
      primaryButtonTextColor:
      primaryButtonTextColor ?? this.primaryButtonTextColor,
      secondaryButtonBgColor:
      secondaryButtonBgColor ?? this.secondaryButtonBgColor,
      secondaryButtonTextColor:
      secondaryButtonTextColor ?? this.secondaryButtonTextColor,
      errorColor: errorColor ?? this.errorColor,
      toggleColor: toggleColor ?? this.toggleColor,
      selectionInActiveColor:
      selectionInActiveColor ?? this.selectionInActiveColor,
      successColor: successColor ?? this.successColor,
      blueColor: blueColor ?? this.blueColor,
      purpuleColor: purpuleColor ?? this.purpuleColor,
      lightPurpleColor: lightPurpleColor ?? this.lightPurpleColor,
      mediumPurpleColor: mediumPurpleColor ?? this.mediumPurpleColor,
      greenColor: greenColor ?? this.greenColor,
      redColor: redColor ?? this.redColor,
      warningColor: warningColor ?? this.warningColor,
      yellowColor: yellowColor ?? this.yellowColor,
    );
  }

  @override
  MyCustomColors lerp(covariant ThemeExtension<MyCustomColors>? other,
      double t,) {
    if (other is! MyCustomColors) return this;
    return MyCustomColors(
      brandColor: Color.lerp(brandColor, other.brandColor, t),
      loginUpperBgColor: Color.lerp(
        loginUpperBgColor,
        other.loginUpperBgColor,
        t,
      ),
      onBoardTitleColor: Color.lerp(
        onBoardTitleColor,
        other.onBoardTitleColor,
        t,
      ),
      onBoardDescColor: Color.lerp(onBoardDescColor, other.onBoardDescColor, t),
      customTextFieldFilledColor: Color.lerp(
        customTextFieldFilledColor,
        other.customTextFieldFilledColor,
        t,
      ),
      customTextFieldActiveFilledColor: Color.lerp(
        customTextFieldActiveFilledColor,
        other.customTextFieldActiveFilledColor,
        t,
      ),
      customTextFieldErrorFilledColor: Color.lerp(
        customTextFieldErrorFilledColor,
        other.customTextFieldErrorFilledColor,
        t,
      ),
      customTextFieldBorderColor: Color.lerp(
        customTextFieldBorderColor,
        other.customTextFieldBorderColor,
        t,
      ),
      customTextFieldActiveBorderColor: Color.lerp(
        customTextFieldActiveBorderColor,
        other.customTextFieldActiveBorderColor,
        t,
      ),
      customTextFieldHintTextColor: Color.lerp(
        customTextFieldHintTextColor,
        other.customTextFieldHintTextColor,
        t,
      ),
      customTextFieldPrefixIconColor: Color.lerp(
        customTextFieldPrefixIconColor,
        other.customTextFieldPrefixIconColor,
        t,
      ),
      customTextFieldTextColor: Color.lerp(
        customTextFieldTextColor,
        other.customTextFieldTextColor,
        t,
      ),
      primaryButtonBgColor: Color.lerp(
        primaryButtonBgColor,
        other.primaryButtonBgColor,
        t,
      ),
      primaryButtonTextColor: Color.lerp(
        primaryButtonTextColor,
        other.primaryButtonTextColor,
        t,
      ),
      secondaryButtonBgColor: Color.lerp(
        secondaryButtonBgColor,
        other.secondaryButtonBgColor,
        t,
      ),
      secondaryButtonTextColor: Color.lerp(
        secondaryButtonTextColor,
        other.secondaryButtonTextColor,
        t,
      ),
      errorColor: Color.lerp(errorColor, other.errorColor, t),
      toggleColor: Color.lerp(toggleColor, other.toggleColor, t),
      selectionInActiveColor: Color.lerp(
        selectionInActiveColor,
        other.selectionInActiveColor,
        t,
      ),
      successColor: Color.lerp(
        successColor,
        other.successColor,
        t,
      ), blueColor: Color.lerp(
      blueColor,
        other.blueColor,
        t,
      ),purpuleColor: Color.lerp(
      purpuleColor,
        other.purpuleColor,
        t,
      ),lightPurpleColor: Color.lerp(
      lightPurpleColor,
        other.lightPurpleColor,
        t,
      ),mediumPurpleColor: Color.lerp(
      mediumPurpleColor,
        other.mediumPurpleColor,
        t,
      ),greenColor: Color.lerp(
      greenColor,
        other.greenColor,
        t,
      ),redColor: Color.lerp(
      redColor,
        other.redColor,
        t,
      ),warningColor: Color.lerp(
      warningColor,
        other.warningColor,
        t,
      ),yellowColor: Color.lerp(
      yellowColor,
        other.yellowColor,
        t,
      ),
    );
  }
}

class NehoAppTheme {
  final ThemeData lightTheme = ThemeData(

    brightness: Brightness.light,
    extensions: <ThemeExtension<dynamic>>[
      MyCustomColors(
        brandColor: Color(0XFFFFFFFF),
        loginUpperBgColor: Color(0XFFFBE6FF),
        onBoardTitleColor: Color(0XFF262626),
        onBoardDescColor: Color(0XFF838383),
        onBoardProfileColor: Color(0XFFEB4CFF),
        customTextFieldFilledColor: Color(0XFFF6F6F5),
        customTextFieldActiveFilledColor: Color(0XFFFEF3FF),
        customTextFieldErrorFilledColor: Color(0XFFFEF2F2),
        customTextFieldBorderColor: Color(0XFFE7E7E6),
        customTextFieldActiveBorderColor: Color(0XFFEB4CFF),
        customTextFieldHintTextColor: Color(0XFF838383),
        customTextFieldPrefixIconColor: Color(0XFF262626),
        customTextFieldTextColor: Color(0XFF262626),
        primaryButtonBgColor: Color(0XFF262626),
        primaryButtonTextColor: Color(0XFFFFFFFF),
        secondaryButtonBgColor: Colors.transparent,
        secondaryButtonTextColor: Color(0XFF262626),
        errorColor: Color(0XFFEF4444),
        toggleColor: Colors.white,
        selectionInActiveColor: Colors.white,
        successColor: Color(0XFF22C55E),
        blueColor: Color(0XFF69A0FF),
        purpuleColor: Color(0XFFEB4CFF),
        lightPurpleColor: Color(0XFFFFFBFF),
        mediumPurpleColor: Color(0XFFFAD5FF),
        greenColor: Color(0XFF22C55E),
        redColor: Color(0XFFEF4444),
        warningColor: Color(0XFFE8B308),
        yellowColor: Color(0XFFFACC15),
      ),
    ],
  );

  final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    extensions: <ThemeExtension<dynamic>>[
      MyCustomColors(
        brandColor: Color(0XFF09090B),
        loginUpperBgColor: Color(0XFF000000),
        onBoardTitleColor: Color(0XFFFFFFFF),
        onBoardDescColor: Color(0XFF838383),
        customTextFieldFilledColor: Colors.white.withValues(alpha: 0.1),
        customTextFieldActiveFilledColor: Colors.white.withValues(alpha: 0.1),
        customTextFieldErrorFilledColor: Color(0XFFFEF2F2),
        customTextFieldBorderColor: Color(0XFF3D3D3D),
        customTextFieldActiveBorderColor: Color(0XFFF9CCFF),
        customTextFieldHintTextColor: Color(0XFF838383),
        customTextFieldPrefixIconColor: Color(0XFFFFFFFF),
        customTextFieldTextColor: Color(0XFFFFFFFF),
        primaryButtonBgColor: Color(0XFFFFFFFF),
        primaryButtonTextColor: Color(0XFF262626),
        secondaryButtonBgColor: Colors.transparent,
        secondaryButtonTextColor: Color(0XFFFFFFFF),
        errorColor: Color(0XFFEF4444),
        toggleColor: Color(0XFF262626),
        selectionInActiveColor: Color(0XFF09090B),
        successColor: Color(0XFF22C55E),
        blueColor: Color(0XFF69A0FF),
        purpuleColor: Color(0XFFEB4CFF),
        lightPurpleColor: Color(0XFFFFFBFF),
        mediumPurpleColor: Color(0XFFFAD5FF),
        greenColor: Color(0XFF22C55E),
        redColor: Color(0XFFEF4444),
        warningColor: Color(0XFFE8B308),
        yellowColor: Color(0XFFFACC15),
      ),
    ],
  );
}
