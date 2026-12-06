import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meitu_clone/core/constants/app_strings.dart';
import 'package:meitu_clone/core/theme/app_theme.dart';
import 'package:meitu_clone/features/editor/presentation/providers/editor_controller.dart';

enum _AdjustParameter { brightness, contrast, saturation, warmth, vignette }

/// แผงปรับแสงสีพื้นฐานแบบ Non-destructive
class AdjustmentPanel extends ConsumerStatefulWidget {
  const AdjustmentPanel({super.key});

  @override
  ConsumerState<AdjustmentPanel> createState() => _AdjustmentPanelState();
}

class _AdjustmentPanelState extends ConsumerState<AdjustmentPanel> {
  _AdjustParameter _selected = _AdjustParameter.brightness;

  @override
  Widget build(BuildContext context) {
    final editState = ref.watch(
      editorControllerProvider.select((s) => s.editState),
    );
    final controller = ref.read(editorControllerProvider.notifier);

    final (label, value, min, max, displayPercent) = switch (_selected) {
      _AdjustParameter.brightness => (
          AppStrings.brightness,
          editState.brightness,
          -0.5,
          0.5,
          (editState.brightness * 200).round(),
        ),
      _AdjustParameter.contrast => (
          AppStrings.contrast,
          editState.contrast,
          0.5,
          1.5,
          ((editState.contrast - 1.0) * 200).round(),
        ),
      _AdjustParameter.saturation => (
          AppStrings.saturation,
          editState.saturation,
          0.0,
          2.0,
          ((editState.saturation - 1.0) * 100).round(),
        ),
      _AdjustParameter.warmth => (
          AppStrings.warmth,
          editState.warmth,
          -0.5,
          0.5,
          (editState.warmth * 200).round(),
        ),
      _AdjustParameter.vignette => (
          AppStrings.vignette,
          editState.vignette,
          0.0,
          1.0,
          (editState.vignette * 100).round(),
        ),
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '$displayPercent',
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
          value: value.clamp(min, max),
          min: min,
          max: max,
          onChangeStart: (_) => controller.beginInteractiveChange(),
          onChanged: (nextVal) {
            controller.previewEdit((current) {
              return switch (_selected) {
                _AdjustParameter.brightness =>
                  current.copyWith(brightness: nextVal),
                _AdjustParameter.contrast =>
                  current.copyWith(contrast: nextVal),
                _AdjustParameter.saturation =>
                  current.copyWith(saturation: nextVal),
                _AdjustParameter.warmth => current.copyWith(warmth: nextVal),
                _AdjustParameter.vignette =>
                  current.copyWith(vignette: nextVal),
              };
            });
          },
          onChangeEnd: (_) => controller.commitInteractiveChange(),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _buildChip(_AdjustParameter.brightness, AppStrings.brightness, Icons.wb_sunny_outlined),
              _buildChip(_AdjustParameter.contrast, AppStrings.contrast, Icons.contrast_rounded),
              _buildChip(_AdjustParameter.saturation, AppStrings.saturation, Icons.palette_outlined),
              _buildChip(_AdjustParameter.warmth, AppStrings.warmth, Icons.thermostat_outlined),
              _buildChip(_AdjustParameter.vignette, AppStrings.vignette, Icons.vignette_rounded),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChip(_AdjustParameter param, String label, IconData icon) {
    final isSelected = _selected == param;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        selected: isSelected,
        showCheckmark: false,
        avatar: Icon(
          icon,
          size: 16,
          color: isSelected ? Colors.white : AppColors.primaryPinkDark,
        ),
        label: Text(label),
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: isSelected ? Colors.white : AppColors.textPrimary,
        ),
        selectedColor: AppColors.primaryPink,
        backgroundColor: AppColors.softPink,
        side: BorderSide(
          color: isSelected ? AppColors.primaryPink : AppColors.softPinkBorder,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        onSelected: (_) => setState(() => _selected = param),
      ),
    );
  }
}
