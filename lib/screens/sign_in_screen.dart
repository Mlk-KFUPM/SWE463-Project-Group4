import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../utils/email.dart';
import '../utils/error_messages.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // false = "Sign in" mode, true = "Sign up" mode.
  bool _isSignUp = false;

  // The eye icon in the password field switches this.
  bool _hidePassword = true;

  // Off at first. After a failed submit, each field is checked again as
  // soon as it changes, so an error goes away once the field is fixed.
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidate = AutovalidateMode.onUserInteraction);
      return;
    }

    final auth = context.read<AuthProvider>();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (_isSignUp) {
      await auth.signUp(_nameController.text.trim(), email, password);
    } else {
      await auth.signIn(email, password);
    }

    if (!mounted) return;
    if (auth.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage(context, auth.error!))),
      );
    } else if (auth.isSignedIn) {
      // go() replaces the stack, so Back cannot return to this screen.
      context.go('/feed');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isSignUp ? l10n.authSignUp : l10n.authSignIn),
      ),
      body: Padding(
        padding: const EdgeInsetsDirectional.all(16),
        child: Form(
          key: _formKey,
          autovalidateMode: _autovalidate,
          child: ListView(
            children: [
              const SizedBox(height: 16),
              const Center(
                child: CircleAvatar(
                  radius: 36,
                  child: Icon(Icons.restaurant_menu, size: 36),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  l10n.appTitle,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              const SizedBox(height: 16),
              // The keys keep each field's error message on the right field
              // when the Name field appears or disappears.
              if (_isSignUp)
                TextFormField(
                  key: const ValueKey('name'),
                  controller: _nameController,
                  decoration: InputDecoration(labelText: l10n.authName),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.authNameRequired;
                    }
                    return null;
                  },
                ),
              TextFormField(
                key: const ValueKey('email'),
                controller: _emailController,
                decoration: InputDecoration(labelText: l10n.authEmail),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.authEmailRequired;
                  }
                  if (!isValidEmail(value)) {
                    return l10n.authEmailInvalid;
                  }
                  return null;
                },
              ),
              TextFormField(
                key: const ValueKey('password'),
                controller: _passwordController,
                decoration: InputDecoration(
                  labelText: l10n.authPassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _hidePassword ? Icons.visibility : Icons.visibility_off,
                    ),
                    tooltip: _hidePassword
                        ? l10n.authShowPassword
                        : l10n.authHidePassword,
                    onPressed: () =>
                        setState(() => _hidePassword = !_hidePassword),
                  ),
                ),
                obscureText: _hidePassword,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return l10n.authPasswordRequired;
                  }
                  if (value.length < 6) {
                    return l10n.authPasswordTooShort;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              FilledButton(
                // null disables the button while the request is running.
                onPressed: auth.isLoading ? null : _submit,
                child: auth.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_isSignUp ? l10n.authSignUp : l10n.authSignIn),
              ),
              TextButton(
                onPressed: auth.isLoading
                    ? null
                    : () => setState(() => _isSignUp = !_isSignUp),
                child: Text(
                  _isSignUp ? l10n.authHaveAccount : l10n.authNoAccount,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
