import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Keeps page titles and actions readable on compact screens.
class ResponsivePageHeader extends StatelessWidget {
  const ResponsivePageHeader({
    required this.title,
    required this.subtitle,
    this.action,
    super.key,
  });

  final String title;
  final String subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final titleBlock = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: ink,
              fontSize: constraints.maxWidth < 420 ? 21 : 25,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          Text(subtitle, style: const TextStyle(color: muted, fontSize: 13)),
        ],
      );

      if (action == null) return titleBlock;
      if (constraints.maxWidth < 560) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [titleBlock, const SizedBox(height: 10), action!],
        );
      }
      return Row(
        children: [
          Expanded(child: titleBlock),
          const SizedBox(width: 12),
          action!,
        ],
      );
    },
  );
}
