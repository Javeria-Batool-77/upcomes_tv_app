// lib/widgets/theme_selection_bottom_sheet.dart

import 'package:flutter/material.dart';
import 'package:upcomes_tv_app/theme/theme_manager.dart';
import 'package:provider/provider.dart';

class ThemeSelectionBottomSheet extends StatelessWidget {
  const ThemeSelectionBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final themeManager = Provider.of<ThemeManager>(context); // Access ThemeManager
    final currentThemeMode = themeManager.themeMode; // Get current theme mode

    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        // Use theme's surface color for the bottom sheet background (better than scaffoldBackgroundColor here)
        color: Theme.of(context).colorScheme.surface, // REPLACED HARDCODED COLOR
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // Make column take minimum height
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Select Theme',
                style: TextStyle(
                  // Use theme's onSurface color for titles
                  color: Theme.of(context).colorScheme.onSurface, // REPLACED HARDCODED COLOR
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                // Use theme's icon color
                icon: Icon(Icons.close, color: Theme.of(context).iconTheme.color), // REPLACED HARDCODED COLOR
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Light Mode Option
          ListTile(
            title: Text(
              'Light',
              style: TextStyle(
                  color: Theme.of(context).textTheme.bodyMedium?.color), // Using theme's body text color
            ),
            leading: Radio<ThemeMode>(
              value: ThemeMode.light,
              groupValue: currentThemeMode,
              onChanged: (ThemeMode? mode) {
                if (mode != null) {
                  themeManager.setThemeMode(mode);
                  Navigator.pop(context); // Dismiss after selection
                }
              },
              activeColor: Theme.of(context).colorScheme.primary, // REPLACED HARDCODED COLOR
            ),
          ),
          // Dark Mode Option
          ListTile(
            title: Text(
              'Dark',
              style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color),
            ),
            leading: Radio<ThemeMode>(
              value: ThemeMode.dark,
              groupValue: currentThemeMode,
              onChanged: (ThemeMode? mode) {
                if (mode != null) {
                  themeManager.setThemeMode(mode);
                  Navigator.pop(context);
                }
              },
              activeColor: Theme.of(context).colorScheme.primary, // REPLACED HARDCODED COLOR
            ),
          ),
          // System Default Option
          ListTile(
            title: Text(
              'System Default',
              style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color),
            ),
            leading: Radio<ThemeMode>(
              value: ThemeMode.system,
              groupValue: currentThemeMode,
              onChanged: (ThemeMode? mode) {
                if (mode != null) {
                  themeManager.setThemeMode(mode);
                  Navigator.pop(context);
                }
              },
              activeColor: Theme.of(context).colorScheme.primary, // REPLACED HARDCODED COLOR
            ),
          ),
        ],
      ),
    );
  }
}