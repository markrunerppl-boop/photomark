import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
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

  void _handleBack(BuildContext context, WidgetRef ref) {
    ref.read(editorControllerProvider.notifier).clearSession();
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(editorControllerProvider);
    final controller = ref.read(editorControllerProvider.notifier);

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          controller.clearSession();
        }
      },
      child: SafeScaffold(
        topBar: _EditorTopBar(
          hasImage: session.hasImage,
          isSaving: session.isSaving,
          canUndo: session.canUndo,
          canRedo: session.canRedo,
          canReset: session.editState.isModified,
          onBack: () => _handleBack(context, ref),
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
            child: ClipRRect(
              borderRadius: BorderRadius.circular(27),
              child: session.isLoadingImage
                  ? const Center(child: CircularProgressIndicator())
                  : !session.hasImage
                      ? _EmptyCanvasPlaceholder(
                          onPickGallery: () => _handlePickImage(
                            context,
                            ref,
                            ImageSource.gallery,
                          ),
                          onPickCamera: () => _handlePickImage(
                            context,
                            ref,
                            ImageSource.camera,
                          ),
                        )
                      : Stack(
                          children: [
                            Positioned.fill(
                              child: InteractiveViewer(
                                minScale: 1.0,
                                maxScale: 5.0,
                                panEnabled: true,
                                scaleEnabled: true,
                                boundaryMargin: const EdgeInsets.all(48),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: ShaderPreviewCanvas(
                                    image: session.sourceImage!,
                                    editState: session.editState,
                                    compareOriginal:
                                        session.isComparingOriginal,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              right: 16,
                              bottom: 16,
                              child: _CompareOriginalButton(
                                isPressed: session.isComparingOriginal,
                                onCompareChanged:
                                    controller.setComparingOriginal,
                              ),
                            ),
                          ],
                        ),
            ),
          ),
        ),
        bottomSheet: session.hasImage
            ? _EditorBottomDock(
                activeTab: session.activeTab,
                onSelectTab: controller.selectTab,
              )
            : null,
      ),
    );
  }
}

class _CompareOriginalButton extends StatelessWidget {
  const _CompareOriginalButton({
    required this.isPressed,
    required this.onCompareChanged,
  });

  final bool isPressed;
  final ValueChanged<bool> onCompareChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => onCompareChanged(true),
      onTapUp: (_) => onCompareChanged(false),
      onTapCancel: () => onCompareChanged(false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isPressed
              ? AppColors.primaryPink
              : AppColors.surface.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color:
                isPressed ? AppColors.primaryPinkDark : AppColors.softPinkBorder,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.textPrimary.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.compare_rounded,
              size: 16,
              color: isPressed ? Colors.white : AppColors.primaryPinkDark,
            ),
            const SizedBox(width: 6),
            Text(
              AppStrings.compare,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isPressed ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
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
    required this.onBack,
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
  final VoidCallback onBack;
  final VoidCallback onUndo;
  final VoidCallback onRedo;
  final VoidCallback onReset;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 12, 4),
      child: Row(
        children: [
          IconButton(
            tooltip: AppStrings.back,
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
            color: AppColors.textPrimary,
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
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                minimumSize: const Size(0, 36),
              ),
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
            EditorTab.adjust => const AdjustmentPanel(),
            EditorTab.filter => const FilterStrip(),
            EditorTab.beauty => const BeautyPanel(),
            EditorTab.crop => const _PlaceholderToolPanel(
                icon: Icons.crop_rotate_rounded,
                title: AppStrings.cropPlaceholderTitle,
                description: AppStrings.cropPlaceholderDesc,
              ),
            EditorTab.stickerText => const _PlaceholderToolPanel(
                icon: Icons.sticky_note_2_outlined,
                title: AppStrings.stickerTextPlaceholderTitle,
                description: AppStrings.stickerTextPlaceholderDesc,
              ),
            EditorTab.aiTools => const AiToolsPanel(),
          },
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.softPinkBorder),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                _DockTabButton(
                  label: AppStrings.tabAdjust,
                  icon: Icons.tune_rounded,
                  isSelected: activeTab == EditorTab.adjust,
                  onTap: () => onSelectTab(EditorTab.adjust),
                ),
                _DockTabButton(
                  label: AppStrings.tabFilter,
                  icon: Icons.filter_vintage_outlined,
                  isSelected: activeTab == EditorTab.filter,
                  onTap: () => onSelectTab(EditorTab.filter),
                ),
                _DockTabButton(
                  label: AppStrings.tabBeauty,
                  icon: Icons.face_retouching_natural_rounded,
                  isSelected: activeTab == EditorTab.beauty,
                  onTap: () => onSelectTab(EditorTab.beauty),
                ),
                _DockTabButton(
                  label: AppStrings.tabCrop,
                  icon: Icons.crop_rotate_rounded,
                  isSelected: activeTab == EditorTab.crop,
                  onTap: () => onSelectTab(EditorTab.crop),
                ),
                _DockTabButton(
                  label: AppStrings.tabStickerText,
                  icon: Icons.sticky_note_2_outlined,
                  isSelected: activeTab == EditorTab.stickerText,
                  onTap: () => onSelectTab(EditorTab.stickerText),
                ),
                _DockTabButton(
                  label: AppStrings.tabAiTools,
                  icon: Icons.auto_awesome_rounded,
                  isSelected: activeTab == EditorTab.aiTools,
                  onTap: () => onSelectTab(EditorTab.aiTools),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlaceholderToolPanel extends StatelessWidget {
  const _PlaceholderToolPanel({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.softPink,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: AppColors.primaryPinkDark, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: isSelected
              ? BoxDecoration(
                  color: AppColors.softPink,
                  borderRadius: BorderRadius.circular(16),
                )
              : null,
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
      ),
    );
  }
}
