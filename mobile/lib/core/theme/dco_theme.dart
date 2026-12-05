import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'dco_tokens.dart';

/// Builds the app theme for [brightness] from the matching generated token set.
ThemeData buildDcoTheme(Brightness brightness) {
  final tokens = brightness == Brightness.dark
      ? DcoTokens.asciiGarageDark
      : DcoTokens.asciiGarageLight;
  final scheme = brightness == Brightness.dark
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

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: tokens.background.primary,
    canvasColor: tokens.background.primary,
    cardColor: tokens.background.card,
    dividerColor: tokens.border.divider,
    extensions: [tokens],
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: tokens.button.primary.background,
        foregroundColor: tokens.button.primary.text,
        disabledBackgroundColor: tokens.button.primary.backgroundDisabled,
        disabledForegroundColor: tokens.button.primary.textDisabled,
      ),
    ),
    cardTheme: CardThemeData(
      color: tokens.background.card,
      elevation: 2,
      shadowColor: tokens.shadows.card.first.color,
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
      constraints: const BoxConstraints(minHeight: 56),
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
        vertical: tokens.space.s4,
      ),
      border: fieldOutline(tokens.input.border),
      disabledBorder: fieldOutline(tokens.border.divider),
      enabledBorder: fieldOutline(tokens.input.border),
      focusedBorder: fieldOutline(tokens.input.borderFocus, width: 3),
      errorBorder: fieldOutline(tokens.input.errorBorder),
      focusedErrorBorder: fieldOutline(tokens.input.errorBorder, width: 2),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: tokens.background.secondary,
      contentTextStyle: plexBody.copyWith(color: tokens.text.primary),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.radius.lg),
      ),
    ),
  );
}
