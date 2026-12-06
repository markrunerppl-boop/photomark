import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meitu_clone/core/shader/shader_service.dart';
import 'package:meitu_clone/features/editor/domain/edit_state.dart';
import 'package:meitu_clone/features/editor/presentation/providers/editor_controller.dart';

/// แคนวาสแสดงผลภาพแบบเรียลไทม์ผ่าน Flutter GLSL Fragment Shader
class ShaderPreviewCanvas extends ConsumerStatefulWidget {
  const ShaderPreviewCanvas({
    super.key,
    required this.image,
    required this.editState,
    required this.compareOriginal,
  });

  final ui.Image image;
  final EditState editState;
  final bool compareOriginal;

  @override
  ConsumerState<ShaderPreviewCanvas> createState() => _ShaderPreviewCanvasState();
}

class _ShaderPreviewCanvasState extends ConsumerState<ShaderPreviewCanvas> {
  ui.FragmentShader? _shader;

  @override
  void initState() {
    super.initState();
    _initShader();
  }

  Future<void> _initShader() async {
    final program = await ref.read(shaderServiceProvider).loadProgram();
    if (!mounted) return;
    setState(() {
      _shader = program.fragmentShader();
    });
  }

  @override
  void dispose() {
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shader = _shader;
    if (shader == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final aspectRatio = widget.image.width / widget.image.height;

    return Center(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: AspectRatio(
          aspectRatio: aspectRatio,
          child: CustomPaint(
            painter: _MeituShaderPainter(
              shaderService: ref.read(shaderServiceProvider),
              shader: shader,
              image: widget.image,
              editState: widget.editState,
              compareOriginal: widget.compareOriginal,
            ),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }
}

class _MeituShaderPainter extends CustomPainter {
  const _MeituShaderPainter({
    required this.shaderService,
    required this.shader,
    required this.image,
    required this.editState,
    required this.compareOriginal,
  });

  final ShaderService shaderService;
  final ui.FragmentShader shader;
  final ui.Image image;
  final EditState editState;
  final bool compareOriginal;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    shaderService.configureShader(
      shader: shader,
      image: image,
      targetSize: size,
      editState: editState,
      compareOriginal: compareOriginal,
    );

    final paint = Paint()..shader = shader;
    canvas.drawRect(Offset.zero & size, paint);
  }

  @override
  bool shouldRepaint(covariant _MeituShaderPainter oldDelegate) {
    return oldDelegate.image != image ||
        oldDelegate.editState != editState ||
        oldDelegate.compareOriginal != compareOriginal;
  }
}
