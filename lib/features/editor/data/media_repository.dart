import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:gal/gal.dart';
import 'package:image_picker/image_picker.dart';

/// จัดการการนำเข้ารูปภาพ (`image_picker`) และบันทึกรูปลงเครื่อง (`gal`) รองรับทั้ง iOS และ Android
class MediaRepository {
  MediaRepository({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  /// เลือกรูปจากคลังภาพหรือกล้อง แล้วถอดรหัสเป็น `ui.Image` สำหรับส่งเข้า GLSL Shader
  Future<ui.Image?> pickImage(ImageSource source) async {
    final file = await _picker.pickImage(
      source: source,
      requestFullMetadata: false,
    );
    if (file == null) return null;

    final bytes = await file.readAsBytes();
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    codec.dispose();
    return frame.image;
  }

  /// บันทึกภาพที่ผ่านการเรนเดอร์แล้วลงคลังรูปภาพด้วยแพ็กเกจ `gal`
  Future<void> saveImageBytes(Uint8List pngBytes) async {
    final hasAccess = await Gal.hasAccess(toAlbum: true);
    if (!hasAccess) {
      await Gal.requestAccess(toAlbum: true);
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    await Gal.putImageBytes(
      pngBytes,
      album: 'MeituClone',
      name: 'meitu_clone_$timestamp',
    );
  }
}
