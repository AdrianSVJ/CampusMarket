import 'package:material_ui/material_ui.dart';

abstract final class AppSpace {
  static const xSmall = 4.0;
  static const small = 8.0;
  static const medium = 12.0;
  static const regular = 16.0;
  static const large = 24.0;
  static const xLarge = 32.0;
  static const section = 40.0;
}

abstract final class AppLayout {
  static const desktop = 960.0;
  static const maxWidth = 1280.0;
  static const filterWidth = 224.0;
  static const radius = 16.0;
}

const _background = Color(0xFFF8FAFC);
const _surface = Color(0xFFFFFFFF);
const _ink = Color(0xFF0F172A);
const _muted = Color(0xFF475569);
const _border = Color(0xFFE2E8F0);
const _indigo = Color(0xFF4F46E5);
const _green = Color(0xFF047857);

const _controlShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(AppSpace.medium)),
);
const _panelShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(AppLayout.radius)),
  side: BorderSide(color: _border),
);

final appTheme = _buildTheme();

ThemeData _buildTheme() {
  final colors = ColorScheme.fromSeed(seedColor: _indigo).copyWith(
    primary: _indigo,
    onPrimary: _surface,
    primaryContainer: const Color(0xFFEEEDFF),
    onPrimaryContainer: const Color(0xFF312E81),
    secondary: _green,
    onSecondary: _surface,
    secondaryContainer: const Color(0xFFD1FAE5),
    onSecondaryContainer: const Color(0xFF065F46),
    surface: _surface,
    surfaceContainerLow: _background,
    surfaceContainerHigh: const Color(0xFFF1F5F9),
    onSurface: _ink,
    onSurfaceVariant: _muted,
    outline: _muted,
    outlineVariant: _border,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: colors,
    scaffoldBackgroundColor: _background,
  );
  final inputBorder = OutlineInputBorder(
    borderRadius: _controlShape.borderRadius as BorderRadius,
    borderSide: const BorderSide(color: _border),
  );
  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      displayMedium: base.textTheme.displayMedium!.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -1.6,
        height: 1.08,
      ),
      headlineMedium: base.textTheme.headlineMedium!.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
      ),
      titleLarge: base.textTheme.titleLarge!.copyWith(
        fontWeight: FontWeight.w700,
      ),
      titleMedium: base.textTheme.titleMedium!.copyWith(
        fontWeight: FontWeight.w700,
      ),
    ),
    appBarTheme: const AppBarThemeData(
      backgroundColor: _surface,
      foregroundColor: _ink,
      scrolledUnderElevation: 0,
      elevation: 0,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: _surface,
      indicatorColor: colors.primaryContainer,
      height: 72,
      labelTextStyle: WidgetStatePropertyAll(base.textTheme.labelSmall),
    ),
    cardTheme: const CardThemeData(
      color: _surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: _panelShape,
      clipBehavior: Clip.antiAlias,
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: _surface,
      border: inputBorder,
      enabledBorder: inputBorder,
      focusedBorder: inputBorder.copyWith(
        borderSide: const BorderSide(color: _indigo, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: _controlShape,
        minimumSize: const Size(48, 48),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: _controlShape,
        minimumSize: const Size(48, 48),
      ),
    ),
    dividerTheme: const DividerThemeData(color: _border, thickness: 1),
  );
}
