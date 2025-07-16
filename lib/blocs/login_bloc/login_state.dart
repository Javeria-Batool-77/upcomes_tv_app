// lib/blocs/login_bloc/login_state.dart

import 'package:equatable/equatable.dart';

enum LoginStatus { initial, loading, success, failure }

class LoginState extends Equatable {
  const LoginState({
    this.status = LoginStatus.initial,
    this.email = '',
    this.password = '',
    this.isPasswordVisible = false,
    this.errorMessage,
    this.userId, // ✅ Added userId field
    this.accessToken,
  });

  final LoginStatus status;
  final String email;
  final String password;
  final bool isPasswordVisible;
  final String? errorMessage;
  final String? userId; // ✅ userId
  final String? accessToken;

  LoginState copyWith({
    LoginStatus? status,
    String? email,
    String? password,
    bool? isPasswordVisible,
    String? errorMessage,
    String? userId, // ✅ Add userId here too
    String? accessToken,
  }) {
    return LoginState(
      status: status ?? this.status,
      email: email ?? this.email,
      password: password ?? this.password,
      isPasswordVisible: isPasswordVisible ?? this.isPasswordVisible,
      errorMessage: errorMessage,
      userId: userId ?? this.userId, 
       accessToken: accessToken ?? this.accessToken,
    );
  }

  @override
  List<Object?> get props =>
      [status, email, password, isPasswordVisible, errorMessage, userId, accessToken];
}
