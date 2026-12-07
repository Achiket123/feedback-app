// import 'package:flutter/material.dart';
//
// class AppColors {
//   const AppColors._();
//
//   static const Color background = Color(0xFF101214);
//   static const Color surface = Color(0xFF191D20);
//   static const Color inputFill = Color(0xFF22272B);
//
//   static const Color primary = Color(0xFF8FA8B8);
//   static const Color primaryDark = Color(0xFF718B9C);
//   static const Color primarySoft = Color(0xFF29343B);
//
//   static const Color textPrimary = Color(0xFFE8EAED);
//   static const Color textSecondary = Color(0xFFA1A8AE);
//   static const Color textMuted = Color(0xFF737B82);
//
//   static const Color border = Color(0xFF30363B);
//
//   static const Color success = Color(0xFF4CAF87);
//   static const Color successSoft = Color(0xFF1D3029);
//
//   static const Color error = Color(0xFFE47777);
//   static const Color errorSoft = Color(0xFF382426);
//
//   static const Color warning = Color(0xFFD6A75B);
//   static const Color warningSoft = Color(0xFF352D20);
// }
//
// class AppSpacing {
//   const AppSpacing._();
//
//   static const double xs = 4;
//   static const double sm = 8;
//   static const double md = 16;
//   static const double lg = 24;
//   static const double xl = 32;
//   static const double xxl = 48;
//
//   static const double cardRadius = 16;
//   static const double buttonRadius = 12;
//   static const double inputRadius = 10;
//   static const double buttonHeight = 52;
// }
//
// class AppTextStyles {
//   const AppTextStyles._();
//
//   static const TextStyle titleLarge = TextStyle(
//     fontSize: 28,
//     fontWeight: FontWeight.w700,
//     color: AppColors.textPrimary,
//     letterSpacing: -0.5,
//     height: 1.2,
//   );
//
//   static const TextStyle titleMedium = TextStyle(
//     fontSize: 20,
//     fontWeight: FontWeight.w600,
//     color: AppColors.textPrimary,
//     letterSpacing: -0.3,
//     height: 1.3,
//   );
//
//   static const TextStyle sectionTitle = TextStyle(
//     fontSize: 16,
//     fontWeight: FontWeight.w600,
//     color: AppColors.textPrimary,
//     height: 1.4,
//   );
//
//   static const TextStyle body = TextStyle(
//     fontSize: 15,
//     fontWeight: FontWeight.w400,
//     color: AppColors.textSecondary,
//     height: 1.5,
//   );
//
//   static const TextStyle input = TextStyle(
//     fontSize: 16,
//     fontWeight: FontWeight.w400,
//     color: AppColors.textPrimary,
//     height: 1.4,
//   );
//
//   static const TextStyle label = TextStyle(
//     fontSize: 14,
//     fontWeight: FontWeight.w500,
//     color: AppColors.textPrimary,
//     height: 1.3,
//   );
//
//   static const TextStyle caption = TextStyle(
//     fontSize: 13,
//     fontWeight: FontWeight.w400,
//     color: AppColors.textSecondary,
//     height: 1.4,
//   );
//
//   static const TextStyle button = TextStyle(
//     fontSize: 15,
//     fontWeight: FontWeight.w600,
//     letterSpacing: 0,
//   );
// }
//
// class AppTheme {
//   const AppTheme._();
//
//   static BoxDecoration get cardDecoration => BoxDecoration(
//         color: AppColors.surface,
//         borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
//         border: Border.all(color: AppColors.border),
//       );
//
//   static ThemeData get darkTheme {
//     const colorScheme = ColorScheme.dark(
//       primary: AppColors.primary,
//       onPrimary: Color(0xFF101619),
//       primaryContainer: AppColors.primarySoft,
//       onPrimaryContainer: Color(0xFFD6E1E7),
//       secondary: AppColors.primaryDark,
//       onSecondary: Colors.white,
//       surface: AppColors.surface,
//       onSurface: AppColors.textPrimary,
//       error: AppColors.error,
//       onError: Color(0xFF241314),
//     );
//
//     return ThemeData(
//       useMaterial3: true,
//       brightness: Brightness.dark,
//       colorScheme: colorScheme,
//       scaffoldBackgroundColor: AppColors.background,
//       appBarTheme: const AppBarTheme(
//         backgroundColor: AppColors.background,
//         foregroundColor: AppColors.textPrimary,
//         elevation: 0,
//         scrolledUnderElevation: 0,
//         centerTitle: false,
//         titleTextStyle: AppTextStyles.titleMedium,
//       ),
//       cardTheme: CardThemeData(
//         color: AppColors.surface,
//         elevation: 0,
//         margin: EdgeInsets.zero,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
//           side: const BorderSide(color: AppColors.border),
//         ),
//       ),
//       dividerTheme: const DividerThemeData(
//         color: AppColors.border,
//         thickness: 1,
//         space: 1,
//       ),
//       iconTheme: const IconThemeData(
//         color: AppColors.textSecondary,
//       ),
//       inputDecorationTheme: InputDecorationTheme(
//         filled: true,
//         fillColor: AppColors.inputFill,
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: AppSpacing.md,
//           vertical: AppSpacing.md,
//         ),
//         hintStyle: AppTextStyles.body.copyWith(
//           color: AppColors.textMuted,
//         ),
//         labelStyle: AppTextStyles.label.copyWith(
//           color: AppColors.textSecondary,
//         ),
//         errorStyle: AppTextStyles.caption.copyWith(
//           color: AppColors.error,
//         ),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
//           borderSide: const BorderSide(color: AppColors.border),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
//           borderSide: const BorderSide(color: AppColors.border),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
//           borderSide: const BorderSide(
//             color: AppColors.primary,
//             width: 1.2,
//           ),
//         ),
//         errorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
//           borderSide: const BorderSide(
//             color: AppColors.error,
//             width: 1.2,
//           ),
//         ),
//         focusedErrorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
//           borderSide: const BorderSide(
//             color: AppColors.error,
//             width: 1.2,
//           ),
//         ),
//       ),
//       elevatedButtonTheme: ElevatedButtonThemeData(
//         style: ElevatedButton.styleFrom(
//           backgroundColor: AppColors.primary,
//           foregroundColor: const Color(0xFF101619),
//           disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.3),
//           disabledForegroundColor: AppColors.textMuted,
//           elevation: 0,
//           minimumSize: const Size(
//             double.infinity,
//             AppSpacing.buttonHeight,
//           ),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
//           ),
//           textStyle: AppTextStyles.button,
//         ),
//       ),
//       outlinedButtonTheme: OutlinedButtonThemeData(
//         style: OutlinedButton.styleFrom(
//           foregroundColor: AppColors.textPrimary,
//           backgroundColor: AppColors.surface,
//           side: const BorderSide(color: AppColors.border),
//           minimumSize: const Size(
//             double.infinity,
//             AppSpacing.buttonHeight,
//           ),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
//           ),
//           textStyle: AppTextStyles.button,
//         ),
//       ),
//       textButtonTheme: TextButtonThemeData(
//         style: TextButton.styleFrom(
//           foregroundColor: AppColors.primary,
//           textStyle: AppTextStyles.button,
//         ),
//       ),
//       snackBarTheme: SnackBarThemeData(
//         behavior: SnackBarBehavior.floating,
//         backgroundColor: const Color(0xFF292F33),
//         contentTextStyle: AppTextStyles.body.copyWith(
//           color: AppColors.textPrimary,
//         ),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(10),
//           side: const BorderSide(color: AppColors.border),
//         ),
//       ),
//       progressIndicatorTheme: const ProgressIndicatorThemeData(
//         color: AppColors.primary,
//         linearTrackColor: AppColors.border,
//       ),
//       checkboxTheme: CheckboxThemeData(
//         fillColor: WidgetStateProperty.resolveWith((states) {
//           if (states.contains(WidgetState.selected)) {
//             return AppColors.primary;
//           }
//           return AppColors.inputFill;
//         }),
//         checkColor: WidgetStateProperty.all(
//           const Color(0xFF101619),
//         ),
//         side: const BorderSide(color: AppColors.textMuted),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(4),
//         ),
//       ),
//       switchTheme: SwitchThemeData(
//         thumbColor: WidgetStateProperty.resolveWith((states) {
//           if (states.contains(WidgetState.selected)) {
//             return AppColors.primary;
//           }
//           return AppColors.textMuted;
//         }),
//         trackColor: WidgetStateProperty.resolveWith((states) {
//           if (states.contains(WidgetState.selected)) {
//             return AppColors.primarySoft;
//           }
//           return AppColors.inputFill;
//         }),
//       ),
//       bottomNavigationBarTheme: const BottomNavigationBarThemeData(
//         backgroundColor: AppColors.surface,
//         selectedItemColor: AppColors.primary,
//         unselectedItemColor: AppColors.textMuted,
//         type: BottomNavigationBarType.fixed,
//         elevation: 0,
//       ),
//     );
//   }
//
//   static ThemeData get lightTheme {
//     const colorScheme = ColorScheme.light(
//       primary: Color(0xFF526B7A),
//       onPrimary: Colors.white,
//       primaryContainer: Color(0xFFDCE5EA),
//       onPrimaryContainer: Color(0xFF253B47),
//       secondary: Color(0xFF718B9C),
//       onSecondary: Colors.white,
//       surface: Color(0xFFFFFFFF),
//       onSurface: Color(0xFF20272C),
//       error: Color(0xFFB83F3F),
//       onError: Colors.white,
//     );
//
//     return ThemeData(
//       useMaterial3: true,
//       brightness: Brightness.light,
//       colorScheme: colorScheme,
//       scaffoldBackgroundColor: const Color(0xFFF5F6F6),
//       appBarTheme: const AppBarTheme(
//         backgroundColor: Color(0xFFF5F6F6),
//         foregroundColor: Color(0xFF20272C),
//         elevation: 0,
//         scrolledUnderElevation: 0,
//         centerTitle: false,
//         titleTextStyle: TextStyle(
//           fontSize: 20,
//           fontWeight: FontWeight.w600,
//           color: Color(0xFF20272C),
//         ),
//       ),
//       inputDecorationTheme: InputDecorationTheme(
//         filled: true,
//         fillColor: const Color(0xFFEDEFf0),
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: AppSpacing.md,
//           vertical: AppSpacing.md,
//         ),
//         hintStyle: const TextStyle(
//           color: Color(0xFF858D93),
//           fontSize: 15,
//         ),
//         errorStyle: const TextStyle(
//           color: Color(0xFFB83F3F),
//           fontSize: 13,
//         ),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
//           borderSide: BorderSide.none,
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
//           borderSide: BorderSide.none,
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
//           borderSide: const BorderSide(
//             color: Color(0xFF526B7A),
//             width: 1.2,
//           ),
//         ),
//         errorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
//           borderSide: const BorderSide(
//             color: Color(0xFFB83F3F),
//             width: 1.2,
//           ),
//         ),
//         focusedErrorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
//           borderSide: const BorderSide(
//             color: Color(0xFFB83F3F),
//             width: 1.2,
//           ),
//         ),
//       ),
//       elevatedButtonTheme: ElevatedButtonThemeData(
//         style: ElevatedButton.styleFrom(
//           backgroundColor: const Color(0xFF526B7A),
//           foregroundColor: Colors.white,
//           disabledBackgroundColor:
//               const Color(0xFF526B7A).withValues(alpha: 0.35),
//           disabledForegroundColor: Colors.white.withValues(alpha: 0.7),
//           elevation: 0,
//           minimumSize: const Size(
//             double.infinity,
//             AppSpacing.buttonHeight,
//           ),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
//           ),
//           textStyle: AppTextStyles.button,
//         ),
//       ),
//       outlinedButtonTheme: OutlinedButtonThemeData(
//         style: OutlinedButton.styleFrom(
//           foregroundColor: const Color(0xFF20272C),
//           side: const BorderSide(color: Color(0xFFD8DDE0)),
//           minimumSize: const Size(
//             double.infinity,
//             AppSpacing.buttonHeight,
//           ),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
//           ),
//           textStyle: AppTextStyles.button,
//         ),
//       ),
//       snackBarTheme: SnackBarThemeData(
//         behavior: SnackBarBehavior.floating,
//         backgroundColor: const Color(0xFF292F33),
//         contentTextStyle: AppTextStyles.body.copyWith(
//           color: Colors.white,
//         ),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(10),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSecondary = Color(0xFFF5F5F5);
  static const Color inputFill = Color(0xFFFFFFFF);

  static const Color primary = Color(0xFF1769E0);
  static const Color primaryDark = Color(0xFF1257BD);
  static const Color primarySoft = Color(0xFFF1F0FC);

  static const Color lavender = Color(0xFFD8C9F4);
  static const Color lavenderSoft = Color(0xFFF4F1FC);

  static const Color textPrimary = Color(0xFF171717);
  static const Color textSecondary = Color(0xFF555555);
  static const Color textMuted = Color(0xFF929292);

  static const Color border = Color(0xFFEAEAEA);
  static const Color divider = Color(0xFFD9D9D9);

  static const Color success = Color(0xFF27845A);
  static const Color successSoft = Color(0xFFEAF5EF);

  static const Color error = Color(0xFFCB4141);
  static const Color errorSoft = Color(0xFFFFEEEE);

  static const Color warning = Color(0xFFB98224);
  static const Color warningSoft = Color(0xFFFFF5E5);
}

