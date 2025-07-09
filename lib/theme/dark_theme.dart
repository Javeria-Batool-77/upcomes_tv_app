// lib/theme/dark_theme.dart

import 'package:flutter/material.dart';

final ThemeData darkThemeData = ThemeData(
  brightness: Brightness.dark,
  primaryColor: Colors.green,
  // Define your color scheme for dark mode
  colorScheme: ColorScheme.fromSeed(
    seedColor: Colors.green,
    primary: Colors.green,
    onPrimary: Colors.white,
    secondary: Colors.yellow.shade700,
    onSecondary: Colors.black,
    surface: const Color(0xFF1E1E1E), // Dark background for cards, dialogs, etc. (replaces deprecated 'background')
    onSurface: Colors.white, // Text/icons on surface (replaces deprecated 'onBackground')
    error: Colors.red,
    onError: Colors.white,
    brightness: Brightness.dark,
  ),
  scaffoldBackgroundColor: Colors.black, // Default background for Scaffold
  canvasColor: Colors.black, // Default color for Material widgets (like BottomSheet background)

  // AppBar Theme for Dark Mode
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.black,
    foregroundColor: Colors.white,
    iconTheme: IconThemeData(color: Colors.white),
    titleTextStyle: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
    elevation: 0,
  ),

  // Bottom Navigation Bar Theme for Dark Mode
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    backgroundColor: Colors.black,
    selectedItemColor: Colors.green,
    unselectedItemColor: Colors.grey,
    type: BottomNavigationBarType.fixed,
    selectedLabelStyle: TextStyle(fontSize: 12),
    unselectedLabelStyle: TextStyle(fontSize: 12),
  ),

  // Text Theme: Define default text colors for dark mode
  textTheme: const TextTheme(
    displayLarge: TextStyle(color: Colors.white),
    displayMedium: TextStyle(color: Colors.white70),
    displaySmall: TextStyle(color: Colors.white54),
    headlineLarge: TextStyle(color: Colors.white),
    headlineMedium: TextStyle(color: Colors.white70),
    headlineSmall: TextStyle(color: Colors.white54),
    titleLarge: TextStyle(color: Colors.white),
    titleMedium: TextStyle(color: Colors.white70),
    titleSmall: TextStyle(color: Colors.white54),
    bodyLarge: TextStyle(color: Colors.white),
    bodyMedium: TextStyle(color: Colors.white70),
    bodySmall: TextStyle(color: Colors.white54),
    labelLarge: TextStyle(color: Colors.white),
    labelMedium: TextStyle(color: Colors.white70),
    labelSmall: TextStyle(color: Colors.white54),
  ),

  // Input Decoration Theme for TextFields (Dark Mode)
  inputDecorationTheme: InputDecorationTheme(
    fillColor: Colors.grey.shade900,
    filled: true,
    hintStyle: const TextStyle(color: Colors.grey),
    labelStyle: const TextStyle(color: Colors.white70),
    prefixIconColor: Colors.white70,
    suffixIconColor: Colors.white70,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.0),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.0),
      borderSide: const BorderSide(color: Colors.green, width: 2.0),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.0),
      borderSide: BorderSide.none,
    ),
  ),

  // Card Theme for Dark Mode
  cardTheme: CardThemeData(
    color: const Color(0xFF1E1E1E),
    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
  ),

  // Button Themes for Dark Mode
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: Colors.white,
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.green,
      foregroundColor: Colors.white,
      // Add textStyle here to control font properties
      textStyle: const TextStyle(
        fontSize: 16, // Adjust this value as needed
        fontWeight: FontWeight.bold,
      ),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: Colors.white,
      side: const BorderSide(color: Colors.grey),
    ),
  ),

  // Dialog Theme for Dark Mode
  dialogTheme: DialogThemeData(
    backgroundColor: const Color(0xFF1E1E1E),
    titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
    contentTextStyle: const TextStyle(color: Colors.white70),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
  ),

  // Icon Theme for general icons
  iconTheme: const IconThemeData(
    color: Colors.white,
  ),
);