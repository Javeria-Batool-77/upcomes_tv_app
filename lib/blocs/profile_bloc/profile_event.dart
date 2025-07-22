// lib/blocs/profile_bloc/profile_event.dart

abstract class ProfileEvent {}

class UpdateProfile extends ProfileEvent {
  final String userName;
  final String userEmail; // kept, not used in service but useful in UI

  UpdateProfile({required this.userName, required this.userEmail});
}

class RequestPasswordReset extends ProfileEvent {
  final String email;
  RequestPasswordReset(this.email);
}