class AppSpacing {
  const AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  static const double cardRadius = 12;
  static const double buttonRadius = 12;
  static const double inputRadius = 8;
  static const double buttonHeight = 46;
}

class AppTextStyles {
  const AppTextStyles._();

  static const TextStyle titleLarge = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    letterSpacing: -0.4,
    height: 1.3,
  );

  static const TextStyle titleMedium = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    letterSpacing: -0.2,
    height: 1.35,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  static const TextStyle body = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.5,
  );

  static const TextStyle input = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  static const TextStyle label = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.4,
  );

  static const TextStyle button = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );
}

class AppTheme {
  const AppTheme._();

  static BoxDecoration get cardDecoration => BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: AppColors.border),
      );

  static ThemeData get lightTheme {
    const colorScheme = ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      primaryContainer: AppColors.primarySoft,
      onPrimaryContainer: AppColors.textPrimary,
      secondary: AppColors.lavender,
      onSecondary: AppColors.textPrimary,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      error: AppColors.error,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppTextStyles.titleMedium,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: 1,
        space: 1,
      ),
      iconTheme: const IconThemeData(
        color: AppColors.textSecondary,
        size: 20,
      ),
      textTheme: const TextTheme(
        headlineLarge: AppTextStyles.titleLarge,
        headlineMedium: AppTextStyles.titleMedium,
        titleMedium: AppTextStyles.sectionTitle,
        bodyLarge: AppTextStyles.body,
        bodyMedium: AppTextStyles.body,
        bodySmall: AppTextStyles.caption,
        labelLarge: AppTextStyles.label,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.inputFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 13,
        ),
        hintStyle: AppTextStyles.body.copyWith(
          color: AppColors.textMuted,
        ),
        labelStyle: AppTextStyles.label.copyWith(
          color: AppColors.textSecondary,
        ),
        floatingLabelStyle: AppTextStyles.label.copyWith(
          color: AppColors.primary,
        ),
        errorStyle: AppTextStyles.caption.copyWith(
          color: AppColors.error,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
          borderSide: const BorderSide(
            color: AppColors.primary,
            width: 1.2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
          borderSide: const BorderSide(
            color: AppColors.error,
            width: 1,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
          borderSide: const BorderSide(
            color: AppColors.error,
            width: 1.2,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.lavender,
          disabledForegroundColor: Colors.white,
          elevation: 0,
          shadowColor: Colors.transparent,
          minimumSize: const Size(
            double.infinity,
            AppSpacing.buttonHeight,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
          ),
          textStyle: AppTextStyles.button,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          backgroundColor: AppColors.surface,
          side: const BorderSide(color: AppColors.border),
          minimumSize: const Size(
            double.infinity,
            AppSpacing.buttonHeight,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
          ),
          textStyle: AppTextStyles.button,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: AppTextStyles.button,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF292929),
        contentTextStyle: AppTextStyles.body.copyWith(
          color: Colors.white,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
        linearTrackColor: AppColors.border,
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primary;
          }
          return Colors.white;
        }),
        checkColor: WidgetStateProperty.all(Colors.white),
        side: const BorderSide(color: AppColors.textMuted),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? AppColors.primary
              : AppColors.textMuted;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? AppColors.primarySoft
              : AppColors.border;
        }),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.dark(
        primary: AppColors.primary,
        onPrimary: Colors.white,
        surface: const Color(0xFF191919),
        onSurface: const Color(0xFFF1F1F1),
        error: AppColors.error,
      ),
    );
  }
}
