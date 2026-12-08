// Material Design 3 Theme for Baloch Vehicle Service

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_constants.dart';

class AppTheme {
  // Primary Colors
  static const Color primaryColor = Color(0xFF142B45);
  static const Color primaryLightColor = Color(0xFF294968);
  static const Color primaryDarkColor = Color(0xFF102235);
  static const Color secondaryColor = Color(0xFF13A89E);
  static const Color secondaryLightColor = Color(0xFF55C6BC);
  static const Color secondaryDarkColor = Color(0xFF0B7D75);

  // Surface Colors
  static const Color surfaceColor = Color(0xFFFFFFFF);
  static const Color surfaceVariantColor = Color(0xFFF0F3F7);
  static const Color backgroundColor = Color(0xFFF5F7FA);
  static const Color errorColor = Color(0xFFDC4C4C);
  static const Color successColor = Color(0xFF16A36A);
  static const Color warningColor = Color(0xFFE9A23B);
  static const Color infoColor = Color(0xFF294968);

  // Text Colors
  static const Color textPrimaryColor = Color(0xFF172B3A);
  static const Color textSecondaryColor = Color(0xFF526477);
  static const Color textTertiaryColor = Color(0xFF718096);
  static const Color textOnPrimaryColor = Color(0xFFFFFFFF);
  static const Color textOnSecondaryColor = Color(0xFF1A1A2E);

  // Border Colors
  static const Color borderColor = Color(0xFFE5EAF0);
  static const Color borderFocusColor = primaryColor;

  // Shadow
  static const Color shadowColor = Color(0x0D142B45);

  // Status Colors
  static const Color statusRequestedColor = Color(0xFF294968);
  static const Color statusConfirmedColor = Color(0xFF16A36A);
  static const Color statusVehicleReceivedColor = Color(0xFF6D5BD0);
  static const Color statusInProgressColor = Color(0xFFE9A23B);
  static const Color statusCompletedColor = Color(0xFF16A36A);
  static const Color statusCancelledColor = Color(0xFFDC4C4C);

