import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:go_router/go_router.dart';

import '../../auth/auth_url_stub.dart' if (dart.library.js_interop) '../../auth/auth_url_web.dart' as auth_url;
import '../../../core/config/app_strings.dart';
import '../../../core/services/theme_preferences_service.dart';
import '../../auth/auth_service.dart';

/// Settings screen: theme color, light/dark, display name, passwordless link.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late Color _pendingColor;
  late Brightness _pendingBrightness;
  final _displayNameController = TextEditingController();
  final _emailController = TextEditingController();
  bool _isSavingTheme = false;
  bool _isSavingName = false;
  bool _isSendingLink = false;
  bool _linkSent = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final theme = ThemePreferencesService.instance;
    _pendingColor = theme.color;
    _pendingBrightness = theme.brightness;
    _displayNameController.text = AuthService.instance.currentUserDisplayName ?? '';
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _saveTheme() async {
    setState(() {
      _isSavingTheme = true;
      _errorMessage = null;
    });
    try {
      await ThemePreferencesService.instance.saveTheme(
        color: _pendingColor,
        brightness: _pendingBrightness,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppStrings.settingsSaved)),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => _errorMessage = AppStrings.errorGeneric);
      }
    } finally {
      if (mounted) {
        setState(() => _isSavingTheme = false);
      }
    }
  }

  Future<void> _saveDisplayName() async {
    final name = _displayNameController.text.trim();
    final user = AuthService.instance.currentUser;
    if (user == null || name.isEmpty) return;

    setState(() {
      _isSavingName = true;
      _errorMessage = null;
    });
    try {
      await user.updateProfile(displayName: name);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppStrings.settingsSaved)),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => _errorMessage = AppStrings.errorGeneric);
      }
    } finally {
      if (mounted) {
        setState(() => _isSavingName = false);
      }
    }
  }

  Future<void> _sendPasswordlessLink() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      setState(() => _errorMessage = AppStrings.authErrorInvalidEmail);
      return;
    }

    setState(() {
      _isSendingLink = true;
      _errorMessage = null;
    });
    try {
      await AuthService.instance.sendSignInLink(
        email: email,
        baseUrl: auth_url.baseUrl,
        displayName: _displayNameController.text.trim().isEmpty
            ? null
            : _displayNameController.text.trim(),
      );
      if (mounted) {
        setState(() {
          _linkSent = true;
          _isSendingLink = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _errorMessage = AppStrings.authErrorGeneric;
          _isSendingLink = false;
        });
      }
    }
  }

  void _showColorPicker() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.settingsThemeColor),
        content: SingleChildScrollView(
          child: BlockPicker(
            pickerColor: _pendingColor,
            onColorChanged: (c) => setState(() => _pendingColor = c),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(AppStrings.buttonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(AppStrings.buttonSubmit),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.navSettings),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => AuthService.instance.signOut(),
            tooltip: AppStrings.buttonSignOut,
          ),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ─── Theme ───────────────────────────────────────────────────
                Text(
                  AppStrings.settingsThemeColor,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    GestureDetector(
                      onTap: _showColorPicker,
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: _pendingColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.grey),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(AppStrings.settingsLightDark),
                          Row(
                            children: [
                              ChoiceChip(
                                label: const Text('Light'),
                                selected: _pendingBrightness == Brightness.light,
                                onSelected: (_) =>
                                    setState(() => _pendingBrightness = Brightness.light),
                              ),
                              const SizedBox(width: 8),
                              ChoiceChip(
                                label: const Text('Dark'),
                                selected: _pendingBrightness == Brightness.dark,
                                onSelected: (_) =>
                                    setState(() => _pendingBrightness = Brightness.dark),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: _isSavingTheme ? null : _saveTheme,
                  child: _isSavingTheme
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(AppStrings.buttonSave),
                ),

                const SizedBox(height: 32),

                // ─── Display name ────────────────────────────────────────────
                Text(
                  AppStrings.settingsDisplayName,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _displayNameController,
                  decoration: InputDecoration(
                    hintText: AppStrings.authUsernameHint,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: _isSavingName ? null : _saveDisplayName,
                  child: _isSavingName
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(AppStrings.buttonSave),
                ),

                const SizedBox(height: 32),

                // ─── Passwordless link ───────────────────────────────────────
                Text(
                  AppStrings.settingsPasswordlessLink,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  AppStrings.settingsPasswordlessHint,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: AppStrings.fieldEmail,
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  enabled: !_linkSent && !_isSendingLink,
                ),
                const SizedBox(height: 8),
                if (_linkSent)
                  Text(
                    AppStrings.authLinkSent,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                  )
                else
                  FilledButton.tonal(
                    onPressed: _isSendingLink ? null : _sendPasswordlessLink,
                    child: _isSendingLink
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(AppStrings.buttonSendLink),
                  ),

                if (_errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    _errorMessage!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
