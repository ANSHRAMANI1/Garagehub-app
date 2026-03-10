import 'dart:math';
import 'package:flutter/material.dart';

class SliderButton extends StatefulWidget {
  final double height;
  final bool enabled;
  final String? text;
  final VoidCallback onSlided;

  const SliderButton({
    Key? key,
    this.height = 50.0,
    this.enabled = true,
    this.text,
    required this.onSlided,
  }) : super(key: key);

  @override
  _SliderButtonState createState() => _SliderButtonState();
}

class _SliderButtonState extends State<SliderButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  double _sliderRelativePosition = 0.0;
  double _startedDraggingAtX = 0.0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _animationController.addListener(() {
      setState(() {
        _sliderRelativePosition = _animationController.value;
      });
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void reset() {
    _animationController.reverse(from: _sliderRelativePosition);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.all(_radius),
        border: _border,
      ),
      child: LayoutBuilder(
        builder: (_, BoxConstraints constraints) {
          final sliderRadius = widget.height / 2;
          final sliderMaxX = constraints.maxWidth - 2 * sliderRadius;
          final sliderPosX = sliderMaxX * _sliderRelativePosition;
          return Stack(
            children: [
              _buildBackground(
                  width: constraints.maxWidth,
                  backgroundSplitX: sliderPosX + sliderRadius),
              _buildText(),
              _buildSlider(
                  sliderMaxX: sliderMaxX, sliderPositionX: sliderPosX),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBackground(
      {required double width, required double backgroundSplitX}) {
    return Row(
      children: [
        Container(
          height: widget.height,
          width: backgroundSplitX,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
                topLeft: _radius, bottomLeft: _radius),
            color: widget.enabled
                ? Theme.of(context).primaryColor
                : Theme.of(context).disabledColor,
          ),
        ),
        Container(
          height: widget.height,
          width: width - backgroundSplitX,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
                topRight: _radius, bottomRight: _radius),
            color: widget.enabled
                ? Theme.of(context).primaryColorLight
                : Theme.of(context).disabledColor,
          ),
        ),
      ],
    );
  }

  Widget _buildText() {
    if (widget.text == null) {
      return const SizedBox();
    }
    return SizedBox(
      height: widget.height,
      child: Center(
        child: Text(
          widget.text!,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
  }

  Widget _buildSlider(
      {required double sliderMaxX, required double sliderPositionX}) {
    return Positioned(
      left: sliderPositionX,
      child: GestureDetector(
        onHorizontalDragStart: (start) {
          if (!widget.enabled) {
            return;
          }
          _startedDraggingAtX = sliderPositionX;
          _animationController.stop();
        },
        onHorizontalDragUpdate: (update) {
          if (!widget.enabled) {
            return;
          }
          final newSliderPositionX =
              _startedDraggingAtX + update.localPosition.dx;
          final newSliderRelativePosition = newSliderPositionX / sliderMaxX;
          setState(() {
            _sliderRelativePosition =
                max(0, min(1, newSliderRelativePosition));
          });
        },
        onHorizontalDragEnd: (end) {
          if (!widget.enabled) {
            return;
          }
          if (_sliderRelativePosition == 1.0) {
            widget.onSlided();
            reset();
          } else {
            reset();
          }
        },
        child: Container(
          height: widget.height,
          width: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.all(_radius),
            color: widget.enabled
                ? Theme.of(context).primaryColorDark
                : Theme.of(context).disabledColor,
            border: _border,
          ),
          child: const Icon(Icons.arrow_forward, color: Colors.white),
        ),
      ),
    );
  }

  Radius get _radius => Radius.circular(widget.height);
  Border get _border =>
      Border.all(color: Theme.of(context).shadowColor.withOpacity(0.1));
}
