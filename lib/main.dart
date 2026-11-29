import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'repository.dart';
import 'screens/root_shell.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  kDark.value = prefs.getBool('dark') ?? false;
  kBodySize.value = prefs.getDouble('body') ?? 17;
  await ProgressStore.init();
  ContentRepository.rafraichirEnFond();
  runApp(const KalanApp());
}

class KalanApp extends StatelessWidget {
  const KalanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: kDark,
      builder: (context, dark, _) {
        return MaterialApp(
          title: 'Kalan',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(dark),
          home: const RootShell(),
        );
      },
    );
  }
}
