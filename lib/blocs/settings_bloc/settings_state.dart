// lib/blocs/settings_bloc/settings_state.dart

import 'package:equatable/equatable.dart';

enum SettingsStatus { initial, loading, loaded, updated, error }

class SettingsState extends Equatable {
  final SettingsStatus status;
  final String userName;
  final String userEmail;
  final String? profileImageUrl;
  final String? errorMessage;

  const SettingsState({
    this.status = SettingsStatus.initial,
    this.userName = '',
    this.userEmail = '',
    this.profileImageUrl,
    this.errorMessage,
  });

  SettingsState copyWith({
    SettingsStatus? status,
    String? userName,
    String? userEmail,
    String? profileImageUrl,
    String? errorMessage,
  }) {
    return SettingsState(
      status: status ?? this.status,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        userName,
        userEmail,
        profileImageUrl,
        errorMessage,
      ];
}
