import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:meitu_clone/core/shader/shader_service.dart';
import 'package:meitu_clone/features/editor/data/media_repository.dart';
import 'package:meitu_clone/features/editor/domain/edit_state.dart';

enum EditorTab { adjust, filter, beauty, crop, stickerText, aiTools }

@immutable
class EditorSessionState {
  const EditorSessionState({
    this.sourceImage,
    this.editState = EditState.initial,
    this.undoStack = const [],
    this.redoStack = const [],
    this.activeTab = EditorTab.beauty,
    this.isComparingOriginal = false,
    this.isSaving = false,
    this.isLoadingImage = false,
  });

  final ui.Image? sourceImage;
  final EditState editState;
  final List<EditState> undoStack;
  final List<EditState> redoStack;
  final EditorTab activeTab;
  final bool isComparingOriginal;
  final bool isSaving;
  final bool isLoadingImage;

  bool get hasImage => sourceImage != null;
  bool get canUndo => undoStack.isNotEmpty;
  bool get canRedo => redoStack.isNotEmpty;

  EditorSessionState copyWith({
    ui.Image? sourceImage,
    bool clearImage = false,
    EditState? editState,
    List<EditState>? undoStack,
    List<EditState>? redoStack,
    EditorTab? activeTab,
    bool? isComparingOriginal,
    bool? isSaving,
    bool? isLoadingImage,
  }) {
    return EditorSessionState(
      sourceImage: clearImage ? null : (sourceImage ?? this.sourceImage),
      editState: editState ?? this.editState,
      undoStack: undoStack ?? this.undoStack,
      redoStack: redoStack ?? this.redoStack,
      activeTab: activeTab ?? this.activeTab,
      isComparingOriginal: isComparingOriginal ?? this.isComparingOriginal,
      isSaving: isSaving ?? this.isSaving,
      isLoadingImage: isLoadingImage ?? this.isLoadingImage,
    );
  }
}

final shaderServiceProvider = Provider<ShaderService>((ref) => ShaderService());

final mediaRepositoryProvider = Provider<MediaRepository>(
  (ref) => MediaRepository(),
);

final editorControllerProvider =
    NotifierProvider<EditorController, EditorSessionState>(
  EditorController.new,
);

/// ตัวควบคุมสถานะหลักของหน้าแต่งรูป (Riverpod Notifier)
class EditorController extends Notifier<EditorSessionState> {
  static const int _maxHistoryLength = 30;
  EditState? _dragStartSnapshot;

  @override
  EditorSessionState build() => const EditorSessionState();

  void selectTab(EditorTab tab) {
    state = state.copyWith(activeTab: tab);
  }

  void setComparingOriginal(bool comparing) {
    if (state.isComparingOriginal == comparing) return;
    state = state.copyWith(isComparingOriginal: comparing);
  }

  /// เก็บ Snapshot ก่อนเริ่มลาก Slider เพื่อบันทึก Undo 1 ครั้งเมื่อปล่อยนิ้ว
  void beginInteractiveChange() {
    _dragStartSnapshot ??= state.editState;
  }

  /// อัปเดตค่าแบบเรียลไทม์ระหว่างลาก Slider โดยไม่ดัน Undo Stack ทุกเฟรม
  void previewEdit(EditState Function(EditState current) updater) {
    final next = updater(state.editState);
    if (next == state.editState) return;
    state = state.copyWith(editState: next);
  }

  /// บันทึกจุด Undo เมื่อปล่อยนิ้วจาก Slider
  void commitInteractiveChange() {
    final snapshot = _dragStartSnapshot;
    _dragStartSnapshot = null;
    if (snapshot == null || snapshot == state.editState) return;

    final nextUndo = [...state.undoStack, snapshot];
    if (nextUndo.length > _maxHistoryLength) {
      nextUndo.removeAt(0);
    }
    state = state.copyWith(
      undoStack: nextUndo,
      redoStack: const [],
    );
  }

  /// เปลี่ยนค่าแบบคลิกเดียว (เช่น เลือกฟิลเตอร์ หรือพรีเซ็ตบิวตี้) พร้อมบันทึก Undo ทันที
  void applyInstantEdit(EditState Function(EditState current) updater) {
    final previous = state.editState;
    final next = updater(previous);
    if (next == previous) return;

    final nextUndo = [...state.undoStack, previous];
    if (nextUndo.length > _maxHistoryLength) {
      nextUndo.removeAt(0);
    }
    state = state.copyWith(
      editState: next,
      undoStack: nextUndo,
      redoStack: const [],
    );
  }

  void undo() {
    if (!state.canUndo) return;
    final nextUndo = [...state.undoStack];
    final previous = nextUndo.removeLast();
    final nextRedo = [...state.redoStack, state.editState];
    state = state.copyWith(
      editState: previous,
      undoStack: nextUndo,
      redoStack: nextRedo,
    );
  }

  void redo() {
    if (!state.canRedo) return;
    final nextRedo = [...state.redoStack];
    final restored = nextRedo.removeLast();
    final nextUndo = [...state.undoStack, state.editState];
    state = state.copyWith(
      editState: restored,
      undoStack: nextUndo,
      redoStack: nextRedo,
    );
  }

  void resetAll() {
    if (!state.editState.isModified) return;
    applyInstantEdit((_) => EditState.initial);
  }

  /// เคลียร์รูปและประวัติการแก้ไขเมื่อย้อนกลับไปหน้า Home
  void clearSession() {
    state.sourceImage?.dispose();
    _dragStartSnapshot = null;
    state = const EditorSessionState();
  }

  Future<bool> pickImage(ImageSource source) async {
    state = state.copyWith(isLoadingImage: true);
    try {
      final repo = ref.read(mediaRepositoryProvider);
      final picked = await repo.pickImage(source);
      if (picked == null) {
        state = state.copyWith(isLoadingImage: false);
        return false;
      }

      state.sourceImage?.dispose();
      state = EditorSessionState(
        sourceImage: picked,
        activeTab: state.activeTab,
      );
      return true;
    } catch (_) {
      state = state.copyWith(isLoadingImage: false);
      rethrow;
    }
  }

  Future<void> exportAndSaveImage() async {
    final image = state.sourceImage;
    if (image == null || state.isSaving) return;

    state = state.copyWith(isSaving: true);
    try {
      final shaderService = ref.read(shaderServiceProvider);
      final repo = ref.read(mediaRepositoryProvider);
      final bytes = await shaderService.renderFullResolutionPng(
        sourceImage: image,
        editState: state.editState,
      );
      await repo.saveImageBytes(bytes);
    } finally {
      state = state.copyWith(isSaving: false);
    }
  }
}
