// lib/screens/about_screen.dart

import 'package:flutter/material.dart';
// It's generally better to pass mq as a parameter or get it directly
// within the widget rather than relying on a global variable from main.dart.
// For now, I'll keep the existing mq line but recommend future refactoring
// to remove reliance on global variables for MediaQuery.
import 'package:upcomes_tv_app/main.dart'; 

// Import the reusable SettingsOptionTile
import 'package:upcomes_tv_app/widgets/settings_screen_widgets/settings_option_tile.dart';


class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    mq = MediaQuery.of(context).size; // Using the global mq from main.dart

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        // AppBar background color should be handled by the ThemeData.appBarTheme in main.dart
        // If not explicitly set there, it defaults to colorScheme.surface or primary.
        // You might want to explicitly set it in your theme definition if you need a specific color.

        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            // Use theme's icon color for the back button
            color: Theme.of(context).iconTheme.color, // REPLACED HARDCODED COLOR
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'About',
            style: TextStyle(
              // Use theme's primary color for the AppBar title (consistent with your app's branding)
              color: Theme.of(context).colorScheme.primary, // REPLACED HARDCODED COLOR
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: mq.width * 0.04),
            child: Image.asset(
              'assets/images/adaptive_logo_icon.png',
              height: mq.height * 0.06,
              width: mq.width * 0.14,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: mq.height * 0.02),

            SettingsOptionTile(
              icon: Icons.info_outline, // Added icon for About Us
              title: 'About Us',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('About Us tapped!')),
                );
              },
            ),
            SettingsOptionTile(
              icon: Icons.privacy_tip_outlined, // Added icon for Privacy Policy
              title: 'Privacy Policy',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Privacy Policy tapped!')),
                );
              },
            ),
            SettingsOptionTile(
              icon: Icons.description_outlined, // Added icon for Terms of Service
              title: 'Terms of Service',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Terms of Service tapped!')),
                );
              },
            ),
            SettingsOptionTile(
              icon: Icons.help_outline, // Added icon for Help/FAQ
              title: 'Help/FAQ',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Help/FAQ tapped!')),
                );
              },
            ),
            SettingsOptionTile(
              icon: Icons.contact_support_outlined, // Added icon for Contact Us
              title: 'Contact Us',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Contact Us tapped!')),
                );
              },
            ),
            SizedBox(height: mq.height * 0.02),
          ],
        ),
      ),
    );
  }
}