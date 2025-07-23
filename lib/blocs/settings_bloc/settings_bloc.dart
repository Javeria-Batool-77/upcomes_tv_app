// lib/blocs/settings_bloc/settings_bloc.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upcomes_tv_app/blocs/settings_bloc/settings_event.dart';
import 'package:upcomes_tv_app/blocs/settings_bloc/settings_state.dart';
import 'package:upcomes_tv_app/services/auth_service/profile_service.dart';
import 'package:upcomes_tv_app/services/auth_service/auth_service.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final ProfileService profileService;
  final AuthService authService;

  SettingsBloc({
    required this.profileService,
    required this.authService,
  }) : super(const SettingsState()) {
    on<LoadSettings>(_onLoadSettings);
    on<LogoutRequested>(_onLogoutRequested);
    on<ProfileUpdated>(_onProfileUpdated); // ✅ added handler
  }

  /// Load profile info from backend
  Future<void> _onLoadSettings(
    LoadSettings event,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(status: SettingsStatus.loading));
    try {
      final profile = await profileService.getProfile();

      if (profile == null) {
        emit(state.copyWith(
          status: SettingsStatus.error,
          errorMessage: 'Failed to load profile.',
        ));
        return;
      }

      emit(state.copyWith(
        status: SettingsStatus.loaded,
        userName: profile['name'] ?? 'Unknown',
        userEmail: profile['email'] ?? '',
        profileImageUrl:
            'https://www.gravatar.com/avatar/?d=retro', // default avatar
      ));
    } catch (e) {
      emit(state.copyWith(
        status: SettingsStatus.error,
        errorMessage: 'Failed to load settings: $e',
      ));
    }
  }

  /// Handle logout
  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(status: SettingsStatus.loading));
    try {
      await authService.logout();
      emit(const SettingsState()); // reset state
    } catch (e) {
      emit(state.copyWith(
        status: SettingsStatus.error,
        errorMessage: 'Logout failed: $e',
      ));
    }
  }

  /// ✅ Handle profile update (only username can change)
  Future<void> _onProfileUpdated(
    ProfileUpdated event,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(
      status: SettingsStatus.updated,
      userName: event.userName,
      // userEmail stays unchanged
      profileImageUrl: event.profileImageUrl ?? state.profileImageUrl,
    ));
  }
}
