import 'package:flutter/foundation.dart';
import 'package:meitu_clone/core/constants/app_strings.dart';

/// พรีเซ็ตบิวตี้สำเร็จรูปสไตล์ Meitu
@immutable
class BeautyPreset {
  const BeautyPreset({
    required this.name,
    required this.skinSmooth,
    required this.rosyGlow,
    required this.brightness,
  });

  final String name;
  final double skinSmooth;
  final double rosyGlow;
  final double brightness;

  static const List<BeautyPreset> presets = [
    BeautyPreset(
      name: AppStrings.beautyNatural,
      skinSmooth: 0.35,
      rosyGlow: 0.20,
      brightness: 0.04,
    ),
    BeautyPreset(
      name: AppStrings.beautySweet,
      skinSmooth: 0.55,
      rosyGlow: 0.45,
      brightness: 0.08,
    ),
    BeautyPreset(
      name: AppStrings.beautyAura,
      skinSmooth: 0.70,
      rosyGlow: 0.35,
      brightness: 0.12,
    ),
  ];
}
