// lib/screens/settings_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upcomes_tv_app/Screens/About_Profile/aboutScreen.dart';
import 'package:upcomes_tv_app/Screens/Login_Signup/loginScreen.dart';
import 'package:upcomes_tv_app/main.dart';
import 'package:upcomes_tv_app/screens/About_Profile/editProfileScreen.dart';
import 'package:upcomes_tv_app/Screens/About_Profile/subscriptionDetailScreen.dart';
import 'package:upcomes_tv_app/widgets/settings_screen_widgets/settings_profile_section.dart';
import 'package:upcomes_tv_app/widgets/settings_screen_widgets/settings_option_tile.dart';
import 'package:upcomes_tv_app/widgets/dialogs_and_sheets/theme_selection_bottom_sheet.dart';
import 'package:upcomes_tv_app/blocs/settings_bloc/settings_bloc.dart';
import 'package:upcomes_tv_app/blocs/settings_bloc/settings_event.dart';
import 'package:upcomes_tv_app/blocs/settings_bloc/settings_state.dart';
import 'package:upcomes_tv_app/blocs/login_bloc/login_bloc.dart';
import 'package:upcomes_tv_app/blocs/subscription_bloc/subscription_bloc.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  _SettingScreenState createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  @override
  void initState() {
    super.initState();
    context.read<SettingsBloc>().add(LoadSettings());
  }

  void _navigateToEditProfile(SettingsState state) async {
    final updatedData = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(
          currentUserName: state.userName,
          currentUserEmail: state.userEmail,
        ),
      ),
    );

    if (updatedData != null && updatedData is Map<String, dynamic>) {
      context.read<SettingsBloc>().add(ProfileUpdated(
        userName: updatedData['userName'] ?? state.userName,
        userEmail: updatedData['userEmail'] ?? state.userEmail,
      ));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile refreshed with new data!')),
      );
    }
  }

  void _showContentUpdateDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).dialogTheme.backgroundColor,
          title: Text(
            'Content Update',
            style: Theme.of(context).dialogTheme.titleTextStyle,
          ),
          content: Text(
            'Request for latest content has been sent. Content will be updated shortly.',
            style: Theme.of(context).dialogTheme.contentTextStyle,
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); 
              },
              child: Text(
                'OK',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Theme.of(context).colorScheme.primary, 
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showLogoutConfirmationDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).dialogTheme.backgroundColor,
          title: Text(
            'Logout',
            style: Theme.of(context).dialogTheme.titleTextStyle,
          ),
          content: Text(
            'Are you sure you want to logout?',
            style: Theme.of(context).dialogTheme.contentTextStyle,
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'Cancel',
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Logging out...')),
                );
                context.read<SettingsBloc>().add(LogoutRequested());

                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (Route<dynamic> route) => false,
                );
              },
              child: Text(
                'Yes',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    mq = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Settings',
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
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
      body: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          if (state.status == SettingsStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == SettingsStatus.error) {
            return Center(child: Text(state.errorMessage ?? 'An error occurred.'));
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: mq.height * 0.02),

                SettingsProfileSection(
                  userName: state.userName,
                  userEmail: state.userEmail,
                  onEditPressed: () => _navigateToEditProfile(state),
                ),

                Divider(
                  color: Theme.of(context).dividerColor,
                  height: mq.height * 0.04,
                  thickness: 0.5,
                ),

                SettingsOptionTile(
                  icon: Icons.brightness_6,
                  title: 'Theme',
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: false,
                      backgroundColor: Colors.transparent,
                      builder: (context) {
                        return const ThemeSelectionBottomSheet();
                      },
                    );
                  },
                ),
                SettingsOptionTile(
                  icon: Icons.credit_card,
                  title: 'Subscription',
                  onTap: () {
                    final loginState = context.read<LoginBloc>().state;
                    final userId = loginState.userId;

                    if (userId == null || userId.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("User not logged in!")),
                      );
                      return;
                    }

                    context.read<SubscriptionBloc>().add(LoadSubscription());

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SubscriptionDetailScreen(),
                      ),
                    );
                  },
                ),

                SettingsOptionTile(
                  icon: Icons.live_tv,
                  title: 'Electronic Program Guide(EPG)',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AboutScreen(),
                      ),
                    );
                  },
                ),

                SettingsOptionTile(
                  icon: Icons.sync,
                  title: 'Update Content',
                  onTap: _showContentUpdateDialog,
                ),

                SettingsOptionTile(
                  icon: Icons.info_outline,
                  title: 'About',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AboutScreen(),
                      ),
                    );
                  },
                ),
                SettingsOptionTile(
                  icon: Icons.logout,
                  title: 'Logout',
                  isDestructive: true,
                  onTap: _showLogoutConfirmationDialog,
                ),
                SizedBox(height: mq.height * 0.02),
              ],
            ),
          );
        },
      ),
    );
  }
}
