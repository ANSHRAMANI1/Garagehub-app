import 'package:flutter/material.dart';
import 'package:garage_hub/UI/common_widgets/PhoneField/phone_number.dart'
    as legacy_phone;
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';
import 'package:intl_phone_field/intl_phone_field.dart';

class CommonPhoneField extends StatefulWidget {
  const CommonPhoneField({
    super.key,
    required this.controller,
    required this.hintText,
    this.focusNode,
    this.onChanged,
    this.height,
    this.fontSize,
    this.hintFontSize,
    this.contentPadding,
    this.readOnly = false,
    this.enabled = true,
  });

  final TextEditingController controller;
  final String hintText;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final double? height;
  final double? fontSize;
  final double? hintFontSize;
  final EdgeInsetsGeometry? contentPadding;
  final bool readOnly;
  final bool enabled;

  @override
  State<CommonPhoneField> createState() => _CommonPhoneFieldState();
}

class _CommonPhoneFieldState extends State<CommonPhoneField> {
  late final TextEditingController _localController;
  bool _syncingFromPackage = false;
  String _initialCountryCode = 'IN';

  @override
  void initState() {
    super.initState();
    _localController = TextEditingController();
    _syncFromExternal(widget.controller.text);
    widget.controller.addListener(_handleExternalChange);
  }

  @override
  void didUpdateWidget(CommonPhoneField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleExternalChange);
      widget.controller.addListener(_handleExternalChange);
    }
    if (oldWidget.controller.text != widget.controller.text) {
      _syncFromExternal(widget.controller.text);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleExternalChange);
    _localController.dispose();
    super.dispose();
  }

  void _handleExternalChange() {
    if (_syncingFromPackage) {
      return;
    }
    _syncFromExternal(widget.controller.text);
  }

  void _syncFromExternal(String value) {
    final String normalized = value.trim();
    try {
      final legacy_phone.PhoneNumber parsed =
          legacy_phone.PhoneNumber.fromCompleteNumber(
        completeNumber: normalized,
      );
      if (parsed.countryISOCode.isNotEmpty) {
        _initialCountryCode = parsed.countryISOCode;
      }
      _localController.value = TextEditingValue(
        text: parsed.number,
        selection: TextSelection.collapsed(offset: parsed.number.length),
      );
    } catch (_) {
      _localController.value = TextEditingValue(
        text: normalized,
        selection: TextSelection.collapsed(offset: normalized.length),
      );
    }
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool hasValue = widget.controller.text.trim().isNotEmpty;
    final double resolvedHeight = widget.height ?? screenHeight * 0.065;
    final double resolvedFontSize = widget.fontSize ?? 14.5;
    final double resolvedHintFontSize =
        widget.hintFontSize ?? resolvedFontSize;
    final double countryFontSize =
        resolvedFontSize > 13 ? resolvedFontSize - 1.5 : resolvedFontSize;
    final EdgeInsetsGeometry resolvedPadding = widget.contentPadding ??
        EdgeInsets.symmetric(
          horizontal: screenWidth * 0.025,
          vertical: screenHeight * 0.018,
        );

    return SizedBox(
      height: resolvedHeight,
      child: IntlPhoneField(
        key: ValueKey<String>('$_initialCountryCode|${widget.controller.text.trim()}'),
        controller: _localController,
        focusNode: widget.focusNode,
        initialCountryCode: _initialCountryCode,
        disableAutoFillHints: true,
        enabled: widget.enabled,
        readOnly: widget.readOnly,
        flagsButtonPadding: EdgeInsets.only(
          left: screenWidth * 0.012,
          right: screenWidth * 0.004,
        ),
        flagsButtonMargin: EdgeInsets.zero,
        dropdownIcon: Icon(
          Icons.arrow_drop_down,
          size: screenHeight * 0.022,
          color: ColorConstants.grey888,
        ),
        style: TextStyle(
          fontSize: resolvedFontSize,
          color: ColorConstants.black,
          fontFamily: FontConstant.archivoRegular,
        ),
        dropdownTextStyle: TextStyle(
          fontSize: countryFontSize,
          color: ColorConstants.black,
          fontFamily: FontConstant.archivoRegular,
        ),
        decoration: InputDecoration(
          hintText: hasValue ? '' : widget.hintText,
          hintStyle: TextStyle(
            fontSize: resolvedHintFontSize,
            color: ColorConstants.greyBB,
            fontFamily: FontConstant.archivoRegular,
            fontWeight: FontWeight.w400,
          ),
          filled: true,
          fillColor: ColorConstants.white,
          contentPadding: resolvedPadding,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: ColorConstants.primaryBtnBorderColor,
              width: 1,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: ColorConstants.primaryBtnBorderColor,
              width: 1,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: ColorConstants.textFieldSelectedBorderColor,
              width: 1.2,
            ),
          ),
        ),
        onChanged: (phone) {
          _syncingFromPackage = true;
          widget.controller.text = phone.completeNumber;
          widget.controller.selection = TextSelection.collapsed(
            offset: widget.controller.text.length,
          );
          _syncingFromPackage = false;
          widget.onChanged?.call(phone.completeNumber);
        },
      ),
    );
  }
}
