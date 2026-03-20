import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SquareSmallButton extends StatelessWidget {
  const SquareSmallButton({super.key, required this.dimension, required this.imagePath, this.onButtonTap, required this.iconColor,  this.backGroundColor,this.paddingDimension = 0.0});

  final double dimension;
  final double paddingDimension;
  final String imagePath;
  final Color iconColor;
  final Color? backGroundColor;
  final GestureTapCallback? onButtonTap;


  @override
  Widget build(BuildContext context) {
   return InkWell(
     onTap: onButtonTap,
     splashColor: Colors.transparent,
     focusColor: Colors.transparent,
     highlightColor: Colors.transparent,
     hoverColor: Colors.transparent,
     child: Container(
       color: backGroundColor ?? Colors.transparent,
       width: dimension,
       height: dimension,
       child: Padding(
         padding: EdgeInsets.symmetric(horizontal: paddingDimension, vertical: paddingDimension),
         child: Center(
           child: SvgPicture.asset(imagePath, colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),),
         ),
       ),
     ),
   );
  }

}