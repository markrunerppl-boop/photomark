import 'package:material_ui/material_ui.dart';
import 'package:meitu_clone/core/constants/app_strings.dart';

/// ข้อมูลพรีเซ็ตฟิลเตอร์ที่แมปตรงกับ `uFilterId` ใน `shaders/meitu_editor.frag`
@immutable
class FilterPreset {
  const FilterPreset({
    required this.id,
    required this.name,
    required this.swatchColor,
  });

  final int id;
  final String name;
  final Color swatchColor;

  static const List<FilterPreset> presets = [
    FilterPreset(
      id: 0,
      name: AppStrings.filterOriginal,
      swatchColor: Color(0xFFF3EBF0),
    ),
    FilterPreset(
      id: 1,
      name: AppStrings.filterSakura,
      swatchColor: Color(0xFFFFB7CE),
    ),
    FilterPreset(
      id: 2,
      name: AppStrings.filterPeach,
      swatchColor: Color(0xFFFFCBA4),
    ),
    FilterPreset(
      id: 3,
      name: AppStrings.filterCream,
      swatchColor: Color(0xFFF5E1C8),
    ),
    FilterPreset(
      id: 4,
      name: AppStrings.filterMint,
      swatchColor: Color(0xFFC5ECE4),
    ),
    FilterPreset(
      id: 5,
      name: AppStrings.filterMono,
      swatchColor: Color(0xFFC9C4C8),
    ),
  ];
}
