import 'package:flutter/material.dart';

import '../../core/utils/validators.dart';
import '../../models/user_model.dart';
import '../../state/readyall_controller.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/section_card.dart';

/// User profile, password change, accessibility, backend API URL, and logout screen.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.controller});

  final ReadyAllController controller;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _apiUrlCtrl = TextEditingController();
  final TextEditingController _currentPwdCtrl = TextEditingController();
  final TextEditingController _newPwdCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _apiUrlCtrl.text = widget.controller.apiBaseUrl;
  }

  @override
  void dispose() {
    _apiUrlCtrl.dispose();
    _currentPwdCtrl.dispose();
    _newPwdCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveApiUrl() async {
    try {
      await widget.controller.updateApiBaseUrl(_apiUrlCtrl.text);
      final bool healthy = await widget.controller.checkServerHealth();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              healthy
                  ? 'Connected to backend at ${widget.controller.apiBaseUrl}.'
                  : 'Saved URL, but server could not be reached.',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _changePassword() async {
    final String? pwdErr = Validators.password(_newPwdCtrl.text);
    if (pwdErr != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pwdErr)));
      return;
    }
    final bool ok = await widget.controller.changePassword(
      currentPassword: _currentPwdCtrl.text,
      newPassword: _newPwdCtrl.text,
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ok
                ? 'Password updated successfully.'
                : (widget.controller.errorMessage ?? 'Could not update password.'),
          ),
        ),
      );
      if (ok) {
        _currentPwdCtrl.clear();
        _newPwdCtrl.clear();
      }
    }
  }

  Future<void> _logout() async {
    final bool? yes = await showDialog<bool>(
      context: context,
      builder: (_) => const ConfirmDialog(
        title: 'Log out?',
        message: 'Your session token will be removed from this device.',
        confirmLabel: 'Log out',
      ),
    );
    if (yes == true) {
      await widget.controller.logout();
      if (mounted) {
        Navigator.of(context).popUntil((Route<dynamic> r) => r.isFirst);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (BuildContext context, _) {
          final UserAccount? user = widget.controller.currentUser;
          final settings = widget.controller.state.settings;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              if (user != null)
                SectionCard(
                  title: user.fullName,
                  trailing: Chip(label: Text(user.role.toUpperCase())),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(user.email),
                      Text(user.mobileNumber),
                      Text('Language: ${user.preferredLanguage}'),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              SectionCard(
                title: 'Accessibility & Theme',
                child: Column(
                  children: <Widget>[
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Dark Mode'),
                      value: settings.themeMode == ThemeMode.dark,
                      onChanged: (bool dark) => widget.controller.setThemeMode(
                        dark ? ThemeMode.dark : ThemeMode.light,
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('High Contrast Mode'),
                      value: settings.highContrast,
                      onChanged: (_) => widget.controller.toggleHighContrast(),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Larger Text Boost'),
                      value: settings.largeTextBoost,
                      onChanged: (_) => widget.controller.toggleLargeTextBoost(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SectionCard(
                title: 'Backend Server URL',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    TextField(
                      controller: _apiUrlCtrl,
                      keyboardType: TextInputType.url,
                      decoration: const InputDecoration(
                        labelText: 'API Base URL',
                        helperText: 'Example: http://10.149.93.43:3000',
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.network_check),
                      label: const Text('Save & Test Connection'),
                      onPressed: _saveApiUrl,
                    ),
                    if (widget.controller.hasApiBaseUrlOverride) ...<Widget>[
                      const SizedBox(height: 6),
                      TextButton(
                        onPressed: () async {
                          await widget.controller.clearApiBaseUrlOverride();
                          _apiUrlCtrl.text = widget.controller.apiBaseUrl;
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Reset to default URL: ${widget.controller.apiBaseUrl}',
                                ),
                              ),
                            );
                          }
                        },
                        child: const Text('Reset to Default URL'),
                      ),
                    ],
                  ],
                ),
              ),
              if (widget.controller.isDevBypassActive) ...<Widget>[
                const SizedBox(height: 12),
                const SectionCard(
                  title: 'Development Preview Mode',
                  trailing: Chip(label: Text('LOGIN SKIPPED')),
                  child: Text(
                    'Login and registration are temporarily bypassed for development. '
                    'Your emergency card, evacuation plans, and contacts are stored '
                    'locally on this device. Password change and sign-out appear once signed in.',
                  ),
                ),
              ],
              if (!widget.controller.isDevBypassActive) ...<Widget>[
                const SizedBox(height: 12),
                SectionCard(
                  title: 'Change Password',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      TextField(
                        controller: _currentPwdCtrl,
                        obscureText: true,
                        decoration:
                            const InputDecoration(labelText: 'Current Password'),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _newPwdCtrl,
                        obscureText: true,
                        decoration:
                            const InputDecoration(labelText: 'New Password'),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.password),
                        label: const Text('Update Password'),
                        onPressed: _changePassword,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  icon: const Icon(Icons.logout),
                  label: const Text('Log out'),
                  onPressed: _logout,
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
