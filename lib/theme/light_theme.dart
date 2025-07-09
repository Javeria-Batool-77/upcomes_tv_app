// lib/theme/light_theme.dart

import 'package:flutter/material.dart';

final ThemeData lightThemeData = ThemeData(
  brightness: Brightness.light,
  primaryColor: Colors.green,
  // Define your color scheme for light mode
  colorScheme: ColorScheme.fromSeed(
    seedColor: Colors.green,
    primary: Colors.green, // Primary interactive color
    onPrimary: Colors.white, // Text/icons on primary color
    secondary: Colors.yellow.shade700, // Accent color for some elements (like search icon)
    onSecondary: Colors.black, // Text/icons on secondary color
    surface: Colors.white, // Default background for cards, dialogs, etc. (replaces deprecated 'background')
    onSurface: Colors.black, // Text/icons on surface (replaces deprecated 'onBackground')
    error: Colors.red,
    onError: Colors.white,
    brightness: Brightness.light,
  ),
  scaffoldBackgroundColor: Colors.white, // Default background for Scaffold
  canvasColor: Colors.white, // Default color for Material widgets (like BottomSheet background)

  // AppBar Theme for Light Mode
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.white,
    foregroundColor: Colors.black, // Default color for AppBar text/icons
    iconTheme: IconThemeData(color: Colors.black),
    titleTextStyle: TextStyle(color: Colors.black, fontSize: 24, fontWeight: FontWeight.bold),
    elevation: 0,
  ),

  // Bottom Navigation Bar Theme for Light Mode
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    backgroundColor: Colors.white,
    selectedItemColor: Colors.green,
    unselectedItemColor: Colors.grey,
    type: BottomNavigationBarType.fixed,
    selectedLabelStyle: TextStyle(fontSize: 12),
    unselectedLabelStyle: TextStyle(fontSize: 12),
  ),

  // Text Theme: Define default text colors for light mode
  textTheme: const TextTheme(
    displayLarge: TextStyle(color: Colors.black),
    displayMedium: TextStyle(color: Colors.black87),
    displaySmall: TextStyle(color: Colors.black54),
    headlineLarge: TextStyle(color: Colors.black),
    headlineMedium: TextStyle(color: Colors.black87),
    headlineSmall: TextStyle(color: Colors.black54),
    titleLarge: TextStyle(color: Colors.black),
    titleMedium: TextStyle(color: Colors.black87),
    titleSmall: TextStyle(color: Colors.black54),
    bodyLarge: TextStyle(color: Colors.black),
    bodyMedium: TextStyle(color: Colors.black87),
    bodySmall: TextStyle(color: Colors.black54),
    labelLarge: TextStyle(color: Colors.black),
    labelMedium: TextStyle(color: Colors.black87),
    labelSmall: TextStyle(color: Colors.black54),
  ),

  // Input Decoration Theme for TextFields (Light Mode)
  inputDecorationTheme: InputDecorationTheme(
    fillColor: Colors.grey.shade200,
    filled: true,
    hintStyle: const TextStyle(color: Colors.grey),
    labelStyle: const TextStyle(color: Colors.black54),
    prefixIconColor: Colors.black54,
    suffixIconColor: Colors.black54,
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

  // Card Theme for Light Mode
  cardTheme: CardThemeData(
    color: Colors.white,
    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
  ),

  // Button Themes for Light Mode
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: Colors.black,
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.green,
      foregroundColor: Colors.white,
      textStyle: const TextStyle(
        fontSize: 16, // Adjust this value as needed
        fontWeight: FontWeight.bold,
      ),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: Colors.black,
      side: const BorderSide(color: Colors.grey),
    ),
  ),

  // Dialog Theme for Light Mode
  dialogTheme: DialogThemeData(
    backgroundColor: Colors.white,
    titleTextStyle: const TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.bold),
    contentTextStyle: const TextStyle(color: Colors.black87),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
  ),

  // Icon Theme for general icons
  iconTheme: const IconThemeData(
    color: Colors.black,
  ),
);