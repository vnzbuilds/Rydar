import 'package:flutter/material.dart';
import 'package:rydar/core/constants/app_spacing.dart';
import 'package:rydar/core/constants/app_text_styles.dart';

/// Top title row aligned with the home screen RYDAR logo row (36px).
class ShellPageHeader extends StatelessWidget {
  const ShellPageHeader({super.key, required this.title});

  final String title;

  static const double rowHeight = 36;
  static const double topInset = 16;

  static TextStyle titleStyle(BuildContext context) {
    return AppTextStyles.textTheme.titleLarge!.copyWith(
      fontWeight: FontWeight.w900,
      fontSize: 20,
      letterSpacing: -0.3,
    );
  }

  static EdgeInsets scrollPadding({double bottom = AppSpacing.lg}) {
    return EdgeInsets.fromLTRB(
      AppSpacing.marginMobile,
      topInset,
      AppSpacing.marginMobile,
      bottom,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: rowHeight,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(title, style: titleStyle(context)),
      ),
    );
  }
}
