import 'package:flutter/material.dart';

class SizedBox8Width extends StatelessWidget {
  const SizedBox8Width({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 8.0,
    );
  }
}
// ignore: must_be_immutable
class SizedBoxWidth extends StatelessWidget {
   double width = 8;
   SizedBoxWidth({super.key, this.width=8});

  @override
  Widget build(BuildContext context) {
    return  SizedBox(
      width:width,
    );
  }
}
// ignore: must_be_immutable
class SizedBoxHeight extends StatelessWidget {
  double height = 8;
  SizedBoxHeight({super.key, this.height=8});

  @override
  Widget build(BuildContext context) {
    return  SizedBox(
      height:height,
    );
  }
}

class SizedBox16Height extends StatelessWidget {
  const SizedBox16Height({super.key});

  @override
  Widget build(BuildContext context) {
    return  const SizedBox(
      height: 16,
    );
  }
}

class SizedBox16Width extends StatelessWidget {
  const SizedBox16Width({super.key});

  @override
  Widget build(BuildContext context) {
    return  const SizedBox(
      width: 16,
    );
  }
}
