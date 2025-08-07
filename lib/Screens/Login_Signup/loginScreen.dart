
// lib/screens/Login_Signup/loginScreen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upcomes_tv_app/Screens/Login_Signup/registerScreen.dart';
import 'package:upcomes_tv_app/Screens/planScreen.dart';
import 'package:upcomes_tv_app/Screens/mainScreen.dart';
import 'package:upcomes_tv_app/main.dart';
import 'package:upcomes_tv_app/widgets/dialogs_and_sheets/forgot_password_dialog.dart';
import 'package:upcomes_tv_app/services/auth_service/profile_service.dart';
import 'package:upcomes_tv_app/services/payment_service.dart';

// BLoC imports
import 'package:upcomes_tv_app/blocs/login_bloc/login_bloc.dart';
import 'package:upcomes_tv_app/blocs/login_bloc/login_event.dart';
import 'package:upcomes_tv_app/blocs/login_bloc/login_state.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  void _showForgotPasswordDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return const ForgotPasswordDialog();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    mq = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: Theme.of(context).appBarTheme.iconTheme?.color,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      // Removed the local BlocProvider here.
      // Now, the LoginForm will use the global LoginBloc from main.dart.
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: mq.width * 0.03),
        child: LoginForm(
          showForgotPasswordDialog: () => _showForgotPasswordDialog(context),
        ),
      ),
    );
  }
}

class LoginForm extends StatefulWidget {
  final VoidCallback showForgotPasswordDialog;

  const LoginForm({
    super.key,
    required this.showForgotPasswordDialog,
  });

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Use an init-state listener to handle navigation
    _emailController.addListener(() {
      context.read<LoginBloc>().add(LoginEmailChanged(_emailController.text));
    });
    _passwordController.addListener(() {
      context.read<LoginBloc>().add(LoginPasswordChanged(_passwordController.text));
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    mq = MediaQuery.of(context).size;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(height: mq.height * 0.01),
          Center(
            child: Image.asset(
              'assets/images/logo_with_name.png',
              height: mq.height * 0.25,
              width: mq.width * 0.7,
              fit: BoxFit.contain,
            ),
          ),
          SizedBox(height: mq.height * 0.02),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            style: Theme.of(context).textTheme.bodyLarge,
            decoration: const InputDecoration(
              hintText: 'Email',
              prefixIcon: Icon(Icons.email),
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
          SizedBox(height: mq.height * 0.02),
          BlocBuilder<LoginBloc, LoginState>(
            buildWhen: (previous, current) =>
                previous.isPasswordVisible != current.isPasswordVisible,
            builder: (context, state) {
              return TextFormField(
                controller: _passwordController,
                obscureText: !state.isPasswordVisible,
                style: Theme.of(context).textTheme.bodyLarge,
                decoration: InputDecoration(
                  hintText: 'Password',
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(
                      state.isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                      color: Theme.of(context).inputDecorationTheme.suffixIconColor,
                    ),
                    onPressed: () {
                      context
                          .read<LoginBloc>()
                          .add(const LoginPasswordVisibilityToggled());
                    },
                  ),
                ),
                // onChanged is no longer necessary with the controller listener
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your password';
                  }
                  if (value.length < 6) {
                    return 'Password must be at least 6 characters long';
                  }
                  return null;
                },
              );
            },
          ),
          SizedBox(height: mq.height * 0.04),
          SizedBox(
            width: double.infinity,
            child: BlocConsumer<LoginBloc, LoginState>(
              listener: (context, state) async {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();

                if (state.status == LoginStatus.success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Login successful!')),
                  );

                  final userId = state.userId ?? '';
                  final paymentService = PaymentService();

                  try {
                    final activeSub = await paymentService.getActiveSubscription(userId);
                    final userProfile = await ProfileService().getProfile();
                    final isSubscribed = userProfile?['is_subscribed'] == true;

                    if (activeSub != null && activeSub.isNotEmpty && isSubscribed) {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => MainScreen()),
                        (Route<dynamic> route) => false,
                      );
                    } else {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => PlanScreen(userId: userId, checkSubscriptionOnLoad: true,)),
                        (Route<dynamic> route) => false,
                      );
                    }
                  } catch (e) {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (context) => PlanScreen(userId: userId, checkSubscriptionOnLoad: true,)),
                      (Route<dynamic> route) => false,
                    );
                  }
                } else if (state.status == LoginStatus.failure) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(state.errorMessage ?? 'Login failed.')),
                  );
                }
              },
              builder: (context, state) {
                final isLoggingIn = state.status == LoginStatus.loading;
                return ElevatedButton(
                  onPressed: isLoggingIn
                      ? null
                      : () {
                          if (_formKey.currentState?.validate() ?? false) {
                            context.read<LoginBloc>().add(const LoginSubmitted());
                          }
                        },
                  child: isLoggingIn
                      ? const CircularProgressIndicator()
                      : Text(
                          'Login',
                          style: Theme.of(context)
                              .elevatedButtonTheme
                              .style
                              ?.textStyle
                              ?.resolve({WidgetState.pressed}),
                        ),
                );
              },
            ),
          ),
          SizedBox(height: mq.height * 0.025),
          Center(
            child: TextButton(
              onPressed: widget.showForgotPasswordDialog,
              child: Text(
                'Forgot password?',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: 16.0,
                ),
              ),
            ),
          ),
          SizedBox(height: mq.height * 0.15),
          Align(
            alignment: Alignment.bottomCenter,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  "Don't have an account? ",
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const RegisterScreen()),
                    );
                  },
                  child: Text(
                    'Register',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontSize: 16.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: mq.height * 0.025),
        ],
      ),
    );
  }
}
