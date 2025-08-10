// lib/screens/About_Profile/editProfileScreen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upcomes_tv_app/blocs/profile_bloc/profile_bloc.dart';
import 'package:upcomes_tv_app/blocs/profile_bloc/profile_event.dart';
import 'package:upcomes_tv_app/blocs/profile_bloc/profile_state.dart';
import 'package:upcomes_tv_app/main.dart';
import 'package:upcomes_tv_app/services/auth_service/auth_service.dart'; // for logout
import 'package:upcomes_tv_app/Screens/Login_Signup/loginScreen.dart'; 


class EditProfileScreen extends StatefulWidget {
  final String currentUserName;
  final String currentUserEmail;

  const EditProfileScreen({
    super.key,
    required this.currentUserName,
    required this.currentUserEmail,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final TextEditingController _userNameController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _userNameController.text = widget.currentUserName;
  }

  @override
  void dispose() {
    _userNameController.dispose();
    super.dispose();
  }

  void _updateProfile() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<ProfileBloc>().add(
            UpdateProfile(
              userName: _userNameController.text,
              userEmail: widget.currentUserEmail,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    mq = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Edit Profile',
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios,
              color: Theme.of(context).appBarTheme.iconTheme?.color),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        elevation: 0,
      ),
      body: BlocListener<ProfileBloc, ProfileState>(
        listener: (context, state) async {
          if (state.status == ProfileStatus.updated) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(content: Text('Profile updated successfully!')),
              );
            if (Navigator.canPop(context)) {
              Navigator.pop(context, {
                'userName': _userNameController.text,
                'userEmail': widget.currentUserEmail,
              });
            }
          } else if (state.status == ProfileStatus.passwordReset) {
            showDialog(
            context: context,
            barrierDismissible: false,
            builder: (dialogContext) => AlertDialog(
              title: const Text("Password Reset"),
              content: Text(
                  "Password Reset Link has been sent to the Email: ${widget.currentUserEmail}"),
              actions: [
                TextButton(
                  onPressed: () async {
                    // ✅ Close only the dialog
                    Navigator.of(dialogContext).pop();
                    await AuthService().logout();

                    if (mounted) {
                      Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (context) => const LoginScreen()),
                        (route) => false,
                      );
                    }
                  },
                  child: const Text("Okay"),
                ),
              ],
            ),
          );
          } else if (state.status == ProfileStatus.error) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                      state.errorMessage ?? 'An unknown error occurred.'),
                ),
              );
          }
        },
        child: BlocBuilder<ProfileBloc, ProfileState>(
          builder: (context, state) {
            if (state.status == ProfileStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }

            return SingleChildScrollView(
              padding: EdgeInsets.all(mq.width * 0.05),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: mq.height * 0.02),
                    CircleAvatar(
                      radius: mq.width * 0.15,
                      backgroundColor: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withAlpha((255 * 0.15).round()),
                      child: Icon(
                        Icons.person,
                        size: mq.width * 0.15,
                        color: Theme.of(context).iconTheme.color,
                      ),
                    ),
                    SizedBox(height: mq.height * 0.04),
                    TextFormField(
                      controller: _userNameController,
                      style: Theme.of(context).textTheme.bodyLarge,
                      decoration: InputDecoration(
                        labelText: 'Username',
                        hintText: 'Enter your username',
                        prefixIcon: const Icon(Icons.person),
                        contentPadding: EdgeInsets.symmetric(
                          vertical: mq.height * 0.02,
                          horizontal: mq.width * 0.04,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Username cannot be empty';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: mq.height * 0.02),
                    TextFormField(
                      initialValue: widget.currentUserEmail,
                      readOnly: true,
                      enabled: false,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.color
                                ?.withOpacity(0.6),
                          ),
                      decoration: InputDecoration(
                        labelText: 'Email',
                        prefixIcon: const Icon(Icons.email),
                        contentPadding: EdgeInsets.symmetric(
                          vertical: mq.height * 0.02,
                          horizontal: mq.width * 0.04,
                        ),
                        disabledBorder: Theme.of(context)
                            .inputDecorationTheme
                            .enabledBorder
                            ?.copyWith(
                              borderSide: BorderSide(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withOpacity(0.3),
                              ),
                            ),
                      ),
                    ),
                    SizedBox(height: mq.height * 0.04),

                    Align(
                      alignment: Alignment.centerRight,
                      child: SizedBox(
                        width: mq.width * 0.5,
                        child: ElevatedButton(
                          onPressed: _updateProfile,
                          child: const Text('Update Profile'),
                        ),
                      ),
                    ),

                    SizedBox(height: mq.height * 0.05),
                    const Divider(thickness: 1),
                    SizedBox(height: mq.height * 0.02),

                    const Text("Change Password",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        )),
                    SizedBox(height: mq.height * 0.02),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () {
                          context.read<ProfileBloc>().add(
                                RequestPasswordReset(widget.currentUserEmail),
                              );
                        },
                        style: OutlinedButton.styleFrom(
                          padding:
                              EdgeInsets.symmetric(vertical: mq.height * 0.02),
                          side: BorderSide(
                              color: Theme.of(context).colorScheme.secondary),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(mq.width * 0.02),
                          ),
                        ),
                        child: Text(
                          'Change Password',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: Theme.of(context).colorScheme.secondary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
