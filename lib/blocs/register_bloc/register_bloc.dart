// lib/blocs/register_bloc/register_bloc.dart

import 'package:bloc/bloc.dart';
import 'package:upcomes_tv_app/blocs/register_bloc/register_event.dart';
import 'package:upcomes_tv_app/blocs/register_bloc/register_state.dart';
import 'package:upcomes_tv_app/services/auth_service/auth_service.dart';

class RegisterBloc extends Bloc<RegisterEvent, RegisterState> {
  // ✅ 1. Define a private field to hold the AuthService instance
  final AuthService _authService;

  // ✅ 2. Require AuthService in the constructor
  RegisterBloc({required AuthService authService})
      : _authService = authService,
        super(const RegisterState()) {
    on<RegisterUsernameChanged>(_onUsernameChanged);
    on<RegisterEmailChanged>(_onEmailChanged);
    on<RegisterPasswordChanged>(_onPasswordChanged);
    on<RegisterConfirmPasswordChanged>(_onConfirmPasswordChanged);
    on<RegisterPasswordVisibilityToggled>(_onPasswordVisibilityToggled);
    on<RegisterConfirmPasswordVisibilityToggled>(_onConfirmPasswordVisibilityToggled);
    on<RegisterSubmitted>(_onRegisterSubmitted);
    on<TermsAcceptedToggled>(_onTermsAcceptedToggled);
    on<PrivacyPolicyAcceptedToggled>(_onPrivacyPolicyAcceptedToggled);
  }

  void _onUsernameChanged(RegisterUsernameChanged event, Emitter<RegisterState> emit) {
    emit(state.copyWith(username: event.username, status: RegisterStatus.initial));
  }

  void _onEmailChanged(RegisterEmailChanged event, Emitter<RegisterState> emit) {
    emit(state.copyWith(email: event.email, status: RegisterStatus.initial));
  }

  void _onPasswordChanged(RegisterPasswordChanged event, Emitter<RegisterState> emit) {
    emit(state.copyWith(password: event.password, status: RegisterStatus.initial));
  }

  void _onConfirmPasswordChanged(RegisterConfirmPasswordChanged event, Emitter<RegisterState> emit) {
    emit(state.copyWith(confirmPassword: event.confirmPassword, status: RegisterStatus.initial));
  }

  void _onPasswordVisibilityToggled(RegisterPasswordVisibilityToggled event, Emitter<RegisterState> emit) {
    emit(state.copyWith(isPasswordVisible: !state.isPasswordVisible));
  }

  void _onConfirmPasswordVisibilityToggled(RegisterConfirmPasswordVisibilityToggled event, Emitter<RegisterState> emit) {
    emit(state.copyWith(isConfirmPasswordVisible: !state.isConfirmPasswordVisible));
  }

  void _onTermsAcceptedToggled(TermsAcceptedToggled event, Emitter<RegisterState> emit) {
    emit(state.copyWith(termsAccepted: event.value));
  }

  void _onPrivacyPolicyAcceptedToggled(PrivacyPolicyAcceptedToggled event, Emitter<RegisterState> emit) {
    emit(state.copyWith(privacyPolicyAccepted: event.value));
  }

  Future<void> _onRegisterSubmitted(RegisterSubmitted event, Emitter<RegisterState> emit) async {
    // Basic validation
    if (state.username.isEmpty || state.email.isEmpty || state.password.isEmpty || state.confirmPassword.isEmpty) {
      emit(state.copyWith(errorMessage: 'Please fill in all fields.', status: RegisterStatus.failure));
      return;
    }

    if (state.password != state.confirmPassword) {
      emit(state.copyWith(errorMessage: 'Passwords do not match.', status: RegisterStatus.failure));
      return;
    }

    if (!state.termsAccepted || !state.privacyPolicyAccepted) {
      emit(state.copyWith(errorMessage: 'Please accept the terms and privacy policy.', status: RegisterStatus.failure));
      return;
    }

    emit(state.copyWith(status: RegisterStatus.loading));
    try {
      // 🚀 Corrected: Call the register function from the injected _authService
      final result = await _authService.register(state.username, state.email, state.password);
      
      if (result['success']) {
        emit(state.copyWith(status: RegisterStatus.success, errorMessage: result['message']));
      } else {
        // The auth_service now returns a message on failure
        emit(state.copyWith(
          status: RegisterStatus.failure,
          errorMessage: result['message'],
        ));
      }
    } catch (e) {
      // Handle network errors or other exceptions
      emit(state.copyWith(
        status: RegisterStatus.failure,
        errorMessage: 'Registration failed. Please check your network and try again.',
      ));
    }
  }
}