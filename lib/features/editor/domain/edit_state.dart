import 'package:flutter/foundation.dart';

/// สถานะพารามิเตอร์แต่งภาพแบบ Non-destructive ทั้งหมด
@immutable
class EditState {
  const EditState({
    this.brightness = 0.0,
    this.contrast = 1.0,
    this.saturation = 1.0,
    this.warmth = 0.0,
    this.skinSmooth = 0.0,
    this.rosyGlow = 0.0,
    this.vignette = 0.0,
    this.filterId = 0,
    this.filterIntensity = 0.8,
  });

  static const EditState initial = EditState();

  final double brightness;
  final double contrast;
  final double saturation;
  final double warmth;
  final double skinSmooth;
  final double rosyGlow;
  final double vignette;
  final int filterId;
  final double filterIntensity;

  bool get isModified => this != initial;

  EditState copyWith({
    double? brightness,
    double? contrast,
    double? saturation,
    double? warmth,
    double? skinSmooth,
    double? rosyGlow,
    double? vignette,
    int? filterId,
    double? filterIntensity,
  }) {
    return EditState(
      brightness: (brightness ?? this.brightness).clamp(-0.5, 0.5),
      contrast: (contrast ?? this.contrast).clamp(0.5, 1.5),
      saturation: (saturation ?? this.saturation).clamp(0.0, 2.0),
      warmth: (warmth ?? this.warmth).clamp(-0.5, 0.5),
      skinSmooth: (skinSmooth ?? this.skinSmooth).clamp(0.0, 1.0),
      rosyGlow: (rosyGlow ?? this.rosyGlow).clamp(0.0, 1.0),
      vignette: (vignette ?? this.vignette).clamp(0.0, 1.0),
      filterId: filterId ?? this.filterId,
      filterIntensity: (filterIntensity ?? this.filterIntensity).clamp(0.0, 1.0),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is EditState &&
        other.brightness == brightness &&
        other.contrast == contrast &&
        other.saturation == saturation &&
        other.warmth == warmth &&
        other.skinSmooth == skinSmooth &&
        other.rosyGlow == rosyGlow &&
        other.vignette == vignette &&
        other.filterId == filterId &&
        other.filterIntensity == filterIntensity;
  }

  @override
  int get hashCode => Object.hash(
        brightness,
        contrast,
        saturation,
        warmth,
        skinSmooth,
        rosyGlow,
        vignette,
        filterId,
        filterIntensity,
      );
}
