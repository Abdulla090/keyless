import 'package:material_ui/material_ui.dart';

const accent = Color(0xFF10B981);

/// Room around the content of every screen.
const gutter = 20.0;

ThemeData keylessTheme(Brightness b, {String uiLang = 'ckb'}) {
  final light = b == Brightness.light;
  final ink = light ? const Color(0xFF131B18) : const Color(0xFFF1F5F3);
  final ground = light ? const Color(0xFFF4F6F5) : const Color(0xFF0E1311);
  final card = light ? Colors.white : const Color(0xFF161D1A);
  final quiet = light ? const Color(0xFF5D6A65) : const Color(0xFF94A39D);
  final line = light ? const Color(0xFFDDE3E0) : const Color(0xFF25302B);
  final scheme = ColorScheme.fromSeed(seedColor: accent, brightness: b).copyWith(
    primary: ink,
    onPrimary: ground,
    secondary: light ? const Color(0xFF047857) : accent,
    onSecondary: light ? Colors.white : const Color(0xFF0E1311),
    surface: ground,
    onSurface: ink,
    onSurfaceVariant: quiet,
    surfaceContainerLow: card,
    surfaceContainer: card,
    surfaceContainerHigh: card,
    surfaceContainerHighest: line,
    outline: quiet,
    outlineVariant: line,
    surfaceTint: Colors.transparent,
  );
  final isCkb = uiLang != 'en';
  final primaryFont = isCkb ? 'Vazirmatn' : 'InstrumentSans';
  final fallbackFonts = isCkb ? const ['InstrumentSans'] : const ['Vazirmatn'];
  final t = ThemeData(
    colorScheme: scheme,
    fontFamily: primaryFont,
    fontFamilyFallback: fallbackFonts,
    scaffoldBackgroundColor: ground,
  );
  TextStyle w(TextStyle? s, double weight, {double? size, double? height, double? spacing}) =>
      s!.copyWith(
        fontVariations: [FontVariation('wght', weight)],
        fontSize: size,
        height: height,
        letterSpacing: isCkb ? 0 : (spacing ?? 0),
        fontFamilyFallback: fallbackFonts,
      );
  final text = t.textTheme;
  return t.copyWith(
    textTheme: text.copyWith(
      displaySmall: w(text.displaySmall, 600, size: 34, height: 1.2, spacing: -.8),
      headlineSmall: w(text.headlineSmall, 600, size: 24, height: 1.25, spacing: -.4),
      titleMedium: w(text.titleMedium, 600, size: 16, height: 1.35),
      titleSmall: w(text.titleSmall, 600, size: 14, height: 1.35),
      bodyLarge: w(text.bodyLarge, 400, size: 16, height: 1.5),
      bodyMedium: w(text.bodyMedium, 400, size: 14.5, height: 1.5),
      bodySmall: w(text.bodySmall, 400, size: 13, height: 1.45),
      labelLarge: w(text.labelLarge, 600, size: 15),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: ground,
      foregroundColor: ink,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: w(text.titleLarge, 600, size: 20, spacing: -.2).copyWith(color: ink),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(64, 48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: card,
      hintStyle: TextStyle(color: quiet),
      contentPadding: const EdgeInsets.all(16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: line)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: line)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: accent, width: 1.5)),
    ),
    dividerTheme: DividerThemeData(color: line, thickness: 1, space: 1),
    switchTheme: SwitchThemeData(
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? accent : line),
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.white : quiet),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}

/// A group of rows on one card.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Material(
      color: c.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: c.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, w) in children.indexed) ...[if (i > 0) const Divider(indent: 16, endIndent: 16), w],
        ],
      ),
    );
  }
}

/// The small title over a [Panel].
class Heading extends StatelessWidget {
  const Heading(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(4, 28, 0, 10),
    child: Row(
      children: [
        Expanded(
          child: Semantics(header: true, child: Text(text, style: Theme.of(context).textTheme.titleMedium)),
        ),
        ?trailing,
      ],
    ),
  );
}
