import 'package:flutter/material.dart';
import 'package:garage_hub/UI/common_widgets/neho_app_theme.dart';
import 'package:garage_hub/UI/commons/text_widgets/base/custom_base_text_widget.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';

class CustomHeightPicker extends StatefulWidget {
  final int minCm;
  final int maxCm;
  final int step; // step in cm between items
  final int initialCm;
  final ValueChanged<int>? onChanged;
  final double itemExtent;
  final TextStyle? selectedTextStyle;
  final TextStyle? normalTextStyle;

  const CustomHeightPicker({
    super.key,
    this.minCm = 120,
    this.maxCm = 210,
    this.step = 1,
    this.initialCm = 159,
    this.onChanged,
    this.itemExtent = 72.0,
    this.selectedTextStyle,
    this.normalTextStyle,
  });

  @override
  State<CustomHeightPicker> createState() => _HeightPickerState();
}

class _HeightPickerState extends State<CustomHeightPicker> {
  late final List<int> _values;
  late FixedExtentScrollController _controller;
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _values = List<int>.generate(
      ((widget.maxCm - widget.minCm) ~/ widget.step) + 1,
      (i) => widget.minCm + i * widget.step,
    );

    // clamp initial
    int init = widget.initialCm.clamp(widget.minCm, widget.maxCm);
    _selectedIndex = _values.indexOf(init);
    if (_selectedIndex < 0) _selectedIndex = 0;

    _controller = FixedExtentScrollController(initialItem: _selectedIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // convert cm to feet and inches like 5'3"
  String _cmToFeetInches(int cm) {
    final double inchesTotal = cm / 2.54;
    final int feet = inchesTotal ~/ 12;
    final int inches = (inchesTotal - feet * 12).round();
    // adjust if rounding produced 12 inches
    if (inches == 12) {
      return "${feet + 1}'0\"";
    }
    return "$feet'$inches\"";
  }

  @override
  Widget build(BuildContext context) {
    final customColors = Theme.of(context).extension<MyCustomColors>()!;
    return SizedBox(
      height: widget.itemExtent * 5, // show ~3 items vertically
      child: Stack(
        alignment: Alignment.center,
        children: [
          // The wheel
          IgnorePointer(
            child: Container(
              height: widget.itemExtent - 8, // a bit smaller than itemExtent
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: customColors.customTextFieldFilledColor,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          ListWheelScrollView.useDelegate(
            controller: _controller,
            itemExtent: widget.itemExtent,
            physics: const FixedExtentScrollPhysics(),
            onSelectedItemChanged: (index) {
              setState(() {
                _selectedIndex = index;
              });
              widget.onChanged?.call(_values[index]);
            },
            overAndUnderCenterOpacity: 0.6,
            perspective: 0.0025,
            childDelegate: ListWheelChildBuilderDelegate(
              builder: (context, index) {
                if (index < 0 || index >= _values.length) return null;
                final int cm = _values[index];
                final bool isSelected = index == _selectedIndex;

                if (isSelected) {
                  return Center(
                    child: CustomBaseTextWidget(
                      title: "$cm cm (${_cmToFeetInches(cm)})",
                      titleColor: customColors.onBoardTitleColor,
                      fontSize: 24,
                      fontFamily: FontConstant.archivoRegular,
                    ),
                  );
                }
                return Center(
                  child: CustomBaseTextWidget(
                    title: "$cm cm",
                    titleColor: customColors.onBoardDescColor,
                    fontSize: 24,
                    fontFamily: FontConstant.archivoRegular,
                  ),
                );
              },
              childCount: _values.length,
            ),
          ),
        ],
      ),
    );
  }
}
