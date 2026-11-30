import 'package:flutter/material.dart';
import 'package:retail_app/core/constants/app_constants.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: UiConstants.primaryColor,
      brightness: Brightness.light,
    ).copyWith(
      primary: UiConstants.primaryColor,
      onPrimary: UiConstants.onPrimaryColor,
      secondary: UiConstants.secondaryColor,
      error: UiConstants.errorColor,
      surface: UiConstants.surfaceColor,
      onSurface: UiConstants.onSurfaceColor,
      outline: UiConstants.borderColor,
    );

    const buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(
        Radius.circular(UiConstants.defaultBorderRadius),
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: UiConstants.backgroundColor,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          // Zoom en lugar de FadeUpwards: redujo el jank de Raster lista ↔ detalle.
          TargetPlatform.android: ZoomPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: UiConstants.surfaceColor,
        foregroundColor: UiConstants.onSurfaceColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
          color: UiConstants.onSurfaceColor,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: UiConstants.primaryColor,
          foregroundColor: UiConstants.onPrimaryColor,
          disabledBackgroundColor: UiConstants.borderColor,
          disabledForegroundColor: UiConstants.mutedColor,
          elevation: 0,
          minimumSize: const Size(0, 52),
          shape: buttonShape,
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: UiConstants.primaryColor,
          foregroundColor: UiConstants.onPrimaryColor,
          elevation: 0,
          minimumSize: const Size(0, 48),
          shape: buttonShape,
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: UiConstants.primaryColor,
          shape: buttonShape,
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: UiConstants.onSurfaceColor,
        contentTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: UiConstants.borderColor,
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: UiConstants.primaryColor,
      ),
    );
  }
}
