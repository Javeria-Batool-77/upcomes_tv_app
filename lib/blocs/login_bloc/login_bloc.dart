// lib/blocs/login_bloc/login_bloc.dart
import 'package:bloc/bloc.dart';
import 'package:upcomes_tv_app/blocs/login_bloc/login_event.dart';
import 'package:upcomes_tv_app/blocs/login_bloc/login_state.dart';
import 'package:upcomes_tv_app/services/auth_service/auth_service.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final AuthService _authService;

  LoginBloc({required AuthService authService})
      : _authService = authService,
        super(const LoginState()) {
    on<LoginEmailChanged>(_onEmailChanged);
    on<LoginPasswordChanged>(_onPasswordChanged);
    on<LoginSubmitted>(_onLoginSubmitted);
    on<LoginPasswordVisibilityToggled>(_onPasswordVisibilityToggled);
  }

  void _onEmailChanged(LoginEmailChanged event, Emitter<LoginState> emit) {
    emit(state.copyWith(email: event.email));
  }

  void _onPasswordChanged(LoginPasswordChanged event, Emitter<LoginState> emit) {
    emit(state.copyWith(password: event.password));
  }

  void _onPasswordVisibilityToggled(
      LoginPasswordVisibilityToggled event, Emitter<LoginState> emit) {
    emit(state.copyWith(isPasswordVisible: !state.isPasswordVisible));
  }

  Future<void> _onLoginSubmitted(
      LoginSubmitted event, Emitter<LoginState> emit) async {
    if (state.email.isEmpty || state.password.isEmpty) {
      emit(state.copyWith(errorMessage: 'Please fill in all fields.'));
      return;
    }

    emit(state.copyWith(status: LoginStatus.loading));
    try {
      final result = await _authService.login(state.email, state.password);
      print('AuthService login result: $result');

      if (result['success']) {

        // Correctly get userId and accessToken from the result map
        final userId = result['userId'];
        final accessToken = result['accessToken'];
        // Now you can use them in the print statement
        print('✅ Login successful. Emitting state with userId: $userId and accessToken: $accessToken');
        emit(state.copyWith(
          status: LoginStatus.success,
          userId: result['userId'], 
          accessToken: result['accessToken'],
        ));
      } else {
        emit(state.copyWith(
          status: LoginStatus.failure,
          errorMessage: result['message'],
        ));
      }
      
    } catch (_) {
      emit(state.copyWith(
        status: LoginStatus.failure,
        errorMessage: 'Login failed. Please check your network and try again.',
      ));
    }
  }
}
