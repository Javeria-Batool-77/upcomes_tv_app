// lib/blocs/register_bloc/register_state.dart

import 'package:equatable/equatable.dart';

enum RegisterStatus { initial, loading, success, failure }

class RegisterState extends Equatable {
  const RegisterState({
    this.username = '',
    this.status = RegisterStatus.initial,
    this.email = '',
    this.password = '',
    this.confirmPassword = '',
    this.isPasswordVisible = false,
    this.isConfirmPasswordVisible = false,
    this.termsAccepted = true, // Added this new field
    this.privacyPolicyAccepted = false, // Added this new field
    this.errorMessage,
  });

  final String username;
  final RegisterStatus status;
  final String email;
  final String password;
  final String confirmPassword;
  final bool isPasswordVisible;
  final bool isConfirmPasswordVisible;
  final bool termsAccepted; // New field
  final bool privacyPolicyAccepted; // New field
  final String? errorMessage;

  RegisterState copyWith({
    String? username,
    RegisterStatus? status,
    String? email,
    String? password,
    String? confirmPassword,
    bool? isPasswordVisible,
    bool? isConfirmPasswordVisible,
    bool? termsAccepted, // New field in copyWith
    bool? privacyPolicyAccepted, // New field in copyWith
    String? errorMessage,
  }) {
    return RegisterState(
      username: username ?? this.username,
      status: status ?? this.status,
      email: email ?? this.email,
      password: password ?? this.password,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      isPasswordVisible: isPasswordVisible ?? this.isPasswordVisible,
      isConfirmPasswordVisible: isConfirmPasswordVisible ?? this.isConfirmPasswordVisible,
      termsAccepted: termsAccepted ?? this.termsAccepted,
      privacyPolicyAccepted: privacyPolicyAccepted ?? this.privacyPolicyAccepted,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    username,
    status,
    email,
    password,
    confirmPassword,
    isPasswordVisible,
    isConfirmPasswordVisible,
    termsAccepted, // Added to props
    privacyPolicyAccepted, // Added to props
    errorMessage,
  ];
}