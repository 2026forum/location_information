import 'package:flutter/material.dart';

import '../auth_url_stub.dart' if (dart.library.js_interop) '../auth_url_web.dart' as auth_url;

import '../../../core/config/app_strings.dart';
import '../auth_service.dart';

/// Passwordless sign-in via email link.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  bool _isLoading = false;
  bool _linkSent = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  String get _baseUrl => auth_url.baseUrl;

  Future<void> _sendLink() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await AuthService.instance.sendSignInLink(
        email: _emailController.text.trim(),
        baseUrl: _baseUrl,
        displayName: _usernameController.text.trim().isEmpty
            ? null
            : _usernameController.text.trim(),
      );
      if (mounted) {
        setState(() {
          _linkSent = true;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = AppStrings.authErrorGeneric;
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: _linkSent ? _buildLinkSentView() : _buildFormView(),
        ),
      ),
    );
  }

  Widget _buildFormView() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                AppStrings.navSignIn,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                AppStrings.authSignInPrompt,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                textAlign: TextAlign.center,
              ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            decoration: InputDecoration(
              labelText: AppStrings.fieldEmail,
              border: const OutlineInputBorder(),
              errorText: _errorMessage,
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return AppStrings.authErrorInvalidEmail;
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _usernameController,
            decoration: InputDecoration(
              labelText: AppStrings.fieldUsername,
              hintText: AppStrings.authUsernameHint,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _isLoading ? null : _sendLink,
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(AppStrings.buttonSendLink),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: _isLoading ? null : _signInAnonymously,
            child: Text(AppStrings.buttonSignInAnonymously),
          ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _signInAnonymously() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await AuthService.instance.signInAnonymously(
        displayName: _usernameController.text.trim().isEmpty
            ? null
            : _usernameController.text.trim(),
      );
      // Router will redirect on auth state change
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = AppStrings.authErrorGeneric;
          _isLoading = false;
        });
      }
    }
  }

  Widget _buildLinkSentView() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
        Icon(
          Icons.mark_email_read_outlined,
          size: 64,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 24),
        Text(
          AppStrings.authLinkSent,
          style: Theme.of(context).textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          AppStrings.authLinkSentHint,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
          textAlign: TextAlign.center,
        ),
          ],
        ),
      ),
    );
  }
}