  static ThemeData get lightTheme {
    const ColorScheme colorScheme = ColorScheme.light(
      primary: primaryColor,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFE7EEF5),
      onPrimaryContainer: primaryColor,
      secondary: secondaryColor,
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFDDF4F1),
      onSecondaryContainer: Color(0xFF0B6C66),
      tertiary: secondaryColor,
      tertiaryContainer: Color(0xFFDDF4F1),
      onTertiaryContainer: Color(0xFF0B6C66),
      surface: surfaceColor,
      surfaceContainerHighest: surfaceVariantColor,
      error: errorColor,
      onError: Colors.white,
      onSurface: textPrimaryColor,
      onSurfaceVariant: textSecondaryColor,
      outline: borderColor,
      outlineVariant: borderColor,
      shadow: shadowColor,
    );

    TextTheme textTheme = GoogleFonts.interTextTheme().copyWith(
      displayLarge: GoogleFonts.inter(
        fontSize: 57,
        fontWeight: FontWeight.w700,
        color: textPrimaryColor,
        letterSpacing: -0.25,
      ),
      displayMedium: GoogleFonts.inter(
        fontSize: 45,
        fontWeight: FontWeight.w700,
        color: textPrimaryColor,
      ),
      displaySmall: GoogleFonts.inter(
        fontSize: 36,
        fontWeight: FontWeight.w600,
        color: textPrimaryColor,
      ),
      headlineLarge: GoogleFonts.inter(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: textPrimaryColor,
      ),
      headlineMedium: GoogleFonts.inter(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: textPrimaryColor,
      ),
      headlineSmall: GoogleFonts.inter(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: textPrimaryColor,
      ),
      titleLarge: GoogleFonts.inter(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: textPrimaryColor,
      ),
      titleMedium: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: textPrimaryColor,
        letterSpacing: 0.15,
      ),
      titleSmall: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: textPrimaryColor,
        letterSpacing: 0.1,
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: textPrimaryColor,
        letterSpacing: 0.5,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: textSecondaryColor,
        letterSpacing: 0.25,
      ),
      bodySmall: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: textTertiaryColor,
        letterSpacing: 0.4,
      ),
      labelLarge: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: textPrimaryColor,
        letterSpacing: 0.1,
      ),
      labelMedium: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: textSecondaryColor,
        letterSpacing: 0.5,
      ),
      labelSmall: GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: textTertiaryColor,
        letterSpacing: 0.5,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: backgroundColor,
      canvasColor: surfaceColor,
      fontFamily: GoogleFonts.inter().fontFamily,

      // AppBar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: surfaceColor,
        foregroundColor: textPrimaryColor,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
          color: textPrimaryColor,
        ),
        iconTheme: const IconThemeData(color: textPrimaryColor, size: 24),
        actionsIconTheme:
            const IconThemeData(color: textPrimaryColor, size: 24),
        surfaceTintColor: Colors.transparent,
      ),

      // Elevated Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: textOnPrimaryColor,
          elevation: AppConstants.elevationSM,
          shadowColor: shadowColor,
          minimumSize: const Size(double.infinity, 52),
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spacingLG,
            vertical: AppConstants.spacingMD,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusMD),
          ),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ).copyWith(
          overlayColor: WidgetStateProperty.resolveWith<Color?>(
            (Set<WidgetState> states) {
              if (states.contains(WidgetState.pressed)) {
                return primaryDarkColor.withValues(alpha: 0.1);
              }
              if (states.contains(WidgetState.hovered)) {
                return primaryLightColor.withValues(alpha: 0.1);
              }
              return null;
            },
          ),
        ),
      ),

      // Outlined Button Theme
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryColor,
          minimumSize: const Size(double.infinity, 52),
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spacingLG,
            vertical: AppConstants.spacingMD,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusMD),
          ),
          side: const BorderSide(color: primaryColor, width: 1.5),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),

      // Text Button Theme
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryColor,
          minimumSize: const Size(88, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spacingMD,
            vertical: AppConstants.spacingSM,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusMD),
          ),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),

      // Filled Button Theme
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: textOnPrimaryColor,
          minimumSize: const Size(double.infinity, 52),
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spacingLG,
            vertical: AppConstants.spacingMD,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusMD),
          ),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),

      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppConstants.spacingMD,
          vertical: AppConstants.spacingMD,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMD),
          borderSide: const BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMD),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMD),
          borderSide: const BorderSide(color: borderFocusColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMD),
          borderSide: const BorderSide(color: errorColor),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMD),
          borderSide: const BorderSide(color: errorColor, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMD),
          borderSide: BorderSide(color: borderColor.withValues(alpha: 0.5)),
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(color: textTertiaryColor),
        hintStyle: textTheme.bodyMedium?.copyWith(color: textTertiaryColor),
        errorStyle: textTheme.bodySmall?.copyWith(color: errorColor),
        floatingLabelStyle: textTheme.bodySmall?.copyWith(
          color: primaryColor,
          fontWeight: FontWeight.w500,
        ),
        prefixIconColor: textTertiaryColor,
        suffixIconColor: textTertiaryColor,
      ),

      // Card Theme
      cardTheme: CardThemeData(
        color: surfaceColor,
        elevation: AppConstants.elevationSM,
        shadowColor: shadowColor,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusLG),
          side: const BorderSide(color: borderColor, width: 0.5),
        ),
        margin: const EdgeInsets.symmetric(
          horizontal: AppConstants.spacingMD,
          vertical: AppConstants.spacingSM,
        ),
      ),

      // Bottom Navigation Bar Theme
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surfaceColor,
        selectedItemColor: primaryColor,
        unselectedItemColor: textTertiaryColor,
        selectedLabelStyle: textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w400,
        ),
        type: BottomNavigationBarType.fixed,
        elevation: AppConstants.elevationMD,
        showSelectedLabels: true,
        showUnselectedLabels: true,
      ),

      // Navigation Bar Theme (Material 3)
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surfaceColor,
        indicatorColor: primaryColor.withValues(alpha: 0.1),
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>(
          (states) {
            if (states.contains(WidgetState.selected)) {
              return textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: primaryColor,
              );
            }
            return textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w400,
              color: textTertiaryColor,
            );
          },
        ),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData>(
          (states) {
            if (states.contains(WidgetState.selected)) {
              return const IconThemeData(color: primaryColor, size: 24);
            }
            return const IconThemeData(color: textTertiaryColor, size: 24);
          },
        ),
        height: 72,
        elevation: AppConstants.elevationMD,
        surfaceTintColor: Colors.transparent,
      ),

      // Tab Bar Theme
      tabBarTheme: TabBarThemeData(
        labelColor: primaryColor,
        unselectedLabelColor: textTertiaryColor,
        labelStyle: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        unselectedLabelStyle:
            textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w400),
        indicator: const UnderlineTabIndicator(
          borderSide: BorderSide(color: primaryColor, width: 3),
          insets: EdgeInsets.symmetric(horizontal: AppConstants.spacingMD),
        ),
        dividerColor: Colors.transparent,
        overlayColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.pressed)) {
              return primaryColor.withValues(alpha: 0.1);
            }
            return null;
          },
        ),
      ),

      // Chip Theme
      chipTheme: ChipThemeData(
        backgroundColor: surfaceVariantColor,
        selectedColor: primaryColor.withValues(alpha: 0.15),
        disabledColor: surfaceVariantColor.withValues(alpha: 0.5),
        labelStyle: textTheme.labelMedium?.copyWith(color: textPrimaryColor),
        secondaryLabelStyle:
            textTheme.labelMedium?.copyWith(color: primaryColor),
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.spacingMD,
          vertical: AppConstants.spacingXS,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusFull),
          side: const BorderSide(color: borderColor),
        ),
        side: const BorderSide(color: borderColor),
        brightness: Brightness.light,
      ),

      // Dialog Theme
      dialogTheme: DialogThemeData(
        backgroundColor: surfaceColor,
        elevation: AppConstants.elevationLG,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusLG),
        ),
        titleTextStyle: textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: textPrimaryColor,
        ),
        contentTextStyle:
            textTheme.bodyMedium?.copyWith(color: textSecondaryColor),
        surfaceTintColor: Colors.transparent,
      ),

      // Bottom Sheet Theme
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: surfaceColor,
        elevation: AppConstants.elevationLG,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppConstants.radiusLG),
          ),
        ),
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: textTertiaryColor,
      ),

      // Snack Bar Theme
      snackBarTheme: SnackBarThemeData(
        backgroundColor: textPrimaryColor.withValues(alpha: 0.9),
        contentTextStyle:
            textTheme.bodyMedium?.copyWith(color: textOnPrimaryColor),
        actionTextColor: secondaryLightColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMD),
        ),
        elevation: AppConstants.elevationMD,
      ),

      // Divider Theme
      dividerTheme: const DividerThemeData(
        color: borderColor,
        thickness: 1,
        space: 1,
      ),

      // List Tile Theme
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppConstants.spacingMD,
          vertical: AppConstants.spacingXS,
        ),
        titleTextStyle:
            textTheme.titleMedium?.copyWith(color: textPrimaryColor),
        subtitleTextStyle:
            textTheme.bodyMedium?.copyWith(color: textSecondaryColor),
        leadingAndTrailingTextStyle:
            textTheme.bodyMedium?.copyWith(color: textSecondaryColor),
        iconColor: textTertiaryColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMD),
        ),
        tileColor: Colors.transparent,
        selectedTileColor: primaryColor.withValues(alpha: 0.08),
      ),

      // Floating Action Button Theme
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: textOnPrimaryColor,
        elevation: AppConstants.elevationMD,
        focusElevation: AppConstants.elevationLG,
        hoverElevation: AppConstants.elevationMD,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusFull),
        ),
        extendedTextStyle: textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
          color: textOnPrimaryColor,
        ),
      ),

      // Progress Indicator Theme
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: primaryColor,
        linearTrackColor: primaryColor.withValues(alpha: 0.1),
        circularTrackColor: primaryColor.withValues(alpha: 0.1),
      ),

      // Switch Theme
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.selected)) return primaryColor;
            return Colors.grey.shade400;
          },
        ),
        trackColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.selected)) {
              return primaryColor.withValues(alpha: 0.5);
            }
            return Colors.grey.shade300;
          },
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.selected)) return primaryColor;
            return Colors.grey.shade300;
          },
        ),
      ),

      // Checkbox Theme
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.selected)) return primaryColor;
            return Colors.transparent;
          },
        ),
        checkColor: WidgetStateProperty.all(textOnPrimaryColor),
        side: const BorderSide(color: borderColor, width: 2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusSM),
        ),
      ),

      // Radio Theme
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.selected)) return primaryColor;
            return borderColor;
          },
        ),
      ),

      // Slider Theme
      sliderTheme: SliderThemeData(
        activeTrackColor: primaryColor,
        inactiveTrackColor: primaryColor.withValues(alpha: 0.2),
        thumbColor: primaryColor,
        overlayColor: primaryColor.withValues(alpha: 0.1),
        valueIndicatorColor: primaryColor,
        valueIndicatorTextStyle:
            textTheme.labelSmall?.copyWith(color: textOnPrimaryColor),
      ),

      // Tooltip Theme
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: textPrimaryColor.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(AppConstants.radiusSM),
        ),
        textStyle: textTheme.bodySmall?.copyWith(color: textOnPrimaryColor),
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.spacingMD,
          vertical: AppConstants.spacingSM,
        ),
        preferBelow: true,
      ),

      // Popup Menu Theme
      popupMenuTheme: PopupMenuThemeData(
        color: surfaceColor,
        elevation: AppConstants.elevationMD,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMD),
        ),
        textStyle: textTheme.bodyMedium?.copyWith(color: textPrimaryColor),
        surfaceTintColor: Colors.transparent,
      ),

      // Expansion Tile Theme
      expansionTileTheme: ExpansionTileThemeData(
        backgroundColor: surfaceColor,
        collapsedBackgroundColor: surfaceColor,
        textColor: textPrimaryColor,
        collapsedTextColor: textPrimaryColor,
        iconColor: textTertiaryColor,
        collapsedIconColor: textTertiaryColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMD),
          side: const BorderSide(color: borderColor),
        ),
        collapsedShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMD),
          side: const BorderSide(color: borderColor),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    // For now, return light theme with dark color scheme
    // Can be expanded later if dark mode is needed
    return lightTheme.copyWith(
      brightness: Brightness.dark,
      colorScheme: ColorScheme.dark(
        primary: primaryLightColor,
        primaryContainer: primaryDarkColor.withValues(alpha: 0.3),
        secondary: secondaryLightColor,
        secondaryContainer: secondaryDarkColor.withValues(alpha: 0.3),
        surface: const Color(0xFF1E1E1E),
        surfaceContainerHighest: const Color(0xFF2A2A2A),
        error: const Color(0xFFEF5350),
        onPrimary: textOnPrimaryColor,
        onSecondary: textOnSecondaryColor,
        onSurface: const Color(0xFFFFFFFF),
        onSurfaceVariant: const Color(0xFFB0B0B0),
        onError: textOnPrimaryColor,
        outline: const Color(0xFF4A4A4A),
        outlineVariant: const Color(0xFF4A4A4A),
        shadow: const Color(0x33000000),
      ),
      scaffoldBackgroundColor: const Color(0xFF121212),
      canvasColor: const Color(0xFF1E1E1E),
    );
  }
}

