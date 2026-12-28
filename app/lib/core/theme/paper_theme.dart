// AmolNama premium design system: paper-white canvas, deep emerald primary,
// sage surfaces, antique-gold accents and warm editorial typography.
//
// The legacy getter names (paper, sheet, ink, accent, ...) are kept so every
// existing screen keeps working; they now resolve to the new palette.
import 'package:flutter/material.dart';

abstract final class PaperPalette {
  // Primary greens
  static const Color emerald = Color(0xFF155D42);
  static const Color deepForest = Color(0xFF0D3B2E);
  static const Color secondaryGreen = Color(0xFF287A55);
  static const Color softSage = Color(0xFFE5EEE5);
  static const Color lightSage = Color(0xFFF1F5EF);

  // Backgrounds
  static const Color background = Color(0xFFFAF9F5);
  static const Color paperWhite = Color(0xFFFFFDF8);
  static const Color cardWhite = Color(0xFFFFFFFF);
  static const Color cream = Color(0xFFFBF4DF);
  static const Color warmBeige = Color(0xFFF4F0E5);

  // Accents
  static const Color antiqueGold = Color(0xFFC6A15B);
  static const Color softGold = Color(0xFFE8D9B5);
  static const Color mutedOlive = Color(0xFF899B78);

  // Text
  static const Color textPrimary = Color(0xFF202820);
  static const Color textSecondary = Color(0xFF68736A);
  static const Color textMuted = Color(0xFF929A91);

  // Borders
  static const Color border = Color(0xFFE8E9E1);
  static const Color borderSoft = Color(0xFFECEDE7);

  static const Color danger = Color(0xFFC25E57);

  // Legacy aliases (existing screens reference these names).
  static const Color paper = background;
  static const Color sheet = cardWhite;
  static const Color ink = textPrimary;
  static const Color inkSoft = textSecondary;
  static const Color rule = border;
  static const Color accent = emerald;
  static const Color accentSoft = softSage;
  static const Color warn = antiqueGold;

  // Gentle row tints for habit/category cards (sage, cream, beige family).
  static const List<Color> rowTints = <Color>[
    Color(0xFFF1F5EF), // light sage
    Color(0xFFFBF4DF), // cream
    Color(0xFFE5EEE5), // soft sage
    Color(0xFFF4F0E5), // warm beige
    Color(0xFFF8EDD2), // soft gold tint
    Color(0xFFE9F0E4), // pale olive sage
  ];

  static Color tintFor(String category) {
    return rowTints[category.hashCode.abs() % rowTints.length];
  }
}

/// Central spacing scale.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double page = 16;
}

/// Central corner-radius scale (cards 18–24 per spec).
abstract final class AppRadius {
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static BorderRadius get card => BorderRadius.circular(lg);
  static BorderRadius get cardLarge => BorderRadius.circular(xl);
  static BorderRadius get chip => BorderRadius.circular(999);
}

/// Very subtle elevation used by premium cards.
abstract final class AppShadows {
  static const List<BoxShadow> card = <BoxShadow>[
    BoxShadow(color: Color(0x0A155D42), blurRadius: 18, offset: Offset(0, 6)),
    BoxShadow(color: Color(0x0615582F), blurRadius: 4, offset: Offset(0, 1)),
  ];
  static const List<BoxShadow> floatingBar = <BoxShadow>[
    BoxShadow(color: Color(0x14155D42), blurRadius: 24, offset: Offset(0, 8)),
  ];
}

