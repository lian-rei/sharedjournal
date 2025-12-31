import 'package:flutter/material.dart';
import '../theme.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;

  ThemeData get theme => _isDarkMode ? _darkTheme : AppTheme.theme;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  static ThemeData get _darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppTheme.espressoBrown,
      fontFamily: 'Georgia',
      colorScheme: const ColorScheme.dark(
        primary: AppTheme.softSepia,
        secondary: AppTheme.mutedTan,
        surface: AppTheme.darkPageBrown,
        background: AppTheme.espressoBrown,
        onBackground: AppTheme.warmOffWhite,
        onSurface: AppTheme.warmOffWhite,
        tertiary: AppTheme.fadedInkBlue,
      ),
      
      // Typography with warm tones
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w600,
          color: AppTheme.warmOffWhite,
          fontFamily: 'Georgia',
          letterSpacing: 0.5,
        ),
        displayMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w600,
          color: AppTheme.warmOffWhite,
          fontFamily: 'Georgia',
        ),
        displaySmall: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: AppTheme.warmOffWhite,
          fontFamily: 'Georgia',
        ),
        headlineMedium: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppTheme.warmOffWhite,
          fontFamily: 'Georgia',
        ),
        headlineSmall: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppTheme.softSepia,
          fontFamily: 'Georgia',
        ),
        titleLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppTheme.warmOffWhite,
          fontFamily: 'Georgia',
        ),
        titleMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: AppTheme.softSepia,
          fontFamily: 'Georgia',
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          color: AppTheme.warmOffWhite,
          fontFamily: 'Georgia',
          height: 1.6,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: AppTheme.warmOffWhite,
          fontFamily: 'Georgia',
          height: 1.5,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          color: AppTheme.softSepia,
          fontFamily: 'Georgia',
        ),
      ),
      
      // Elevated Button - tactile, warm browns
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.softSepia,
          foregroundColor: AppTheme.espressoBrown,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          elevation: 6,
          shadowColor: Colors.black.withOpacity(0.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            fontFamily: 'Georgia',
            letterSpacing: 0.3,
          ),
        ),
      ),
      
      // Text Button
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppTheme.softSepia,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          textStyle: const TextStyle(
            fontSize: 14,
            fontFamily: 'Georgia',
            letterSpacing: 0.3,
          ),
        ),
      ),
      
      // Outlined Button
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppTheme.softSepia,
          side: const BorderSide(color: AppTheme.softSepia, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontFamily: 'Georgia',
          ),
        ),
      ),
      
      // Input Decoration
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppTheme.darkWarmBrown,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppTheme.softSepia, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppTheme.softSepia, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppTheme.mutedTan, width: 2),
        ),
        labelStyle: const TextStyle(
          color: AppTheme.softSepia,
          fontFamily: 'Georgia',
          fontSize: 14,
        ),
        hintStyle: TextStyle(
          color: AppTheme.softSepia.withOpacity(0.6),
          fontFamily: 'Georgia',
        ),
      ),
      
      // App Bar - warm brown tones
      appBarTheme: AppBarTheme(
        backgroundColor: AppTheme.darkWarmBrown,
        elevation: 0,
        scrolledUnderElevation: 2,
        shadowColor: Colors.black.withOpacity(0.3),
        centerTitle: false,
        titleTextStyle: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppTheme.warmOffWhite,
          fontFamily: 'Georgia',
        ),
        iconTheme: const IconThemeData(color: AppTheme.softSepia),
      ),
      
      // Bottom Navigation Bar
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppTheme.darkWarmBrown,
        selectedItemColor: AppTheme.softSepia,
        unselectedItemColor: AppTheme.softSepia,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
      ),
      
      // Cards - keep notebook paper effect
      cardTheme: CardTheme(
        color: AppTheme.darkPageBrown,
        elevation: 4,
        shadowColor: Colors.black.withOpacity(0.3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(
            color: AppTheme.softSepia.withOpacity(0.3),
            width: 0.5,
          ),
        ),
      ),
      
      // Divider
      dividerTheme: DividerThemeData(
        color: AppTheme.softSepia.withOpacity(0.3),
        thickness: 0.8,
      ),
    );
  }
}