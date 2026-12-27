import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'dco_layout.dart';
import 'dco_tokens.dart';

/// Builds the app theme for [brightness] from the matching generated token set.
ThemeData buildDcoTheme(Brightness brightness) {
  final tokens = brightness == Brightness.dark
      ? DcoTokens.asciiGarageDark
      : DcoTokens.asciiGarageLight;
  final baseScheme = brightness == Brightness.dark
      ? ColorScheme.dark(
          primary: tokens.text.accent,
          onPrimary: tokens.text.onAccent,
          secondary: tokens.background.secondary,
          onSecondary: tokens.text.primary,
          error: tokens.status.dangerFg,
          onError: tokens.text.primary,
          surface: tokens.background.card,
          onSurface: tokens.text.primary,
          outline: tokens.border.defaultColor,
          outlineVariant: tokens.border.divider,
        )
      : ColorScheme.light(
          primary: tokens.text.accent,
          onPrimary: tokens.text.onAccent,
          secondary: tokens.background.secondary,
          onSecondary: tokens.text.primary,
          error: tokens.status.dangerFg,
          onError: tokens.text.primary,
          surface: tokens.background.card,
          onSurface: tokens.text.primary,
          outline: tokens.border.defaultColor,
          outlineVariant: tokens.border.divider,
        );

  final scheme = baseScheme.copyWith(
    shadow: Colors.transparent,
    onSurfaceVariant: tokens.text.secondary,
    surfaceContainer: tokens.background.secondary,
    surfaceContainerHigh: tokens.background.card,
    surfaceContainerHighest: tokens.background.input,
    primaryContainer: tokens.background.navActive,
    onPrimaryContainer: tokens.text.accent,
    secondaryContainer: tokens.background.navActive,
    onSecondaryContainer: tokens.text.accent,
    tertiaryContainer: tokens.background.navActive,
    onTertiaryContainer: tokens.text.accent,
    scrim: tokens.background.overlay.withValues(alpha: 1),
  );

  final barlowTitle = GoogleFonts.barlow(
    fontWeight: FontWeight.w600,
    color: tokens.text.primary,
  );
  final plexBody = GoogleFonts.ibmPlexSans(
    fontWeight: FontWeight.w400,
    color: tokens.text.primary,
  );

  OutlineInputBorder fieldOutline(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(tokens.radius.sm),
        borderSide: BorderSide(color: color, width: width),
      );

  final dialogShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(28),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    shadowColor: Colors.transparent,
    sliderTheme: const SliderThemeData(
      thumbShape: RoundSliderThumbShape(elevation: 0, pressedElevation: 0),
      rangeThumbShape: RoundRangeSliderThumbShape(
        elevation: 0,
        pressedElevation: 0,
      ),
    ),
    scaffoldBackgroundColor: tokens.background.primary,
    canvasColor: tokens.background.primary,
    cardColor: tokens.background.card,
    dividerColor: tokens.border.divider,
    extensions: [tokens],
    filledButtonTheme: FilledButtonThemeData(
      style: buildDcoButtonStyle(tokens.button.primary),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: buildDcoButtonStyle(tokens.button.secondary),
    ),
    textButtonTheme: TextButtonThemeData(
      style: buildDcoButtonStyle(tokens.button.tertiary, horizontalPadding: 12),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.radius.md),
      ),
      color: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return Colors.transparent;
        return states.contains(WidgetState.selected)
            ? scheme.secondaryContainer
            : Colors.transparent;
      }),
      side: WidgetStateBorderSide.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return BorderSide.none;
        return BorderSide(
          color: states.contains(WidgetState.disabled)
              ? tokens.border.divider
              : tokens.border.defaultColor,
        );
      }),
      checkmarkColor: scheme.onSecondaryContainer,
      showCheckmark: true,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surfaceContainerHigh,
      barrierColor: tokens.background.overlay,
      surfaceTintColor: Colors.transparent,
      shape: dialogShape,
      constraints: const BoxConstraints(minWidth: 280, maxWidth: 560),
      titleTextStyle: barlowTitle.copyWith(fontSize: 24, height: 32 / 24),
      contentTextStyle: plexBody.copyWith(
        color: tokens.text.secondary,
        fontSize: 14,
        height: 20 / 14,
      ),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: scheme.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      shape: dialogShape,
      dividerColor: tokens.border.divider,
    ),
    timePickerTheme: TimePickerThemeData(
      backgroundColor: scheme.surfaceContainerHigh,
      shape: dialogShape,
      dialBackgroundColor: tokens.background.secondary,
      dialHandColor: scheme.primary,
      hourMinuteColor: WidgetStateColor.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? scheme.primaryContainer
            : scheme.surfaceContainerHighest,
      ),
      dayPeriodBorderSide: BorderSide(color: tokens.border.defaultColor),
    ),
    cardTheme: CardThemeData(
      color: tokens.background.card,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.radius.lg),
      ),
      margin: EdgeInsets.zero,
    ),
    textTheme: TextTheme(
      displayLarge: GoogleFonts.ibmPlexMono(
        fontSize: 36,
        height: 1.15,
        fontWeight: FontWeight.w600,
        color: tokens.text.primary,
      ),
      displaySmall: barlowTitle.copyWith(
        fontSize: 28,
        height: 34 / 28,
        letterSpacing: -0.3,
      ),
      titleLarge: barlowTitle.copyWith(fontSize: 20, height: 26 / 20),
      titleMedium: barlowTitle.copyWith(fontSize: 18, height: 24 / 18),
      bodyLarge: plexBody.copyWith(fontSize: 16, height: 24 / 16),
      bodyMedium: plexBody.copyWith(fontSize: 16, height: 24 / 16),
      labelLarge: GoogleFonts.ibmPlexSans(
        fontWeight: FontWeight.w500,
        fontSize: 13,
        height: 18 / 13,
        letterSpacing: 0.2,
        color: tokens.text.primary,
      ),
      bodySmall: GoogleFonts.ibmPlexSans(
        fontWeight: FontWeight.w400,
        fontSize: 12,
        height: 16 / 12,
        color: tokens.text.caption,
      ),
    ),
    appBarTheme: AppBarTheme(
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarIconBrightness: brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
        statusBarBrightness: brightness,
      ),
      backgroundColor: tokens.background.primary,
      foregroundColor: tokens.text.primary,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: barlowTitle.copyWith(fontSize: 20, height: 26 / 20),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: tokens.background.nav,
      elevation: 0,
      height: 72,
      indicatorColor: Colors.transparent,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? tokens.icon.active : tokens.icon.inactive,
          size: 24,
        );
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return GoogleFonts.ibmPlexSans(
          fontWeight: FontWeight.w500,
          fontSize: 12,
          color: selected ? tokens.icon.active : tokens.icon.inactive,
        );
      }),
    ),
    inputDecorationTheme: InputDecorationTheme(
      floatingLabelBehavior: FloatingLabelBehavior.auto,
      alignLabelWithHint: true,
      filled: true,
      fillColor: tokens.input.background,
      constraints: const BoxConstraints(minHeight: DcoLayout.minTapTarget),
      hintStyle: plexBody.copyWith(color: tokens.input.placeholder),
      helperStyle: plexBody.copyWith(color: tokens.text.caption, fontSize: 12),
      labelStyle: WidgetStateTextStyle.resolveWith(
        (states) => plexBody.copyWith(
          color: states.contains(WidgetState.disabled)
              ? tokens.text.disabled
              : tokens.text.secondary,
        ),
      ),
      floatingLabelStyle: WidgetStateTextStyle.resolveWith((states) {
        if (states.contains(WidgetState.error)) {
          return plexBody.copyWith(color: tokens.status.dangerFg);
        }
        if (states.contains(WidgetState.focused)) {
          return plexBody.copyWith(color: tokens.input.borderFocus);
        }
        return plexBody.copyWith(
          color: states.contains(WidgetState.disabled)
              ? tokens.text.disabled
              : tokens.text.secondary,
        );
      }),
      errorStyle: plexBody.copyWith(
        color: tokens.status.dangerFg,
        fontSize: 12,
      ),
      helperMaxLines: 3,
      errorMaxLines: 3,
      contentPadding: EdgeInsets.symmetric(
        horizontal: tokens.space.s4,
        vertical: tokens.space.s3,
      ),
      border: fieldOutline(tokens.input.border),
      disabledBorder: fieldOutline(tokens.border.divider),
      enabledBorder: fieldOutline(tokens.input.border),
      focusedBorder: fieldOutline(tokens.input.borderFocus, width: 3),
      errorBorder: fieldOutline(tokens.input.errorBorder),
      focusedErrorBorder: fieldOutline(tokens.input.errorBorder, width: 2),
    ),
    snackBarTheme: SnackBarThemeData(
      elevation: 0,
      backgroundColor: tokens.background.secondary,
      contentTextStyle: plexBody.copyWith(color: tokens.text.primary),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.radius.lg),
      ),
    ),
  );
}

/// Maps AutoX button colors to Material 3 interactive states.
ButtonStyle buildDcoButtonStyle(
  DcoButtonColors colors, {
  double horizontalPadding = 16,
}) {
  return ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(
      Size(DcoLayout.minTapTarget, DcoLayout.minTapTarget),
    ),
    tapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
    padding: WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 10),
    ),
    shape: const WidgetStatePropertyAll(StadiumBorder()),
    foregroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.disabled)
          ? colors.textDisabled
          : colors.text,
    ),
    backgroundColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) {
        return colors.backgroundDisabled;
      }
      if (states.contains(WidgetState.pressed)) return colors.backgroundPressed;
      if (states.contains(WidgetState.hovered)) return colors.backgroundHover;
      return colors.background;
    }),
    side: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.focused)) {
        final focusColor = colors.border.a > 0 ? colors.border : colors.text;
        return BorderSide(color: focusColor, width: 2);
      }
      if (colors.border.a == 0) return BorderSide.none;
      return BorderSide(
        color: states.contains(WidgetState.disabled)
            ? colors.textDisabled
            : colors.border,
      );
    }),
  );
}
