// lib/blocs/settings_bloc/settings_event.dart

import 'package:equatable/equatable.dart';

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object> get props => [];
}

// Event to load the initial user and subscription data
class LoadSettings extends SettingsEvent {}

// Event to update the user's profile information
class ProfileUpdated extends SettingsEvent {
  final String userName;
  final String userEmail;
  final String? profileImageUrl;

  const ProfileUpdated({
    required this.userName,
    required this.userEmail,
    this.profileImageUrl,
  });

  @override
  List<Object> get props => [userName, userEmail, profileImageUrl ?? ''];
}

// Event to trigger the logout process
class LogoutRequested extends SettingsEvent {}
