import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The app name shown in headers: "studyflow by SP".
class BrandName extends StatelessWidget {
  const BrandName({this.fontSize = 18, super.key});

  static const full = 'studyflow by SP';

  final double fontSize;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      text: 'studyflow',
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
        color: ink,
      ),
      children: [
        TextSpan(
          text: ' by SP',
          style: TextStyle(
            fontSize: fontSize * .72,
            fontWeight: FontWeight.w600,
            color: green,
          ),
        ),
      ],
    ),
    semanticsLabel: full,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
  );
}
