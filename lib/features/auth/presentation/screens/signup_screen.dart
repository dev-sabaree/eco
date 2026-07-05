import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ecomerceapp/dependency_injection/injection.dart';
import 'package:ecomerceapp/features/auth/presentation/bloc/signup/signup_bloc.dart';
import 'package:ecomerceapp/features/auth/presentation/bloc/signup/signup_event.dart';
import 'package:ecomerceapp/features/auth/presentation/bloc/signup/signup_state.dart';
import 'package:ecomerceapp/router/route_names.dart';
import 'package:ecomerceapp/l10n/app_localizations.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocProvider(
      create: (_) => sl<SignupBloc>(),
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.signup)),
        body: BlocConsumer<SignupBloc, SignupState>(
          listener: (context, state) {
            if (state is SignupSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.signupSuccessLoginPrompt)),
              );
              context.go(RouteNames.login);
            } else if (state is SignupFailure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message)),
              );
            }
          },
          builder: (context, state) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _fullNameController,
                      decoration: InputDecoration(labelText: l10n.fullName),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return l10n.fullNameRequired;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _phoneController,
                      decoration: InputDecoration(labelText: l10n.phoneNumber),
                      keyboardType: TextInputType.phone,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return l10n.phoneNumberRequired;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _emailController,
                      decoration: InputDecoration(labelText: l10n.email),
                      validator: (value) {
                        if (value == null || !value.contains('@')) {
                          return l10n.validEmailRequired;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _passwordController,
                      decoration: InputDecoration(labelText: l10n.password),
                      obscureText: true,
                      validator: (value) {
                        if (value == null || value.length < 6) {
                          return l10n.errorInvalidPassword;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _confirmPasswordController,
                      decoration:
                          InputDecoration(labelText: l10n.confirmPassword),
                      obscureText: true,
                      validator: (value) {
                        if (value != _passwordController.text) {
                          return l10n.errorPasswordMismatch;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    state is SignupLoading
                        ? const CircularProgressIndicator()
                        : ElevatedButton(
                            onPressed: () {
                              if (_formKey.currentState!.validate()) {
                                context.read<SignupBloc>().add(
                                      SignUpRequested(
                                        fullName:
                                            _fullNameController.text.trim(),
                                        phoneNumber:
                                            _phoneController.text.trim(),
                                        email: _emailController.text.trim(),
                                        password: _passwordController.text,
                                      ),
                                    );
                              }
                            },
                            child: Text(l10n.signup),
                          ),
                    TextButton(
                      onPressed: () => context.go(RouteNames.login),
                      child: Text(l10n.haveAccountLogin),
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