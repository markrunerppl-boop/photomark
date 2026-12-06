import 'package:material_ui/material_ui.dart';
import 'package:meitu_clone/core/constants/app_strings.dart';

enum AiToolType { autoEnhance, studioPortrait, removeBackground }

/// รายการเครื่องมือ AI แต่งภาพ (ออกแบบให้รองรับ Cross-platform iOS & Android)
@immutable
class AiToolItem {
  const AiToolItem({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.isReady = true,
  });

  final AiToolType type;
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isReady;

  static const List<AiToolItem> items = [
    AiToolItem(
      type: AiToolType.autoEnhance,
      title: AppStrings.aiEnhance,
      subtitle: AppStrings.aiEnhanceDesc,
      icon: Icons.auto_awesome_rounded,
    ),
    AiToolItem(
      type: AiToolType.studioPortrait,
      title: AppStrings.aiPortrait,
      subtitle: AppStrings.aiPortraitDesc,
      icon: Icons.face_retouching_natural_rounded,
    ),
    AiToolItem(
      type: AiToolType.removeBackground,
      title: AppStrings.aiRemoveBg,
      subtitle: AppStrings.aiRemoveBgDesc,
      icon: Icons.content_cut_rounded,
      isReady: false,
    ),
  ];
}
