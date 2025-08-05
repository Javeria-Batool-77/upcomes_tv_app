// lib/widgets/settings_profile_section.dart

import 'package:flutter/material.dart';

class SettingsProfileSection extends StatelessWidget {
  final String userName;
  final String userEmail;
  // Removed final String? profileImageUrl;
  final VoidCallback onEditPressed;

  const SettingsProfileSection({
    super.key,
    required this.userName,
    required this.userEmail,
    required this.onEditPressed,
  });

  @override
  Widget build(BuildContext context) {
    final Size mq = MediaQuery.of(context).size;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: mq.width * 0.05, vertical: mq.height * 0.02),
      child: Row(
        children: [
          // Profile Picture
          CircleAvatar(
            radius: mq.width * 0.08,
            backgroundColor: Theme.of(context).colorScheme.onSurface.withAlpha((255 * 0.15).round()),
            child: Icon(
              Icons.person,
              size: mq.width * 0.1,
              color: Theme.of(context).iconTheme.color,
            ),
          ),
          SizedBox(width: mq.width * 0.04),

          // Username and Email
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  userName,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: mq.width * 0.05,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  userEmail,
                  style: TextStyle(
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                    fontSize: mq.width * 0.035,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          // Edit Button
          IconButton(
            icon: Icon(
              Icons.edit,
              color: Theme.of(context).colorScheme.primary,
              size: mq.width * 0.06,
            ),
            onPressed: onEditPressed,
            tooltip: 'Edit Profile',
          ),
        ],
      ),
    );
  }
}