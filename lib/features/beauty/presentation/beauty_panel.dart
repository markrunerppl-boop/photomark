import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meitu_clone/core/constants/app_strings.dart';
import 'package:meitu_clone/core/theme/app_theme.dart';
import 'package:meitu_clone/features/beauty/domain/beauty_preset.dart';
import 'package:meitu_clone/features/editor/presentation/providers/editor_controller.dart';

/// แผงปรับแต่งบิวตี้ (ผิวเนียน, แก้มอมชมพู และพรีเซ็ตบิวตี้)
class BeautyPanel extends ConsumerWidget {
  const BeautyPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final editState = ref.watch(
      editorControllerProvider.select((s) => s.editState),
    );
    final controller = ref.read(editorControllerProvider.notifier);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // พรีเซ็ตบิวตี้แบบคลิกเดียว
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: BeautyPreset.presets.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final preset = BeautyPreset.presets[index];
              return ActionChip(
                avatar: const Icon(
                  Icons.auto_fix_high_rounded,
                  size: 15,
                  color: AppColors.primaryPinkDark,
                ),
                label: Text(preset.name),
                labelStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                backgroundColor: AppColors.softPink,
                side: const BorderSide(color: AppColors.softPinkBorder),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                onPressed: () {
                  controller.applyInstantEdit(
                    (c) => c.copyWith(
                      skinSmooth: preset.skinSmooth,
                      rosyGlow: preset.rosyGlow,
                      brightness: preset.brightness,
                    ),
                  );
                },
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        _BeautySliderRow(
          label: AppStrings.skinSmooth,
          value: editState.skinSmooth,
          onChangeStart: controller.beginInteractiveChange,
          onChanged: (v) =>
              controller.previewEdit((c) => c.copyWith(skinSmooth: v)),
          onChangeEnd: controller.commitInteractiveChange,
        ),
        _BeautySliderRow(
          label: AppStrings.rosyGlow,
          value: editState.rosyGlow,
          onChangeStart: controller.beginInteractiveChange,
          onChanged: (v) =>
              controller.previewEdit((c) => c.copyWith(rosyGlow: v)),
          onChangeEnd: controller.commitInteractiveChange,
        ),
      ],
    );
  }
}

class _BeautySliderRow extends StatelessWidget {
  const _BeautySliderRow({
    required this.label,
    required this.value,
    required this.onChangeStart,
    required this.onChanged,
    required this.onChangeEnd,
  });

  final String label;
  final double value;
  final VoidCallback onChangeStart;
  final ValueChanged<double> onChanged;
  final VoidCallback onChangeEnd;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          SizedBox(
            width: 82,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Expanded(
            child: Slider(
              value: value,
              min: 0.0,
              max: 1.0,
              onChangeStart: (_) => onChangeStart(),
              onChanged: onChanged,
              onChangeEnd: (_) => onChangeEnd(),
            ),
          ),
          SizedBox(
            width: 34,
            child: Text(
              '${(value * 100).round()}',
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryPinkDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
