import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import 'application/auth_controller.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  var _signup = false;
  var _showForm = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/hero-login.webp', fit: BoxFit.cover),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xAA07090F), Color(0x4407090F), AppTheme.canvas],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
              child: Column(
                children: [
                  Text(
                    'ROUTTE',
                    style: GoogleFonts.unbounded(
                      color: AppTheme.ink,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 7,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Your day,\nbeautifully routed.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          color: Colors.white,
                          fontSize: 38,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Sign in to sync preferences, saved trips, and future AI routes.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.muted,
                        ),
                  ),
                  const SizedBox(height: 26),
                  _AuthPanel(
                    child: _showForm
                        ? _EmailForm(auth: auth)
                        : _SocialPanel(auth: auth),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: auth.busy
                        ? null
                        : () => setState(() => _showForm = !_showForm),
                    child: Text(_showForm ? 'Use social sign in' : 'Use email instead'),
                  ),
                  if (_showForm)
                    TextButton(
                      onPressed: auth.busy
                          ? null
                          : () => setState(() => _signup = !_signup),
                      child: Text(
                        _signup
                            ? 'Already have an account? Sign in'
                            : 'New here? Create account',
                      ),
                    ),
                  if (auth.error != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      auth.error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmailForm extends StatelessWidget {
  const _EmailForm({required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    final state = context.findAncestorStateOfType<_AuthScreenState>()!;
    final signup = state._signup;

    return Column(
      children: [
        _AuthField(
          controller: state._email,
          hint: 'Email',
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 10),
        _AuthField(
          controller: state._password,
          hint: 'Password',
          obscureText: true,
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: auth.busy
              ? null
              : () {
                  final email = state._email.text.trim();
                  final password = state._password.text;
                  signup
                      ? auth.signUp(email, password)
                      : auth.signInWithPassword(email, password);
                },
          child: auth.busy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(signup ? 'Create account' : 'Sign in'),
        ),
        TextButton(
          onPressed: auth.busy
              ? null
              : () => auth.resetPassword(state._email.text.trim()),
          child: const Text('Forgot password?'),
        ),
      ],
    );
  }
}

class _AuthPanel extends StatelessWidget {
  const _AuthPanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface.withValues(alpha: .82),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.line),
      ),
      child: child,
    );
  }
}

class _SocialPanel extends StatelessWidget {
  const _SocialPanel({required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FilledButton.icon(
          onPressed: auth.busy ? null : auth.signInWithGoogle,
          icon: const Icon(Icons.g_mobiledata, size: 28),
          label: const Text('Continue with Google'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: auth.busy ? null : auth.signInWithApple,
          icon: const Icon(Icons.apple),
          label: const Text('Continue with Apple'),
        ),
      ],
    );
  }
}

class _AuthField extends StatelessWidget {
  const _AuthField({
    required this.controller,
    required this.hint,
    this.obscureText = false,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String hint;
  final bool obscureText;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: AppTheme.surface.withValues(alpha: .78),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppTheme.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppTheme.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppTheme.coral),
        ),
      ),
    );
  }
}
