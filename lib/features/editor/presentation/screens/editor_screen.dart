import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:meitu_clone/core/constants/app_strings.dart';
import 'package:meitu_clone/core/theme/app_theme.dart';
import 'package:meitu_clone/core/widgets/safe_scaffold.dart';
import 'package:meitu_clone/features/ai_tools/presentation/ai_tools_panel.dart';
import 'package:meitu_clone/features/beauty/presentation/beauty_panel.dart';
import 'package:meitu_clone/features/editor/presentation/providers/editor_controller.dart';
import 'package:meitu_clone/features/editor/presentation/widgets/adjustment_panel.dart';
import 'package:meitu_clone/features/editor/presentation/widgets/filter_strip.dart';
import 'package:meitu_clone/features/editor/presentation/widgets/shader_preview_canvas.dart';

/// หน้าจอหลักสำหรับแต่งรูปสไตล์ Meitu โทนขาว–ชมพูพาสเทล
class EditorScreen extends ConsumerWidget {
  const EditorScreen({super.key});

  Future<void> _handlePickImage(
    BuildContext context,
    WidgetRef ref,
    ImageSource source,
  ) async {
    try {
      await ref.read(editorControllerProvider.notifier).pickImage(source);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.pickError)),
      );
    }
  }

  Future<void> _handleSaveImage(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(editorControllerProvider.notifier).exportAndSaveImage();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.saveSuccess)),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.saveError)),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(editorControllerProvider);
    final controller = ref.read(editorControllerProvider.notifier);

    return SafeScaffold(
      topBar: _EditorTopBar(
        hasImage: session.hasImage,
        isSaving: session.isSaving,
        canUndo: session.canUndo,
        canRedo: session.canRedo,
        canReset: session.editState.isModified,
        onPickGallery: () => _handlePickImage(context, ref, ImageSource.gallery),
        onUndo: controller.undo,
        onRedo: controller.redo,
        onReset: controller.resetAll,
        onSave: () => _handleSaveImage(context, ref),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.canvasBackdrop,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppColors.softPinkBorder),
          ),
          child: session.isLoadingImage
              ? const Center(child: CircularProgressIndicator())
              : !session.hasImage
                  ? _EmptyCanvasPlaceholder(
                      onPickGallery: () =>
                          _handlePickImage(context, ref, ImageSource.gallery),
                      onPickCamera: () =>
                          _handlePickImage(context, ref, ImageSource.camera),
                    )
                  : Stack(
                      children: [
                        Positioned.fill(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: ShaderPreviewCanvas(
                              image: session.sourceImage!,
                              editState: session.editState,
                              compareOriginal: session.isComparingOriginal,
                            ),
                          ),
                        ),
                        Positioned(
                          right: 16,
                          bottom: 16,
                          child: GestureDetector(
                            onTapDown: (_) =>
                                controller.setComparingOriginal(true),
                            onTapUp: (_) =>
                                controller.setComparingOriginal(false),
                            onTapCancel: () =>
                                controller.setComparingOriginal(false),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surface.withValues(alpha: 0.92),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: AppColors.softPinkBorder,
                                ),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.compare_rounded,
                                    size: 16,
                                    color: AppColors.primaryPinkDark,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    AppStrings.compare,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
        ),
      ),
      bottomSheet: session.hasImage
          ? _EditorBottomDock(
              activeTab: session.activeTab,
              onSelectTab: controller.selectTab,
            )
          : null,
    );
  }
}

class _EditorTopBar extends StatelessWidget {
  const _EditorTopBar({
    required this.hasImage,
    required this.isSaving,
    required this.canUndo,
    required this.canRedo,
    required this.canReset,
    required this.onPickGallery,
    required this.onUndo,
    required this.onRedo,
    required this.onReset,
    required this.onSave,
  });

  final bool hasImage;
  final bool isSaving;
  final bool canUndo;
  final bool canRedo;
  final bool canReset;
  final VoidCallback onPickGallery;
  final VoidCallback onUndo;
  final VoidCallback onRedo;
  final VoidCallback onReset;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Row(
        children: [
          if (hasImage)
            IconButton(
              tooltip: AppStrings.changePhoto,
              onPressed: onPickGallery,
              icon: const Icon(Icons.photo_library_outlined),
              color: AppColors.textPrimary,
            )
          else
            const Padding(
              padding: EdgeInsets.only(left: 8),
              child: Text(
                AppStrings.appTitle,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          const Spacer(),
          if (hasImage) ...[
            IconButton(
              tooltip: AppStrings.undo,
              onPressed: canUndo ? onUndo : null,
              icon: const Icon(Icons.undo_rounded, size: 21),
            ),
            IconButton(
              tooltip: AppStrings.redo,
              onPressed: canRedo ? onRedo : null,
              icon: const Icon(Icons.redo_rounded, size: 21),
            ),
            TextButton(
              onPressed: canReset ? onReset : null,
              child: const Text(
                AppStrings.reset,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 4),
            FilledButton(
              onPressed: isSaving ? null : onSave,
              style: FilledButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
              child: Text(
                isSaving ? AppStrings.savingPhoto : AppStrings.savePhoto,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyCanvasPlaceholder extends StatelessWidget {
  const _EmptyCanvasPlaceholder({
    required this.onPickGallery,
    required this.onPickCamera,
  });

  final VoidCallback onPickGallery;
  final VoidCallback onPickCamera;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: const BoxDecoration(
              color: AppColors.softPink,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              size: 40,
              color: AppColors.primaryPink,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            AppStrings.emptyStateTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            AppStrings.emptyStateSubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 28),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: onPickGallery,
                icon: const Icon(Icons.photo_library_rounded, size: 18),
                label: const Text(AppStrings.selectPhoto),
              ),
              OutlinedButton.icon(
                onPressed: onPickCamera,
                icon: const Icon(Icons.camera_alt_outlined, size: 18),
                label: const Text(AppStrings.takePhoto),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EditorBottomDock extends StatelessWidget {
  const _EditorBottomDock({
    required this.activeTab,
    required this.onSelectTab,
  });

  final EditorTab activeTab;
  final ValueChanged<EditorTab> onSelectTab;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(color: AppColors.softPinkBorder),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          switch (activeTab) {
            EditorTab.beauty => const BeautyPanel(),
            EditorTab.adjust => const AdjustmentPanel(),
            EditorTab.filter => const FilterStrip(),
            EditorTab.aiTools => const AiToolsPanel(),
          },
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.softPinkBorder),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _DockTabButton(
                label: AppStrings.tabBeauty,
                icon: Icons.face_retouching_natural_rounded,
                isSelected: activeTab == EditorTab.beauty,
                onTap: () => onSelectTab(EditorTab.beauty),
              ),
              _DockTabButton(
                label: AppStrings.tabFilter,
                icon: Icons.filter_vintage_outlined,
                isSelected: activeTab == EditorTab.filter,
                onTap: () => onSelectTab(EditorTab.filter),
              ),
              _DockTabButton(
                label: AppStrings.tabAdjust,
                icon: Icons.tune_rounded,
                isSelected: activeTab == EditorTab.adjust,
                onTap: () => onSelectTab(EditorTab.adjust),
              ),
              _DockTabButton(
                label: AppStrings.tabAiTools,
                icon: Icons.auto_awesome_rounded,
                isSelected: activeTab == EditorTab.aiTools,
                onTap: () => onSelectTab(EditorTab.aiTools),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DockTabButton extends StatelessWidget {
  const _DockTabButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color =
        isSelected ? AppColors.primaryPinkDark : AppColors.textSecondary;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
