import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:fluffychat/config/setting_keys.dart';
import 'app_config.dart';

abstract class FluffyThemes {
  static const double columnWidth = 380.0;
  static const double maxTimelineWidth = columnWidth * 2;
  static const double navRailWidth = 80.0;
  
  static bool isColumnModeByWidth(double width) =>
      width > columnWidth * 2 + navRailWidth;

  static bool isColumnMode(BuildContext context) =>
      isColumnModeByWidth(MediaQuery.sizeOf(context).width);

  static bool isThreeColumnMode(BuildContext context) =>
      MediaQuery.sizeOf(context).width > FluffyThemes.columnWidth * 3.5;

  static LinearGradient backgroundGradient(BuildContext context, int alpha) {
    final colorScheme = Theme.of(context).colorScheme;
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      stops: const [0.0, 0.3, 0.7, 1.0],
      colors: [
        colorScheme.primaryContainer.withAlpha(alpha),
        colorScheme.secondaryContainer.withAlpha((alpha * 0.8).round()),
        colorScheme.tertiaryContainer.withAlpha((alpha * 0.6).round()),
        colorScheme.surfaceContainerHighest.withAlpha(alpha),
      ],
    );
  }

  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Curve animationCurve = Curves.easeOutCubic;

  static ThemeData buildTheme(
    BuildContext context,
    Brightness brightness, [
    Color? seed,
  ]) {
    // seed رنگ جدید و فوق‌العاده vibrant و مدرن 2025: آبی قوی مثل Telegram اما غلیظ‌تر و جذاب‌تر
    // این seed رنگ‌های primary خیلی زنده، secondary/tertiary پرجنب‌وجوش و هماهنگ می‌ده – دقیقاً چیزی که می‌خواستی!
    final vibrantSeed =
        seed ??
        const Color(
          0xFF0077B6,
        ); // Deep vibrant blue – خیلی خوشگل و حرفه‌ای می‌شه (مثل تلگرام اما بهتر)

    // برای حداکثر vibrancy از variant مناسب استفاده می‌کنیم (اگر Flutter جدید باشه)
    final colorScheme = ColorScheme.fromSeed(
      brightness: brightness,
      seedColor: vibrantSeed,
      // variant برای رنگ‌های زنده‌تر و saturated (vibrant یا content برای جذابیت بیشتر)
      // dynamicSchemeVariant: DynamicSchemeVariant.vibrant, // اگر Flutterت 3.22+ باشه، اینو آنکامنت کن تا رنگ‌ها فوق‌العاده زنده بشن!
      contrastLevel: 0.1, // کمی contrast بیشتر برای حس مدرن و خوانایی عالی
    );

    final isColumn = FluffyThemes.isColumnMode(context);

    final base = ThemeData(
      visualDensity: VisualDensity.standard,
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      fontFamily: 'IRANSansXFaNum',
      scaffoldBackgroundColor: Colors.white,
      cardColor: colorScheme.surfaceContainer,
      splashColor: colorScheme.primary.withOpacity(0.25),
      highlightColor: colorScheme.primary.withOpacity(0.15),
    );

    final textTheme = base.textTheme.copyWith(
      displayLarge: base.textTheme.displayLarge?.copyWith(
        fontFamily: 'IRANSansXFaNum',
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
      ),
      displayMedium: base.textTheme.displayMedium?.copyWith(
        fontFamily: 'IRANSansXFaNum',
        fontWeight: FontWeight.w600,
      ),
      displaySmall: base.textTheme.displaySmall?.copyWith(
        fontFamily: 'IRANSansXFaNum',
        fontWeight: FontWeight.w600,
      ),
      headlineLarge: base.textTheme.headlineLarge?.copyWith(
        fontFamily: 'IRANSansXFaNum',
        fontWeight: FontWeight.w600,
        letterSpacing: -0.25,
      ),
      headlineMedium: base.textTheme.headlineMedium?.copyWith(
        fontFamily: 'IRANSansXFaNum',
        fontWeight: FontWeight.w500,
      ),
      headlineSmall: base.textTheme.headlineSmall?.copyWith(
        fontFamily: 'IRANSansXFaNum',
        fontWeight: FontWeight.w500,
      ),
      titleLarge: base.textTheme.titleLarge?.copyWith(
        fontFamily: 'IRANSansXFaNum',
        fontWeight: FontWeight.w500,
      ),
      titleMedium: base.textTheme.titleMedium?.copyWith(
        fontFamily: 'IRANSansXFaNum',
        fontWeight: FontWeight.w500,
      ),
      titleSmall: base.textTheme.titleSmall?.copyWith(
        fontFamily: 'IRANSansXFaNum',
        fontWeight: FontWeight.w500,
      ),
      bodyLarge: base.textTheme.bodyLarge?.copyWith(
        fontFamily: 'IRANSansXFaNum',
        fontWeight: FontWeight.w400,
      ),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(
        fontFamily: 'IRANSansXFaNum',
        fontWeight: FontWeight.w400,
      ),
      bodySmall: base.textTheme.bodySmall?.copyWith(
        fontFamily: 'IRANSansXFaNum',
        fontWeight: FontWeight.w400,
      ),
      labelLarge: base.textTheme.labelLarge?.copyWith(
        fontFamily: 'IRANSansXFaNum',
        fontWeight: FontWeight.w500,
      ),
      labelMedium: base.textTheme.labelMedium?.copyWith(
        fontFamily: 'IRANSansXFaNum',
        fontWeight: FontWeight.w500,
      ),
      labelSmall: base.textTheme.labelSmall?.copyWith(
        fontFamily: 'IRANSansXFaNum',
        fontWeight: FontWeight.w500,
      ),
    );

    return base.copyWith(
      textTheme: textTheme.apply(
        fontFamily: 'IRANSansXFaNum',
        bodyColor: colorScheme.onSurface,
        displayColor: colorScheme.onSurface,
      ),

      dividerTheme: DividerThemeData(
        color: brightness == Brightness.dark
            ? colorScheme.outline.withOpacity(0.5)
            : colorScheme.outline.withOpacity(0.3),
        thickness: 1,
        space: 1,
      ),

      dividerColor: brightness == Brightness.dark
          ? colorScheme.surfaceContainerHighest
          : colorScheme.surfaceContainer,

      popupMenuTheme: PopupMenuThemeData(
        color: colorScheme.surfaceContainerLow,
        shadowColor: Colors.black.withOpacity(0.4),
        elevation: 10,
        iconColor: colorScheme.onSurface,
        textStyle: TextStyle(
          fontFamily: 'IRANSansXFaNum',
          color: colorScheme.onSurface,
          fontSize: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConfig.borderRadius),
        ),
      ),

      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: colorScheme.surfaceContainerHighest.withOpacity(0.5),
          foregroundColor: colorScheme.onSurface,
          selectedBackgroundColor: colorScheme.primaryContainer,
          selectedForegroundColor: colorScheme.onPrimaryContainer,
          iconColor: colorScheme.onSurface,
          disabledIconColor: colorScheme.onSurface.withOpacity(0.7),
          textStyle: const TextStyle(
            fontFamily: 'IRANSansXFaNum',
            fontWeight: FontWeight.w500,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConfig.borderRadius / 2),
          ),
        ),
      ),

      textSelectionTheme: TextSelectionThemeData(
        selectionColor: colorScheme.primary.withOpacity(0.4),
        selectionHandleColor: colorScheme.primary,
        cursorColor: colorScheme.primary,
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest.withOpacity(0.3),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConfig.borderRadius),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConfig.borderRadius),
          borderSide: BorderSide(color: colorScheme.outline.withOpacity(0.5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConfig.borderRadius),
          borderSide: BorderSide(color: colorScheme.primary, width: 3),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConfig.borderRadius),
          borderSide: BorderSide(color: colorScheme.error, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        hintStyle: TextStyle(
          fontFamily: 'IRANSansXFaNum',
          fontWeight: FontWeight.w400,
          color: colorScheme.onSurface.withOpacity(0.7),
        ),
        labelStyle: TextStyle(
          fontFamily: 'IRANSansXFaNum',
          fontWeight: FontWeight.w500,
          color: colorScheme.primary,
        ),
      ),

      chipTheme: ChipThemeData(
        showCheckmark: false,
        backgroundColor: colorScheme.surfaceContainerHighest.withOpacity(0.5),
        selectedColor: colorScheme.primaryContainer,
        disabledColor: colorScheme.surfaceContainerHighest.withOpacity(0.3),
        pressElevation: 8,
        elevation: 6,
        shadowColor: Colors.black.withOpacity(0.4),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConfig.borderRadius),
        ),
        labelStyle: TextStyle(
          fontFamily: 'IRANSansXFaNum',
          fontWeight: FontWeight.w500,
          color: colorScheme.onSurface,
        ),
        secondaryLabelStyle: TextStyle(
          fontFamily: 'IRANSansXFaNum',
          fontWeight: FontWeight.w500,
          color: colorScheme.onPrimaryContainer,
        ),
        brightness: brightness,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),

      appBarTheme: AppBarTheme(
        toolbarHeight: isColumn ? 72 : 56,
        elevation: 0,
        shadowColor: isColumn ? colorScheme.shadow.withOpacity(0.7) : null,
        surfaceTintColor: Colors.transparent,
        backgroundColor: isColumn
            ? colorScheme.surfaceContainerHighest.withOpacity(0.9)
            : colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        actionsPadding: isColumn
            ? const EdgeInsets.symmetric(horizontal: 16.0)
            : null,
        titleSpacing: 16,
        titleTextStyle: TextStyle(
          fontFamily: 'IRANSansXFaNum',
          fontWeight: FontWeight.w600,
          fontSize: isColumn ? 20 : 18,
          color: colorScheme.onSurface,
        ),
        iconTheme: IconThemeData(color: colorScheme.onSurface, size: 24),
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: brightness.reversed,
          statusBarBrightness: brightness,
          systemNavigationBarIconBrightness: brightness.reversed,
          systemNavigationBarColor: colorScheme.surface,
          systemNavigationBarDividerColor: colorScheme.outline.withOpacity(0.7),
        ),
      ),

      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConfig.borderRadius / 2),
        ),
        tileColor: Colors.transparent,
        selectedTileColor: colorScheme.primaryContainer.withOpacity(0.4),
        iconColor: colorScheme.onSurface.withOpacity(0.9),
        textColor: colorScheme.onSurface,
        titleTextStyle: TextStyle(
          fontFamily: 'IRANSansXFaNum',
          fontWeight: FontWeight.w500,
          color: colorScheme.onSurface,
        ),
        subtitleTextStyle: TextStyle(
          fontFamily: 'IRANSansXFaNum',
          fontWeight: FontWeight.w400,
          color: colorScheme.onSurface.withOpacity(0.9),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          side: BorderSide(width: 2.5, color: colorScheme.primary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConfig.borderRadius / 2),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          textStyle: const TextStyle(
            fontFamily: 'IRANSansXFaNum',
            fontWeight: FontWeight.w500,
          ),
          foregroundColor: colorScheme.primary,
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          elevation: 6,
          shadowColor: Colors.black.withOpacity(0.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConfig.borderRadius / 2),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          textStyle: const TextStyle(
            fontFamily: 'IRANSansXFaNum',
            fontWeight: FontWeight.w500,
            fontSize: 16,
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConfig.borderRadius / 2),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          textStyle: const TextStyle(
            fontFamily: 'IRANSansXFaNum',
            fontWeight: FontWeight.w500,
          ),
          foregroundColor: colorScheme.primary,
        ),
      ),

      progressIndicatorTheme: ProgressIndicatorThemeData(
        strokeCap: StrokeCap.round,
        color: colorScheme.primary,
        linearTrackColor: colorScheme.surfaceContainerHighest,
        circularTrackColor: colorScheme.surfaceContainerHighest,
        refreshBackgroundColor: colorScheme.surfaceContainerHighest,
      ),

      snackBarTheme: SnackBarThemeData(
        showCloseIcon: true,
        closeIconColor: colorScheme.onSurface,
        behavior: SnackBarBehavior.floating,
        width: isColumn ? FluffyThemes.columnWidth * 1.5 : null,
        backgroundColor: colorScheme.inverseSurface,
        contentTextStyle: TextStyle(
          fontFamily: 'IRANSansXFaNum',
          color: colorScheme.onInverseSurface,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConfig.borderRadius),
        ),
        elevation: 10,
        insetPadding: const EdgeInsets.all(16),
        actionTextColor: colorScheme.inversePrimary,
      ),

      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        selectedItemColor: colorScheme.primary,
        unselectedItemColor: colorScheme.onSurface.withOpacity(0.7),
        selectedLabelStyle: const TextStyle(
          fontFamily: 'IRANSansXFaNum',
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: const TextStyle(
          fontFamily: 'IRANSansXFaNum',
          fontWeight: FontWeight.w400,
        ),
        type: BottomNavigationBarType.fixed,
        elevation: 14,
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 10,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConfig.borderRadius),
        ),
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primary;
          }
          return colorScheme.outline;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primary.withOpacity(0.5);
          }
          return colorScheme.outline.withOpacity(0.3);
        }),
      ),

      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primary;
          }
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(colorScheme.onPrimary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        side: BorderSide(color: colorScheme.outline, width: 2.5),
      ),

      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primary;
          }
          return colorScheme.outline;
        }),
      ),
    );
  }
}

extension on Brightness {
  Brightness get reversed =>
      this == Brightness.dark ? Brightness.light : Brightness.dark;
}

extension BubbleColorTheme on ThemeData {
  Color get bubbleColor => brightness == Brightness.light
      ? colorScheme.primary
      : colorScheme.primaryContainer;

  Color get onBubbleColor => brightness == Brightness.light
      ? colorScheme.onPrimary
      : colorScheme.onPrimaryContainer;

  Color get secondaryBubbleColor =>
      HSLColor.fromColor(
            brightness == Brightness.light
                ? colorScheme.tertiary
                : colorScheme.tertiaryContainer,
          )
          .withSaturation(0.8)
          .toColor(); // saturation خیلی بالا برای حباب‌های چت زنده و جذاب
}
