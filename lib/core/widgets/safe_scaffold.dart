import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:meitu_clone/core/theme/app_theme.dart';

/// Scaffold ที่จัดการ SafeArea และระยะขอบสำหรับ iPhone (Dynamic Island / มุมโค้ง / Home Indicator)
class SafeScaffold extends StatelessWidget {
  const SafeScaffold({
    super.key,
    required this.body,
    this.topBar,
    this.bottomSheet,
    this.backgroundColor = AppColors.background,
  });

  final Widget? topBar;
  final Widget body;
  final Widget? bottomSheet;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: AppColors.surface,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: backgroundColor,
        body: SafeArea(
          top: true,
          bottom: true,
          minimum: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            children: [
              if (topBar != null) topBar!,
              Expanded(child: body),
              if (bottomSheet != null) bottomSheet!,
            ],
          ),
        ),
      ),
    );
  }
}