// Extension for status colors
extension StatusColorExtension on String {
  Color get statusColor {
    switch (this) {
      case AppConstants.statusRequested:
        return AppTheme.statusRequestedColor;
      case AppConstants.statusConfirmed:
        return AppTheme.statusConfirmedColor;
      case AppConstants.statusVehicleReceived:
        return AppTheme.statusVehicleReceivedColor;
      case AppConstants.statusInProgress:
        return AppTheme.statusInProgressColor;
      case AppConstants.statusCompleted:
        return AppTheme.statusCompletedColor;
      case AppConstants.statusCancelled:
        return AppTheme.statusCancelledColor;
      default:
        return AppTheme.textTertiaryColor;
    }
  }

  Color get statusBackgroundColor {
    switch (this) {
      case AppConstants.statusRequested:
        return AppTheme.statusRequestedColor.withValues(alpha: 0.1);
      case AppConstants.statusConfirmed:
        return AppTheme.statusConfirmedColor.withValues(alpha: 0.1);
      case AppConstants.statusVehicleReceived:
        return AppTheme.statusVehicleReceivedColor.withValues(alpha: 0.1);
      case AppConstants.statusInProgress:
        return AppTheme.statusInProgressColor.withValues(alpha: 0.1);
      case AppConstants.statusCompleted:
        return AppTheme.statusCompletedColor.withValues(alpha: 0.1);
      case AppConstants.statusCancelled:
        return AppTheme.statusCancelledColor.withValues(alpha: 0.1);
      default:
        return AppTheme.surfaceVariantColor;
    }
  }
}
