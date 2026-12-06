import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meitu_clone/core/constants/app_strings.dart';
import 'package:meitu_clone/core/theme/app_theme.dart';
import 'package:meitu_clone/features/editor/domain/filter_preset.dart';
import 'package:meitu_clone/features/editor/presentation/providers/editor_controller.dart';

/// แถบเลือกฟิลเตอร์สไตล์ Meitu พร้อม Slider ปรับความเข้ม
class FilterStrip extends ConsumerWidget {
  const FilterStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final editState = ref.watch(
      editorControllerProvider.select((s) => s.editState),
    );
    final controller = ref.read(editorControllerProvider.notifier);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (editState.filterId != 0) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  AppStrings.filterIntensity,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  '${(editState.filterIntensity * 100).round()}%',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryPinkDark,
                  ),
                ),
              ],
            ),
          ),
          Slider(
            value: editState.filterIntensity,
            min: 0.0,
            max: 1.0,
            onChangeStart: (_) => controller.beginInteractiveChange(),
            onChanged: (val) => controller.previewEdit(
              (c) => c.copyWith(filterIntensity: val),
            ),
            onChangeEnd: (_) => controller.commitInteractiveChange(),
          ),
        ],
        SizedBox(
          height: 82,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: FilterPreset.presets.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final preset = FilterPreset.presets[index];
              final isSelected = editState.filterId == preset.id;

              return GestureDetector(
                onTap: () => controller.applyInstantEdit(
                  (c) => c.copyWith(filterId: preset.id),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: preset.swatchColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primaryPink
                              : AppColors.softPinkBorder,
                          width: isSelected ? 2.5 : 1,
                        ),
                      ),
                      child: isSelected
                          ? const Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                              size: 22,
                            )
                          : null,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      preset.name,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected
                            ? AppColors.primaryPinkDark
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
