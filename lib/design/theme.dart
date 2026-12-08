import 'package:flutter/material.dart';

import 'tokens.dart';

// El tema de toda la app, armado solo con los tokens. Los componentes de Material que no tienen versión App* (selección de
// texto, cursor, avisos) toman de aquí sus colores.
abstract final class AppTheme {
  static ThemeData build(Brightness brightness) {
    final colors = brightness == Brightness.dark ? AppColors.dark : AppColors.light;
    // La semilla dorada de la 2.3.1, y encima los valores de la maqueta, para que el esquema sea exactamente el aprobado.
    final scheme = ColorScheme.fromSeed(seedColor: AppPalette.gold, brightness: brightness).copyWith(
      primary: colors.primary,
      onPrimary: colors.onPrimary,
      primaryContainer: colors.primaryContainer,
      onPrimaryContainer: colors.onPrimaryContainer,
      secondary: colors.secondary,
      secondaryContainer: colors.secondaryContainer,
      onSecondaryContainer: colors.onSecondaryContainer,
      tertiary: colors.tertiary,
      tertiaryContainer: colors.tertiaryContainer,
      surface: colors.screen,
      onSurface: colors.ink,
      onSurfaceVariant: colors.muted,
      surfaceContainerLow: colors.surfaceLow,
      surfaceContainer: colors.surfaceMid,
      surfaceContainerHigh: colors.surfaceHigh,
      outline: colors.outline,
      outlineVariant: colors.line,
      error: colors.error,
      onError: colors.onError,
      errorContainer: colors.errorContainer,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: AppFonts.body,
      scaffoldBackgroundColor: colors.screen,
      extensions: [colors],
      textTheme: TextTheme(
        headlineSmall: AppText.headline.copyWith(color: colors.ink),
        titleLarge: AppText.title.copyWith(color: colors.ink),
        bodyLarge: AppText.body.copyWith(color: colors.ink),
        bodyMedium: AppText.body.copyWith(color: colors.ink),
        bodySmall: AppText.small.copyWith(color: colors.muted),
        labelLarge: AppText.button,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.screen,
        surfaceTintColor: colors.screen,
        foregroundColor: colors.ink,
        titleTextStyle: AppText.barTitle.copyWith(color: colors.ink),
      ),
      textSelectionTheme: TextSelectionThemeData(cursorColor: colors.primary, selectionHandleColor: colors.primary),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: colors.primary),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.ink,
        contentTextStyle: AppText.small.copyWith(color: colors.card),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.field)),
      ),
    );
  }
}
