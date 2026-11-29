import 'package:flutter/material.dart';

const kGreenDark = Color(0xFF0B5D3B);
const kGreenLight = Color(0xFF3DDC84);
const kMint = Color(0xFFE8F7EF);
const kAmber = Color(0xFFF2A93B);
const kCream = Color(0xFFF7F6F1);
const kInk = Color(0xFF12160F);
const kIndigo = Color(0xFF4B5BD6);

final ValueNotifier<bool> kDark = ValueNotifier<bool>(false);
final ValueNotifier<double> kBodySize = ValueNotifier<double>(17);
final ValueNotifier<int> kTab = ValueNotifier<int>(0);

ThemeData buildTheme(bool dark) {
  final bg = dark ? const Color(0xFF0E120F) : kCream;
  final fg = dark ? const Color(0xFFE9EFE9) : kInk;
  final surface = dark ? const Color(0xFF17201A) : Colors.white;
  return ThemeData(
    useMaterial3: true,
    brightness: dark ? Brightness.dark : Brightness.light,
    scaffoldBackgroundColor: bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: kGreenDark,
      brightness: dark ? Brightness.dark : Brightness.light,
    ).copyWith(surface: surface),
    textTheme: ThemeData(
      brightness: dark ? Brightness.dark : Brightness.light,
    ).textTheme.apply(bodyColor: fg, displayColor: fg),
    appBarTheme: AppBarTheme(
      backgroundColor: bg,
      foregroundColor: fg,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: fg,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: surface,
      indicatorColor: dark ? const Color(0xFF1F3A2B) : kMint,
      height: 68,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      elevation: 0,
    ),
    dividerTheme: DividerThemeData(
      color: dark ? const Color(0xFF223028) : const Color(0xFFE7E5DD),
      thickness: 1,
    ),
  );
}

IconData iconPourMatiere(String id) {
  switch (id) {
    case 'maths':
      return Icons.calculate_rounded;
    case 'francais':
      return Icons.menu_book_rounded;
    case 'anglais':
      return Icons.chat_bubble_rounded;
    case 'svt':
      return Icons.eco_rounded;
    case 'technologie':
      return Icons.memory_rounded;
    case 'histoire':
      return Icons.account_balance_rounded;
    case 'geographie':
      return Icons.public_rounded;
    case 'ecp':
      return Icons.shield_rounded;
    case 'eps':
      return Icons.directions_run_rounded;
    default:
      return Icons.school_rounded;
  }
}