abstract final class PaperTheme {
  static ThemeData light() {
    const colorScheme = ColorScheme.light(
      primary: PaperPalette.emerald,
      onPrimary: Colors.white,
      secondary: PaperPalette.deepForest,
      surface: PaperPalette.cardWhite,
      onSurface: PaperPalette.textPrimary,
      error: PaperPalette.danger,
      outline: PaperPalette.border,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: PaperPalette.background,
      fontFamily: 'NotoSansBengali',
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: PaperPalette.background,
        foregroundColor: PaperPalette.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        // Bengali matra and reph sit above the cap height, so a 56px bar clips
        // its title. The taller bar keeps every heading fully painted.
        toolbarHeight: 64,
      ),
      cardTheme: CardThemeData(
        color: PaperPalette.cardWhite,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: PaperPalette.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: PaperPalette.paperWhite,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: PaperPalette.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: PaperPalette.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: PaperPalette.emerald, width: 1.4),
        ),
        hintStyle: const TextStyle(color: PaperPalette.textMuted),
        labelStyle: const TextStyle(color: PaperPalette.textSecondary),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          foregroundColor: Colors.white,
          backgroundColor: PaperPalette.emerald,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: PaperPalette.textPrimary,
          side: const BorderSide(color: PaperPalette.border),
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: PaperPalette.emerald),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? Colors.white
                : PaperPalette.textPrimary,
          ),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? PaperPalette.emerald
                : PaperPalette.paperWhite,
          ),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          side: WidgetStateProperty.all(
            const BorderSide(color: PaperPalette.border),
          ),
          textStyle: WidgetStateProperty.all(
            const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: PaperPalette.softSage,
        selectedColor: PaperPalette.emerald,
        labelStyle: const TextStyle(color: PaperPalette.textPrimary),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
      // ChoiceChip follows ChipThemeData (selectedColor) in this SDK.
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: PaperPalette.cardWhite,
        indicatorColor: PaperPalette.softSage,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(
            fontSize: 12,
            color: PaperPalette.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? PaperPalette.emerald
                : PaperPalette.textSecondary,
          ),
        ),
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: PaperPalette.background,
        indicatorColor: PaperPalette.softSage,
        selectedIconTheme: IconThemeData(color: PaperPalette.emerald),
        unselectedIconTheme: IconThemeData(color: PaperPalette.textSecondary),
        selectedLabelTextStyle: TextStyle(
          color: PaperPalette.emerald,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: TextStyle(color: PaperPalette.textSecondary),
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: PaperPalette.emerald,
        titleTextStyle: TextStyle(
          color: PaperPalette.textPrimary,
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
        subtitleTextStyle: TextStyle(
          color: PaperPalette.textSecondary,
          fontSize: 12.5,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.white
              : PaperPalette.textMuted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? PaperPalette.emerald
              : PaperPalette.border,
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: PaperPalette.paperWhite,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: PaperPalette.paperWhite,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(24)),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: PaperPalette.deepForest,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(18)),
        ),
      ),
      // The Material scale is tuned for Latin glyphs. Bengali matra, reph and
      // conjuncts rise well above the Latin cap height, so headings get extra
      // line height and are not clipped by a tight text box.
      textTheme: base.textTheme
          .apply(
            bodyColor: PaperPalette.textPrimary,
            displayColor: PaperPalette.textPrimary,
          )
          .copyWith(
            headlineLarge: base.textTheme.headlineLarge?.copyWith(
              height: 1.45,
              leadingDistribution: TextLeadingDistribution.even,
              fontWeight: FontWeight.w700,
            ),
            headlineMedium: base.textTheme.headlineMedium?.copyWith(
              height: 1.45,
              leadingDistribution: TextLeadingDistribution.even,
              fontWeight: FontWeight.w700,
            ),
            headlineSmall: base.textTheme.headlineSmall?.copyWith(
              height: 1.4,
              leadingDistribution: TextLeadingDistribution.even,
              fontWeight: FontWeight.w700,
            ),
            titleLarge: base.textTheme.titleLarge?.copyWith(
              height: 1.4,
              leadingDistribution: TextLeadingDistribution.even,
              fontWeight: FontWeight.w700,
            ),
            titleMedium: base.textTheme.titleMedium?.copyWith(
              height: 1.4,
              leadingDistribution: TextLeadingDistribution.even,
              fontWeight: FontWeight.w700,
            ),
            titleSmall: base.textTheme.titleSmall?.copyWith(
              height: 1.4,
              leadingDistribution: TextLeadingDistribution.even,
              fontWeight: FontWeight.w600,
            ),
            bodyMedium: base.textTheme.bodyMedium?.copyWith(height: 1.45),
            bodySmall: base.textTheme.bodySmall?.copyWith(
              height: 1.4,
              color: PaperPalette.textSecondary,
            ),
          ),
    );
  }
}
