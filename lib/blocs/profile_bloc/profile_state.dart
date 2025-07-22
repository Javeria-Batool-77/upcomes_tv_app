// lib/blocs/profile_bloc/profile_state.dart

enum ProfileStatus { initial, loading, updated, passwordReset, error }

class ProfileState {
  final ProfileStatus status;
  final String? errorMessage;

  const ProfileState({
    this.status = ProfileStatus.initial,
    this.errorMessage,
  });

  ProfileState copyWith({
    ProfileStatus? status,
    String? errorMessage,
  }) {
    return ProfileState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
