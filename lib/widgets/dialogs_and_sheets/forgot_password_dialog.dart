// lib/widgets/forgot_password_dialog.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upcomes_tv_app/blocs/forget_password_bloc/forget_password_bloc.dart';
import 'package:upcomes_tv_app/blocs/forget_password_bloc/forget_password_event.dart';
import 'package:upcomes_tv_app/blocs/forget_password_bloc/forget_password_state.dart';
import 'package:upcomes_tv_app/services/auth_service/forget_password_service.dart';

class ForgotPasswordDialog extends StatefulWidget {
  const ForgotPasswordDialog({super.key});

  @override
  State<ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<ForgotPasswordDialog> {
  final TextEditingController _emailController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _showSuccessMessageDialog(String msg) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: Theme.of(context).dialogTheme.backgroundColor,
          title: Text(
            'Reset Link Sent!',
            style: Theme.of(context).dialogTheme.titleTextStyle,
          ),
          content: Text(
            msg,
            style: Theme.of(context).dialogTheme.contentTextStyle,
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(); // dismiss success dialog
                Navigator.of(context).pop(); // dismiss forgot dialog
              },
              child: Text(
                'OK',
                style: TextStyle(color: Theme.of(context).colorScheme.primary),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ForgetPasswordBloc(
        forgetPasswordService: ForgetPasswordService(),
      ),
      child: BlocListener<ForgetPasswordBloc, ForgetPasswordState>(
        listener: (context, state) {
          if (state.status == ForgetPasswordStatus.success) {
            _showSuccessMessageDialog(
              state.message ??
                  'If an account exists with this email, a reset link has been sent.',
            );
          } else if (state.status == ForgetPasswordStatus.error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage ?? 'Error occurred')),
            );
          }
        },
        child: AlertDialog(
          backgroundColor: Theme.of(context).dialogTheme.backgroundColor,
          shape: Theme.of(context).dialogTheme.shape,
          title: Text(
            'Forgot Password?',
            style: Theme.of(context).dialogTheme.titleTextStyle,
          ),
          content: Form(
            key: _formKey,
            child: TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              style: Theme.of(context).textTheme.bodyLarge,
              decoration: InputDecoration(
                hintText: 'Enter your email',
                prefixIcon: Icon(
                  Icons.email,
                  color: Theme.of(context).inputDecorationTheme.prefixIconColor,
                ),
                fillColor: Theme.of(context).inputDecorationTheme.fillColor,
                filled: true,
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your email';
                }
                if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                  return 'Please enter a valid email';
                }
                return null;
              },
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
            BlocBuilder<ForgetPasswordBloc, ForgetPasswordState>(
              builder: (context, state) {
                final isLoading = state.status == ForgetPasswordStatus.loading;
                return ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () {
                          if (_formKey.currentState?.validate() ?? false) {
                            final email = _emailController.text.trim();
                            context
                                .read<ForgetPasswordBloc>()
                                .add(SubmitForgotPassword(email));
                          }
                        },
                  child: isLoading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          'Send Reset Link',
                          style: Theme.of(context)
                              .elevatedButtonTheme
                              .style
                              ?.textStyle
                              ?.resolve({WidgetState.pressed}),
                        ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
