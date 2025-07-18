import 'package:flutter_bloc/flutter_bloc.dart';
import 'forget_password_event.dart';
import 'forget_password_state.dart';
import 'package:upcomes_tv_app/services/auth_service/forget_password_service.dart';

class ForgetPasswordBloc extends Bloc<ForgetPasswordEvent, ForgetPasswordState> {
  final ForgetPasswordService forgetPasswordService;

  ForgetPasswordBloc({required this.forgetPasswordService})
      : super(const ForgetPasswordState()) {
    on<SubmitForgotPassword>(_onSubmitForgotPassword);
  }

  Future<void> _onSubmitForgotPassword(
    SubmitForgotPassword event,
    Emitter<ForgetPasswordState> emit,
  ) async {
    emit(state.copyWith(status: ForgetPasswordStatus.loading));

    try {
      final response = await forgetPasswordService.requestPasswordReset(event.email);

      emit(state.copyWith(
        status: ForgetPasswordStatus.success,
        message: response["msg"] ?? "If that email exists, reset link sent.",
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ForgetPasswordStatus.error,
        errorMessage: "Failed to request password reset: $e",
      ));
    }
  }
}
