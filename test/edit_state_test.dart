import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meitu_clone/features/editor/domain/edit_state.dart';
import 'package:meitu_clone/features/editor/presentation/providers/editor_controller.dart';

void main() {
  group('EditState', () {
    test('initial state is not modified', () {
      expect(EditState.initial.isModified, isFalse);
      expect(EditState.initial.brightness, 0.0);
      expect(EditState.initial.contrast, 1.0);
      expect(EditState.initial.saturation, 1.0);
    });

    test('copyWith clamps out-of-range values safely', () {
      final clamped = EditState.initial.copyWith(
        brightness: 2.0,
        contrast: 0.1,
        saturation: 5.0,
        skinSmooth: 1.5,
        rosyGlow: -0.5,
      );

      expect(clamped.brightness, 0.5);
      expect(clamped.contrast, 0.5);
      expect(clamped.saturation, 2.0);
      expect(clamped.skinSmooth, 1.0);
      expect(clamped.rosyGlow, 0.0);
      expect(clamped.isModified, isTrue);
    });
  });

  group('EditorController Undo/Redo', () {
    test('supports applyInstantEdit, undo, redo, and resetAll', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final controller = container.read(editorControllerProvider.notifier);

      controller.applyInstantEdit((c) => c.copyWith(skinSmooth: 0.6));
      expect(container.read(editorControllerProvider).editState.skinSmooth, 0.6);
      expect(container.read(editorControllerProvider).canUndo, isTrue);

      controller.undo();
      expect(container.read(editorControllerProvider).editState.skinSmooth, 0.0);
      expect(container.read(editorControllerProvider).canRedo, isTrue);

      controller.redo();
      expect(container.read(editorControllerProvider).editState.skinSmooth, 0.6);

      controller.resetAll();
      expect(container.read(editorControllerProvider).editState, EditState.initial);
    });

    test('supports all 6 EditorTab tools, compare mode, and clearSession', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final controller = container.read(editorControllerProvider.notifier);

      expect(EditorTab.values.length, 6);
      controller.selectTab(EditorTab.crop);
      expect(container.read(editorControllerProvider).activeTab, EditorTab.crop);

      controller.selectTab(EditorTab.stickerText);
      expect(
        container.read(editorControllerProvider).activeTab,
        EditorTab.stickerText,
      );

      controller.setComparingOriginal(true);
      expect(container.read(editorControllerProvider).isComparingOriginal, isTrue);

      controller.applyInstantEdit((c) => c.copyWith(brightness: 0.25));
      controller.clearSession();

      final cleared = container.read(editorControllerProvider);
      expect(cleared.editState, EditState.initial);
      expect(cleared.canUndo, isFalse);
      expect(cleared.canRedo, isFalse);
      expect(cleared.isComparingOriginal, isFalse);
    });
  });
}
