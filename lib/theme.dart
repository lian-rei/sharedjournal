import 'package:flutter/material.dart';

class AppTheme {
  // Color Palette - Light Mode
  static const Color parchmentWhite = Color(0xFFFEF9F3); // Off-white parchment
  static const Color warmBeige = Color(0xFFFAF3E0); // Warm beige background
  static const Color pageWhite = Color(0xFFFFFBF5); // Notebook page color
  static const Color softBorder = Color(0xFFE8D5C4); // Soft border/divider
  static const Color mutedTan = Color(0xFFD4A574); // Muted tan accent
  static const Color softSepia = Color(0xFFC9A887); // Soft sepia
  static const Color darkBrown = Color(0xFF4A3728); // Dark brown text
  static const Color mediumBrown = Color(0xFF6D5447); // Medium brown
  static const Color softGray = Color(0xFF9B8B7E); // Warm soft gray
  static const Color fadedInkBlue = Color(0xFF6B8E99); // Faded ink blue accent
  
  // Dark Mode Colors
  static const Color espressoBrown = Color(0xFF3E2723); // Deep espresso brown
  static const Color darkWarmBrown = Color(0xFF5D4037); // Dark warm brown for surfaces
  static const Color warmOffWhite = Color(0xFFEADDC9); // Warm off-white text
  static const Color darkPageBrown = Color(0xFF4A3728); // Slightly lighter for "paper" effect
  
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: warmBeige,
      fontFamily: 'Georgia', // Serif font for readable body text
      
      colorScheme: const ColorScheme.light(
        primary: mutedTan,
        secondary: softSepia,
        surface: pageWhite,
        background: warmBeige,
        onBackground: darkBrown,
        onSurface: darkBrown,
        tertiary: fadedInkBlue,
      ),
      
      // Typography
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w600,
          color: darkBrown,
          fontFamily: 'Georgia',
          letterSpacing: 0.5,
        ),
        displayMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w600,
          color: darkBrown,
          fontFamily: 'Georgia',
        ),
        displaySmall: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: darkBrown,
          fontFamily: 'Georgia',
        ),
        headlineMedium: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: darkBrown,
          fontFamily: 'Georgia',
        ),
        headlineSmall: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: mediumBrown,
          fontFamily: 'Georgia',
        ),
        titleLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: darkBrown,
          fontFamily: 'Georgia',
        ),
        titleMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: mediumBrown,
          fontFamily: 'Georgia',
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          color: darkBrown,
          fontFamily: 'Georgia',
          height: 1.6, // Generous line spacing
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: darkBrown,
          fontFamily: 'Georgia',
          height: 1.5,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          color: softGray,
          fontFamily: 'Georgia',
        ),
      ),
      
      // Elevated Button
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: mutedTan,
          foregroundColor: parchmentWhite,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          elevation: 4,
          shadowColor: Colors.black.withOpacity(0.15),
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
          foregroundColor: mutedTan,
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
          foregroundColor: mutedTan,
          side: const BorderSide(color: softBorder, width: 1.5),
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
        fillColor: pageWhite,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: softBorder, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: softBorder, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: mutedTan, width: 2),
        ),
        labelStyle: const TextStyle(
          color: softGray,
          fontFamily: 'Georgia',
          fontSize: 14,
        ),
        hintStyle: TextStyle(
          color: softGray.withOpacity(0.7),
          fontFamily: 'Georgia',
        ),
      ),
      
      // App Bar
      appBarTheme: AppBarTheme(
        backgroundColor: warmBeige,
        elevation: 0,
        scrolledUnderElevation: 2,
        shadowColor: Colors.black.withOpacity(0.1),
        centerTitle: false,
        titleTextStyle: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: darkBrown,
          fontFamily: 'Georgia',
        ),
        iconTheme: const IconThemeData(color: mutedTan),
      ),
      
      // Bottom Navigation Bar
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: parchmentWhite,
        selectedItemColor: mutedTan,
        unselectedItemColor: softGray,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
      ),
      
      // Cards
      cardTheme: CardTheme(
        color: pageWhite,
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: softBorder, width: 0.5),
        ),
      ),
      
      // Divider
      dividerTheme: const DividerThemeData(
        color: softBorder,
        thickness: 0.8,
      ),
    );
  }
  
  // Color aliases for backward compatibility
  static const Color primaryBrown = mutedTan;
  static const Color secondaryBrown = softSepia;
  static const Color backgroundBeige = warmBeige;
  static const Color cardBeige = pageWhite;
  static const Color accentBeige = softBorder;
  static const Color accentTan = mutedTan;
  static const Color textDark = darkBrown;
  static const Color textMedium = mediumBrown;
  static const Color textLight = softGray;
  static const Color borderSoft = softBorder;
  static const Color primaryWarm = mutedTan;
  static const Color backgroundCream = warmBeige;
  static const Color cardCream = pageWhite;
  static const Color accentPeach = softBorder;
}