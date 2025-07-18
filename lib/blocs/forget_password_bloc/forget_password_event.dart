import 'package:equatable/equatable.dart';

abstract class ForgetPasswordEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

/// User submits their email to get reset link
class SubmitForgotPassword extends ForgetPasswordEvent {
  final String email;

  SubmitForgotPassword(this.email);

  @override
  List<Object?> get props => [email];
}
