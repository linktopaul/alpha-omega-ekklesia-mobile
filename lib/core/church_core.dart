import 'package:flutter/material.dart';

/// Semantic church terminology dictionary.
class ChurchTerminology {
  final String serviceName;
  final String clergyTitle;
  final String worshipLabel;
  final String prayerLabel;
  final String fellowshipLabel;
  final String givingLabel;

  const ChurchTerminology({
    this.serviceName = 'Sunday Worship Service',
    this.clergyTitle = 'Pastor',
    this.worshipLabel = 'Praise & Worship',
    this.prayerLabel = 'Prayer Wall',
    this.fellowshipLabel = 'Fellowship & Ministries',
    this.givingLabel = 'Tithes & Offerings',
  });
}

/// UPI giving configuration specific to the church.
class ChurchUpiConfig {
  final String vpa;
  final String merchantName;
  final List<int> quickPresets;
  final List<String> availableFunds;

  const ChurchUpiConfig({
    required this.vpa,
    required this.merchantName,
    this.quickPresets = const [200, 500, 1000, 2000, 5000],
    this.availableFunds = const [
      'Sunday Tithes & General Ministry',
      'Church Building & Facility Fund',
      'Benevolence & Welfare Fund',
      'Missions & Outreach',
    ],
  });
}

/// Visual branding, color tokens, and typography configuration.
class ChurchThemeConfig {
  final String id;
  final String displayName;
  final Color primary;
  final Color primaryContainer;
  final Color onPrimary;
  final Color onPrimaryContainer;
  final Color secondary;
  final Color secondaryContainer;
  final Color accentGold;
  final Color accentSuccess;
  final Color scaffoldBackground;
  final Color cardBackground;
  final Color containerBackground;
  final Color containerLow;
  final Color hairlineBorder;
  final Color ink;
  final Color inkMuted;
  final String? fontFamily;
  final double cardRadius;

  const ChurchThemeConfig({
    required this.id,
    required this.displayName,
    required this.primary,
    required this.primaryContainer,
    required this.onPrimary,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.secondaryContainer,
    required this.accentGold,
    required this.accentSuccess,
    required this.scaffoldBackground,
    required this.cardBackground,
    required this.containerBackground,
    required this.containerLow,
    required this.hairlineBorder,
    required this.ink,
    required this.inkMuted,
    this.fontFamily,
    this.cardRadius = 16.0,
  });
}

/// Central church profile configuration.
class ChurchProfileConfig {
  final String churchId;
  final String churchName;
  final String? subtitle;
  final String address;
  final String? googleMapsUrl;
  final ChurchThemeConfig theme;
  final ChurchTerminology terminology;
  final ChurchUpiConfig upi;

  const ChurchProfileConfig({
    required this.churchId,
    required this.churchName,
    this.subtitle,
    required this.address,
    this.googleMapsUrl,
    required this.theme,
    required this.terminology,
    required this.upi,
  });
}

/// Centralized Material 3 theme builder for Alpha Omega Ekklesia.
abstract final class AppTheme {
  static ThemeData fromConfig(ChurchThemeConfig config) {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: config.primary,
      brightness: Brightness.light,
      surface: config.scaffoldBackground,
    );

    final colorScheme = baseScheme.copyWith(
      primary: config.primary,
      onPrimary: config.onPrimary,
      primaryContainer: config.primaryContainer,
      onPrimaryContainer: config.onPrimaryContainer,
      secondary: config.secondary,
      secondaryContainer: config.secondaryContainer,
      onSecondaryContainer: const Color(0xFF3B2700),
      surface: config.scaffoldBackground,
      surfaceContainerLowest: config.cardBackground,
      surfaceContainerLow: config.containerLow,
      surfaceContainer: config.containerBackground,
      surfaceContainerHighest: config.containerBackground,
      outline: config.hairlineBorder,
      outlineVariant: config.hairlineBorder,
      onSurface: config.ink,
      onSurfaceVariant: config.inkMuted,
    );

    final font = config.fontFamily;

    return ThemeData(
      useMaterial3: true,
      fontFamily: font,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: config.scaffoldBackground,
      appBarTheme: AppBarTheme(
        backgroundColor: config.cardBackground,
        foregroundColor: config.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: font,
          color: config.ink,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
        shape: Border(
          bottom: BorderSide(color: config.hairlineBorder, width: 1),
        ),
      ),
      cardTheme: CardThemeData(
        color: config.cardBackground,
        surfaceTintColor: Colors.transparent,
        shadowColor: config.primary.withValues(alpha: 0.06),
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(config.cardRadius),
          side: BorderSide(color: config.hairlineBorder, width: 1),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: config.hairlineBorder,
        thickness: 1,
        space: 1,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 0,
        highlightElevation: 2,
        backgroundColor: config.primary,
        foregroundColor: config.onPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: config.primary,
          foregroundColor: config.onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: TextStyle(
            fontFamily: font,
            fontWeight: FontWeight.w600,
            fontSize: 15,
            letterSpacing: 0.5,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: config.primary,
          side: BorderSide(color: config.hairlineBorder),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: TextStyle(
            fontFamily: font,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: config.cardBackground,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: config.hairlineBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: config.hairlineBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: config.primary, width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: config.cardBackground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: config.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: font,
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            letterSpacing: 0.5,
            color: isSelected ? config.primary : config.inkMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? config.onPrimaryContainer : config.inkMuted,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: config.containerBackground,
        selectedColor: config.primaryContainer,
        side: BorderSide(color: config.hairlineBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        labelStyle: TextStyle(fontFamily: font, color: config.ink),
        secondaryLabelStyle: TextStyle(
          fontFamily: font,
          color: config.onPrimaryContainer,
        ),
        checkmarkColor: config.onPrimaryContainer,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
