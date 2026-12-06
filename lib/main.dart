import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meitu_clone/core/constants/app_strings.dart';
import 'package:meitu_clone/core/theme/app_theme.dart';
import 'package:meitu_clone/features/editor/presentation/screens/editor_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const ProviderScope(
      child: MeituCloneApp(),
    ),
  );
}

class MeituCloneApp extends StatelessWidget {
  const MeituCloneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const EditorScreen(),
    );
  }
}
