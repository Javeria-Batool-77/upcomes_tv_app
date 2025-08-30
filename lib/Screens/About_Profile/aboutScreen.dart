// lib/screens/about_screen.dart

import 'package:flutter/material.dart';
import 'package:upcomes_tv_app/main.dart'; // Keeping for mq, but noted for refactoring.

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  // Reusable card style for content sections
  Widget _buildContentCard({required String title, required Widget content, required BuildContext context}) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      color: Theme.of(context).cardColor, // Use theme's card color
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.secondary, // Highlight title color
              ),
            ),
            const Divider(height: 16, thickness: 1),
            content,
          ],
        ),
      ),
    );
  }

  // Helper for consistent bullet point style
  Widget _buildBulletPoint(String text, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.circle, size: 8, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, textAlign: TextAlign.justify),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Note: It's better practice to use MediaQuery.of(context).size directly
    final size = MediaQuery.of(context).size;
    mq = size; // Keeping this line to prevent crashes if 'mq' is used elsewhere.

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: Theme.of(context).iconTheme.color,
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
              color: Theme.of(context).colorScheme.primary,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: size.width * 0.04),
            child: Image.asset(
              'assets/images/adaptive_logo_icon.png',
              height: size.height * 0.06,
              width: size.width * 0.14,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: size.height * 0.01),

            // ----------------------------------------------------
            // 1. ABOUT US
            // ----------------------------------------------------
            _buildContentCard(
              context: context,
              title: 'About Upcomes TV App',
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Upcomes TV is your modern gateway to digital entertainment, offering a seamless streaming experience for **Live TV, Movies, and Series**.',
                    textAlign: TextAlign.justify,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Our platform is designed for high performance, featuring fast content loading, intuitive navigation, and reliable playback, ensuring you never miss a moment of your favorite shows and channels.',
                    textAlign: TextAlign.justify,
                  ),
                ],
              ),
            ),
            
            // ----------------------------------------------------
            // 2. PROJECT CREATOR / ACKNOWLEDGEMENT (FIXED)
            // ----------------------------------------------------
            _buildContentCard(
              context: context,
              title: 'Development Acknowledgement',
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'This application was developed as a Final Year Project (FYP) demonstrating advanced Flutter framework capabilities for cross-platform entertainment delivery.',
                    textAlign: TextAlign.justify,
                  ),
                  const SizedBox(height: 10),

                  // FIX: Use RichText for Lead Developer
                  RichText(
                    text: TextSpan(
                      style: Theme.of(context).textTheme.bodyLarge,
                      children: [
                        const TextSpan(text: 'Lead Developer: '),
                        TextSpan(
                          text: 'Javeria Batool',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary, // Highlight Lead Developer
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 5),

                  // ADDED: Co-Contributors using RichText
                  RichText(
                    text: TextSpan(
                      style: Theme.of(context).textTheme.bodyLarge,
                      children: const [
                        TextSpan(text: 'Co-Contributors: '),
                        TextSpan(
                          text: 'Fatima Anjum, Nemrah Shoaib', // <<< REMEMBER TO REPLACE THESE NAMES
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 5),


                  // FIX: Use RichText for Supervisor
                  RichText(
                    text: TextSpan(
                      style: Theme.of(context).textTheme.bodyLarge,
                      children: const [
                        TextSpan(text: 'Supervisor: '),
                        TextSpan(
                          text: 'Dr. Awais Qasim',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 5),

                  Text(
                    'Dedication: This effort represents my commitment to quality software development and is the culmination of extensive work to bring this vision to life.',
                    textAlign: TextAlign.justify,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),

            // ----------------------------------------------------
            // 3. PRIVACY POLICY (Key points only)
            // ----------------------------------------------------
            _buildContentCard(
              context: context,
              title: 'Privacy Policy Summary',
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Last Updated: October 2025',
                    style: TextStyle(fontStyle: FontStyle.italic, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  _buildBulletPoint('We collect your User ID and Email solely for account management and content personalization.', context),
                  _buildBulletPoint('We do not share personally identifiable information with third parties for marketing purposes.', context),
                  _buildBulletPoint('Usage data (e.g., streaming history, content popularity) is collected to improve service quality and features.', context),
                ],
              ),
            ),

            // ----------------------------------------------------
            // 4. TERMS OF SERVICE (Key points only)
            // ----------------------------------------------------
            _buildContentCard(
              context: context,
              title: 'Terms of Service',
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildBulletPoint('Content Access: Access is granted based on a valid subscription plan.', context),
                  _buildBulletPoint('Usage Restrictions: Commercial use, unauthorized sharing, and reverse-engineering the application are strictly prohibited.', context),
                  _buildBulletPoint('Service Changes: We reserve the right to modify or discontinue any part of the service with or without notice.', context),
                ],
              ),
            ),
            
            SizedBox(height: size.height * 0.04), // Final spacing
          ],
        ),
      ),
    );
  }
}