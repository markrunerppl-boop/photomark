import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meitu_clone/core/constants/app_strings.dart';
import 'package:meitu_clone/core/theme/app_theme.dart';
import 'package:meitu_clone/features/ai_tools/domain/ai_tool_item.dart';
import 'package:meitu_clone/features/editor/presentation/providers/editor_controller.dart';

/// แผงเครื่องมือ AI แต่งภาพที่ออกแบบให้รองรับ Cross-platform (iOS & Android)
class AiToolsPanel extends ConsumerWidget {
  const AiToolsPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(editorControllerProvider.notifier);

    return SizedBox(
      height: 108,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: AiToolItem.items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final item = AiToolItem.items[index];
          return InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () {
              if (!item.isReady) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text(AppStrings.aiComingSoon)),
                );
                return;
              }

              switch (item.type) {
                case AiToolType.autoEnhance:
                  controller.applyInstantEdit(
                    (c) => c.copyWith(
                      brightness: 0.06,
                      contrast: 1.12,
                      saturation: 1.10,
                    ),
                  );
                case AiToolType.studioPortrait:
                  controller.applyInstantEdit(
                    (c) => c.copyWith(
                      skinSmooth: 0.52,
                      rosyGlow: 0.30,
                      brightness: 0.08,
                      contrast: 1.05,
                      filterId: 1,
                      filterIntensity: 0.45,
                    ),
                  );
                case AiToolType.removeBackground:
                  break;
              }

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text(AppStrings.aiApplied)),
              );
            },
            child: Container(
              width: 170,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.softPink,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.softPinkBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Icon(
                        item.icon,
                        size: 20,
                        color: AppColors.primaryPinkDark,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      height: 1.3,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
