import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class const AppLogo({super.key, final double size = 120})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/logo.svg',
      key: const ValueKey('app-logo'),
      width: size,
      height: size,
      semanticsLabel: 'Судоку',
    );
  }
}
