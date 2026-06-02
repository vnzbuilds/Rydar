import 'package:flutter/material.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_strings.dart';
import 'package:rydar/core/constants/app_text_styles.dart';

class RydarTopBar extends StatelessWidget implements PreferredSizeWidget {
  const RydarTopBar({
    super.key,
    this.title = AppStrings.appName,
    this.showBack = true,
    this.onBack,
    this.trailing,
    this.centerTitle = true,
    this.backgroundColor,
  });

  final String title;
  final bool showBack;
  final VoidCallback? onBack;
  final Widget? trailing;
  final bool centerTitle;
  final Color? backgroundColor;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Container(
        color: backgroundColor ?? AppColors.background,
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
        child: Row(
          children: [
            SizedBox(
              width: 32,
              child: showBack
                  ? IconButton(
                      onPressed: onBack ?? () => Navigator.maybePop(context),
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Color(0xFFF0E1A8),
                        size: 20,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    )
                  : null,
            ),
            Expanded(
              child: Text(
                title,
                textAlign: centerTitle ? TextAlign.center : TextAlign.start,
                style: AppTextStyles.textTheme.headlineMedium?.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            SizedBox(
              width: 32,
              child: trailing ??
                  (showBack
                      ? const Icon(
                          Icons.more_vert,
                          color: Color(0xFFF0E1A8),
                          size: 20,
                        )
                      : null),
            ),
          ],
        ),
      ),
    );
  }
}
