import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:meitu_clone/features/editor/domain/edit_state.dart';

/// บริการจัดการ GLSL Fragment Shader และการ Export ภาพความละเอียดเต็ม
class ShaderService {
  static const String editorShaderAsset = 'shaders/meitu_editor.frag';

  ui.FragmentProgram? _program;

  Future<ui.FragmentProgram> loadProgram() async {
    return _program ??= await ui.FragmentProgram.fromAsset(editorShaderAsset);
  }

  /// ผูกค่า Uniforms ทั้งหมดจาก [EditState] เข้ากับ [ui.FragmentShader]
  void configureShader({
    required ui.FragmentShader shader,
    required ui.Image image,
    required Size targetSize,
    required EditState editState,
    required bool compareOriginal,
  }) {
    shader
      ..setFloat(0, targetSize.width)
      ..setFloat(1, targetSize.height)
      ..setFloat(2, editState.brightness)
      ..setFloat(3, editState.contrast)
      ..setFloat(4, editState.saturation)
      ..setFloat(5, editState.warmth)
      ..setFloat(6, editState.skinSmooth)
      ..setFloat(7, editState.rosyGlow)
      ..setFloat(8, editState.vignette)
      ..setFloat(9, editState.filterId.toDouble())
      ..setFloat(10, editState.filterIntensity)
      ..setFloat(11, compareOriginal ? 1.0 : 0.0)
      ..setImageSampler(0, image);
  }

  /// เรนเดอร์ภาพความละเอียดเต็มผ่าน Fragment Shader เป็น PNG bytes สำหรับบันทึกด้วย `gal`
  Future<Uint8List> renderFullResolutionPng({
    required ui.Image sourceImage,
    required EditState editState,
  }) async {
    final program = await loadProgram();
    final shader = program.fragmentShader();
    final width = sourceImage.width;
    final height = sourceImage.height;
    final targetSize = Size(width.toDouble(), height.toDouble());

    configureShader(
      shader: shader,
      image: sourceImage,
      targetSize: targetSize,
      editState: editState,
      compareOriginal: false,
    );

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, targetSize.width, targetSize.height));
    final paint = Paint()..shader = shader;
    canvas.drawRect(Offset.zero & targetSize, paint);

    final picture = recorder.endRecording();
    final renderedImage = await picture.toImage(width, height);
    try {
      final byteData = await renderedImage.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw StateError('ไม่สามารถแปลงภาพที่เรนเดอร์เป็น PNG ได้');
      }
      return byteData.buffer.asUint8List();
    } finally {
      renderedImage.dispose();
      picture.dispose();
      shader.dispose();
    }
  }
}
