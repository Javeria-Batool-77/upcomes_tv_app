// lib/screens/Login_Signup/registerScreen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upcomes_tv_app/Screens/Login_Signup/loginScreen.dart';
import 'package:upcomes_tv_app/main.dart';
import 'package:upcomes_tv_app/services/auth_service/auth_service.dart';
// Import our new BLoC files
import 'package:upcomes_tv_app/blocs/register_bloc/register_bloc.dart';
import 'package:upcomes_tv_app/blocs/register_bloc/register_event.dart';
import 'package:upcomes_tv_app/blocs/register_bloc/register_state.dart';

// Change from StatefulWidget to StatelessWidget
class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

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
        actions: [
          Padding(
            padding: EdgeInsets.only(right: mq.width * 0.04),
            child: Image.asset(
              'assets/images/adaptive_logo_icon.png',
              height: mq.height * 0.06,
              width: mq.width * 0.14,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
      body: BlocProvider(
        create: (context) => RegisterBloc(authService: AuthService()),
        child: const SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20.0),
          child: RegisterForm(),
        ),
      ),
    );
  }
}

class RegisterForm extends StatefulWidget {
  const RegisterForm({super.key});

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameController = TextEditingController(); // ADDED
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose(); // ADDED
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    mq = MediaQuery.of(context).size;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: mq.height * 0.02),
          Center(
            child: Text(
              'Register',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(height: mq.height * 0.03),
          Text(
            'Personal info',
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.bold),
          ),
          SizedBox(height: mq.height * 0.015),

          _buildInputField(
            controller: _usernameController, // CHANGED
            hintText: 'Username',
            icon: Icons.person,
            mq: mq,
            verticalPadding: mq.height * 0.015,
            onChanged: (username) { // ADDED
              context.read<RegisterBloc>().add(RegisterUsernameChanged(username));
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter a username';
              }
              return null;
            },
          ),
          SizedBox(height: mq.height * 0.015),

          _buildInputField(
            controller: _emailController,
            hintText: 'Email',
            icon: Icons.email,
            keyboardType: TextInputType.emailAddress,
            mq: mq,
            verticalPadding: mq.height * 0.015,
            onChanged: (email) {
              context.read<RegisterBloc>().add(RegisterEmailChanged(email));
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your email';
              }
              if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                return 'Please enter a valid email address';
              }
              return null;
            },
          ),
          SizedBox(height: mq.height * 0.015),

          BlocBuilder<RegisterBloc, RegisterState>(
            buildWhen: (previous, current) => previous.isPasswordVisible != current.isPasswordVisible,
            builder: (context, state) {
              return _buildInputField(
                controller: _passwordController,
                hintText: 'Password',
                icon: Icons.lock,
                obscureText: !state.isPasswordVisible,
                suffixIcon: IconButton(
                  icon: Icon(
                    state.isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                    color: Theme.of(context).inputDecorationTheme.suffixIconColor,
                  ),
                  onPressed: () {
                    context.read<RegisterBloc>().add(const RegisterPasswordVisibilityToggled());
                  },
                ),
                mq: mq,
                verticalPadding: mq.height * 0.015,
                onChanged: (password) {
                  context.read<RegisterBloc>().add(RegisterPasswordChanged(password));
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a password';
                  }
                  if (value.length < 6) {
                    return 'Password must be at least 6 characters long';
                  }
                  return null;
                },
              );
            },
          ),
          SizedBox(height: mq.height * 0.015),

          BlocBuilder<RegisterBloc, RegisterState>(
            buildWhen: (previous, current) => previous.isConfirmPasswordVisible != current.isConfirmPasswordVisible,
            builder: (context, state) {
              return _buildInputField(
                controller: _confirmPasswordController,
                hintText: 'Confirm Password',
                icon: Icons.lock,
                obscureText: !state.isConfirmPasswordVisible,
                suffixIcon: IconButton(
                  icon: Icon(
                    state.isConfirmPasswordVisible ? Icons.visibility : Icons.visibility_off,
                    color: Theme.of(context).inputDecorationTheme.suffixIconColor,
                  ),
                  onPressed: () {
                    context.read<RegisterBloc>().add(const RegisterConfirmPasswordVisibilityToggled());
                  },
                ),
                mq: mq,
                verticalPadding: mq.height * 0.015,
                onChanged: (confirmPassword) {
                  context.read<RegisterBloc>().add(RegisterConfirmPasswordChanged(confirmPassword));
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please confirm your password';
                  }
                  if (value != _passwordController.text) {
                    return 'Passwords do not match';
                  }
                  return null;
                },
              );
            },
          ),
          SizedBox(height: mq.height * 0.025),

          // *CORRECTED CODE: Replaced _buildCheckboxRow with BlocBuilder widgets*
          BlocBuilder<RegisterBloc, RegisterState>(
            buildWhen: (previous, current) => previous.termsAccepted != current.termsAccepted,
            builder: (context, state) {
              return Row(
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: state.termsAccepted,
                      onChanged: (bool? newValue) {
                        context.read<RegisterBloc>().add(PrivacyPolicyAcceptedToggled(newValue ?? false));
                      },
                      activeColor: Theme.of(context).colorScheme.primary,
                      checkColor: Theme.of(context).colorScheme.onPrimary,
                      side: BorderSide(
                        color: Theme.of(context).colorScheme.onSurface.withAlpha((255 * 0.6).round()),
                      ),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                  SizedBox(width: mq.width * 0.02),
                  const Text(
                    'Terms & Conditions',
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              );
            },
          ),
          SizedBox(height: mq.height * 0.01),
          BlocBuilder<RegisterBloc, RegisterState>(
            buildWhen: (previous, current) => previous.privacyPolicyAccepted != current.privacyPolicyAccepted,
            builder: (context, state) {
              return Row(
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: state.privacyPolicyAccepted,
                      onChanged: (bool? newValue) {
                        context.read<RegisterBloc>().add(PrivacyPolicyAcceptedToggled(newValue ?? false));
                      },
                      activeColor: Theme.of(context).colorScheme.primary,
                      checkColor: Theme.of(context).colorScheme.onPrimary,
                      side: BorderSide(
                        color: Theme.of(context).colorScheme.onSurface.withAlpha((255 * 0.6).round()),
                      ),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                  SizedBox(width: mq.width * 0.02),
                  const Text(
                    'Privacy policy',
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              );
            },
          ),
          SizedBox(height: mq.height * 0.03),

          // The "Activate Account" button now uses BlocConsumer for side effects and UI state
          Center(
            child: SizedBox(
              width: mq.width * 0.9,
              height: mq.height * 0.06,
              child: BlocConsumer<RegisterBloc, RegisterState>(
                listener: (context, state) {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  if (state.status == RegisterStatus.success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Account activation successful!')),
                    );
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginScreen()),
                    );
                  } else if (state.status == RegisterStatus.failure) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(state.errorMessage ?? 'Registration failed. Please try again.')),
                    );
                  }
                },
                builder: (context, state) {
                  final isRegistering = state.status == RegisterStatus.loading;
                  return ElevatedButton(
                    onPressed: isRegistering
                        ? null
                        : () {
                            if (_formKey.currentState?.validate() ?? false) {
                              context.read<RegisterBloc>().add(const RegisterSubmitted());
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(mq.width * 0.08),
                      ),
                    ),
                    child: isRegistering
                        ? const CircularProgressIndicator()
                        : Text(
                            'Activate Account',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  );
                },
              ),
            ),
          ),
          SizedBox(height: mq.height * 0.02),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    Widget? suffixIcon,
    required Size mq,
    double verticalPadding = 0.018,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextFormField(
        controller: controller,
        style: Theme.of(context).textTheme.bodyLarge,
        obscureText: obscureText,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hintText,
          hintStyle: Theme.of(context).inputDecorationTheme.hintStyle,
          prefixIcon: Icon(icon),
          suffixIcon: suffixIcon,
          contentPadding: EdgeInsets.symmetric(vertical: verticalPadding, horizontal: mq.width * 0.04),
        ),
        validator: validator,
        onChanged: onChanged,
      ),
    );
  }
}