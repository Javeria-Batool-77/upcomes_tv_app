// lib/blocs/profile_bloc/profile_bloc.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upcomes_tv_app/blocs/profile_bloc/profile_event.dart';
import 'package:upcomes_tv_app/blocs/profile_bloc/profile_state.dart';
import 'package:upcomes_tv_app/services/auth_service/profile_service.dart';
import 'package:upcomes_tv_app/services/auth_service/forget_password_service.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileService profileService;
  final ForgetPasswordService forgetPasswordService;

  ProfileBloc({
    required this.profileService,
    required this.forgetPasswordService,
  }) : super(const ProfileState()) {
    on<UpdateProfile>(_onUpdateProfile);
    on<RequestPasswordReset>(_onRequestPasswordReset);
  }

  /// Update profile (username only)
  Future<void> _onUpdateProfile(
    UpdateProfile event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(status: ProfileStatus.loading));
    try {
      final response = await profileService.updateProfile(
        name: event.userName,
      );

      if (response != null) {
        emit(state.copyWith(status: ProfileStatus.updated));
      } else {
        emit(state.copyWith(
          status: ProfileStatus.error,
          errorMessage: 'Profile update failed',
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        status: ProfileStatus.error,
        errorMessage: 'Error updating profile: $e',
      ));
    }
  }

  /// Request password reset (via email link)
  Future<void> _onRequestPasswordReset(
    RequestPasswordReset event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(status: ProfileStatus.loading));
    try {
      await forgetPasswordService.requestPasswordReset(event.email);

      emit(state.copyWith(status: ProfileStatus.passwordReset));
    } catch (e) {
      emit(state.copyWith(
        status: ProfileStatus.error,
        errorMessage: 'Error requesting password reset: $e',
      ));
    }
  }
}
