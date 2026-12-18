import 'package:flutter/material.dart';

/// Gives [child] at least [minHeight] of vertical space.
///
/// Pages built from `Column` + `Expanded` squash to nothing on short screens
/// (phones in landscape, large accessibility text). When the available height
/// is below [minHeight], the page becomes scrollable instead.
class MinHeightScroll extends StatelessWidget {
  const MinHeightScroll({
    required this.minHeight,
    required this.child,
    super.key,
  });

  final double minHeight;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxHeight >= minHeight) return child;
      return SingleChildScrollView(
        child: SizedBox(height: minHeight, child: child),
      );
    },
  );
}
