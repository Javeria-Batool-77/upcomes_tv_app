// lib/widgets/settings_option_tile.dart

import 'package:flutter/material.dart';

class SettingsOptionTile extends StatelessWidget {
  final IconData? icon; // Optional icon
  final String title;
  final VoidCallback onTap;
  final bool isDestructive; // Use this only when needed for red color

  const SettingsOptionTile({
    super.key,
    this.icon,
    required this.title,
    required this.onTap,
    this.isDestructive = false, // Default to false
  });

  @override
  Widget build(BuildContext context) {
    final Size mq = MediaQuery.of(context).size;

    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.symmetric(horizontal: mq.width * 0.05),
          leading: icon != null // Only show leading icon if provided
              ? Icon(
                  icon,
                  // Use theme's error color if destructive, otherwise primary color
                  color: isDestructive
                      ? Theme.of(context).colorScheme.error // REPLACED HARDCODED COLOR
                      : Theme.of(context).colorScheme.primary, // REPLACED HARDCODED COLOR
                  size: mq.width * 0.06,
                )
              : null, // No leading widget if icon is null
          title: Text(
            title,
            style: TextStyle(
              // Use theme's error color if destructive, otherwise theme's onSurface color
              color: isDestructive
                  ? Theme.of(context).colorScheme.error // REPLACED HARDCODED COLOR
                  : Theme.of(context).colorScheme.onSurface, // REPLACED HARDCODED COLOR
              fontSize: mq.width * 0.045,
            ),
          ),
          trailing: Icon(
            Icons.arrow_forward_ios,
            // Use theme's icon color, possibly with a slight opacity for muted look
            color: Theme.of(context).iconTheme.color?.withAlpha((255 * 0.7).round()), // REPLACED HARDCODED COLOR + DEPRECATION FIX
            size: mq.width * 0.04,
          ),
          onTap: onTap,
          tileColor: Colors.transparent, // Keep as transparent so background theme applies
          // Use theme's onSurface color for hover effect with low opacity
          hoverColor: Theme.of(context).colorScheme.onSurface.withAlpha((255 * 0.05).round()), // REPLACED HARDCODED COLOR + DEPRECATION FIX
        ),
        // Divider is always present at the bottom of the tile as per your "About" sketch
        Divider(
          // Use theme's divider color for consistency
          color: Theme.of(context).dividerColor, // REPLACED HARDCODED COLOR
          height: 1, // Minimal height for the divider
          thickness: 0.5,
          indent: mq.width * 0.05, // Indent to align with text
          endIndent: mq.width * 0.05,
        ),
      ],
    );
  }
}