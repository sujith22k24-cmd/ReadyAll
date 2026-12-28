import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/validators.dart';
import '../../state/readyall_controller.dart';

/// Accessible onboarding, login, registration, and admin login screen.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.controller});

  final ReadyAllController controller;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final GlobalKey<FormState> _loginFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _registerFormKey = GlobalKey<FormState>();

  final TextEditingController _loginEmail = TextEditingController();
  final TextEditingController _loginPassword = TextEditingController();
  final TextEditingController _regName = TextEditingController();
  final TextEditingController _regEmail = TextEditingController();
  final TextEditingController _regPhone = TextEditingController();
  final TextEditingController _regPassword = TextEditingController();
  final TextEditingController _regConfirm = TextEditingController();

  bool _isRegisterMode = false;
  bool _isAdminLogin = false;
  bool _obscureLogin = true;
  bool _obscureReg = true;
  bool _acceptedTerms = false;
  bool _showTermsError = false;

  @override
  void dispose() {
    _loginEmail.dispose();
    _loginPassword.dispose();
    _regName.dispose();
    _regEmail.dispose();
    _regPhone.dispose();
    _regPassword.dispose();
    _regConfirm.dispose();
    super.dispose();
  }

  Future<void> _submitLogin() async {
    if (!(_loginFormKey.currentState?.validate() ?? false)) return;
    final bool ok = await widget.controller.login(
      email: _loginEmail.text,
      password: _loginPassword.text,
      adminOnly: _isAdminLogin,
    );
    if (ok && mounted && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _submitRegister() async {
    final bool valid = _registerFormKey.currentState?.validate() ?? false;
    setState(() => _showTermsError = !_acceptedTerms);
    if (!valid || !_acceptedTerms) return;

    final bool ok = await widget.controller.register(
      fullName: _regName.text,
      email: _regEmail.text,
      mobileNumber: _regPhone.text,
      password: _regPassword.text,
      acceptedTerms: _acceptedTerms,
    );
    if (ok && mounted && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _openServerUrlDialog() async {
    final TextEditingController urlCtrl =
        TextEditingController(text: widget.controller.apiBaseUrl);
    String? inlineError;

    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) {
            return AlertDialog(
              title: const Text('Backend Server URL'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                    'For a physical Android phone on Wi-Fi, use your PC LAN IP '
                    '(for example, http://10.149.93.43:3000). For Android '
                    'emulator use http://10.0.2.2:3000.',
                  ),
                  if (widget.controller.hasApiBaseUrlOverride) ...<Widget>[
                    const SizedBox(height: 8),
                    Text(
                      'Custom saved URL override is active.',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextField(
                    controller: urlCtrl,
                    keyboardType: TextInputType.url,
                    decoration: InputDecoration(
                      labelText: 'API Base URL',
                      errorText: inlineError,
                      prefixIcon: const Icon(Icons.dns_outlined),
                    ),
                  ),
                ],
              ),
              actions: <Widget>[
                if (widget.controller.hasApiBaseUrlOverride)
                  TextButton(
                    onPressed: () async {
                      await widget.controller.clearApiBaseUrlOverride();
                      if (dialogContext.mounted) {
                        Navigator.of(dialogContext).pop();
                      }
                    },
                    child: const Text('Reset Default'),
                  ),
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () async {
                    try {
                      await widget.controller.updateApiBaseUrl(urlCtrl.text);
                      if (dialogContext.mounted) {
                        Navigator.of(dialogContext).pop();
                      }
                    } catch (e) {
                      setDialogState(() => inlineError = e.toString());
                    }
                  },
                  child: const Text('Save URL'),
                ),
              ],
            );
          },
        );
      },
    );
    urlCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: <Widget>[
          IconButton(
            tooltip: 'Configure backend server URL',
            icon: const Icon(Icons.dns_outlined),
            onPressed: _openServerUrlDialog,
          ),
          IconButton(
            tooltip: 'Toggle high contrast',
            icon: Icon(
              widget.controller.state.settings.highContrast
                  ? Icons.contrast
                  : Icons.contrast_outlined,
            ),
            onPressed: widget.controller.toggleHighContrast,
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (BuildContext context, _) {
            final bool busy = widget.controller.isBusy;
            final String? error = widget.controller.errorMessage;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: <Widget>[
                            Icon(
                              Icons.health_and_safety_outlined,
                              size: 44,
                              color: scheme.onPrimaryContainer,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'Stay ready when every minute counts',
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      color: scheme.onPrimaryContainer,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    AppConstants.appTagline,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: scheme.onPrimaryContainer,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      SegmentedButton<bool>(
                        segments: const <ButtonSegment<bool>>[
                          ButtonSegment<bool>(
                            value: false,
                            icon: Icon(Icons.login),
                            label: Text('Sign In'),
                          ),
                          ButtonSegment<bool>(
                            value: true,
                            icon: Icon(Icons.person_add_outlined),
                            label: Text('Register'),
                          ),
                        ],
                        selected: <bool>{_isRegisterMode},
                        onSelectionChanged: busy
                            ? null
                            : (Set<bool> selection) {
                                widget.controller.clearError();
                                setState(() {
                                  _isRegisterMode = selection.first;
                                  _showTermsError = false;
                                });
                              },
                      ),
                      const SizedBox(height: 16),
                      if (error != null) ...<Widget>[
                        Semantics(
                          liveRegion: true,
                          child: Card(
                            color: scheme.errorContainer,
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: <Widget>[
                                  Icon(
                                    Icons.error_outline,
                                    color: scheme.onErrorContainer,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      error,
                                      style: TextStyle(
                                        color: scheme.onErrorContainer,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      if (!_isRegisterMode)
                        _buildLoginForm(busy)
                      else
                        _buildRegisterForm(busy, theme),
                      const SizedBox(height: 16),
                      Center(
                        child: Text(
                          'Server: ${widget.controller.apiBaseUrl}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLoginForm(bool busy) {
    return Form(
      key: _loginFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          TextFormField(
            controller: _loginEmail,
            enabled: !busy,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: Validators.email,
            decoration: const InputDecoration(
              labelText: 'Email Address',
              prefixIcon: Icon(Icons.email_outlined),
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _loginPassword,
            enabled: !busy,
            obscureText: _obscureLogin,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submitLogin(),
            validator: (String? v) =>
                (v == null || v.isEmpty) ? 'Password is required' : null,
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                tooltip: _obscureLogin ? 'Show password' : 'Hide password',
                icon: Icon(
                  _obscureLogin
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () => setState(() => _obscureLogin = !_obscureLogin),
              ),
            ),
          ),
          const SizedBox(height: 8),
          CheckboxListTile(
            value: _isAdminLogin,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text('Sign in as Administrator'),
            subtitle: const Text('Requires an authorized admin account.'),
            onChanged: busy
                ? null
                : (bool? v) => setState(() => _isAdminLogin = v ?? false),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: busy ? null : _submitLogin,
            icon: busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.login),
            label: Text(
              busy
                  ? 'Signing in...'
                  : _isAdminLogin
                      ? 'Admin Sign In'
                      : 'Sign In',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterForm(bool busy, ThemeData theme) {
    return Form(
      key: _registerFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          TextFormField(
            controller: _regName,
            enabled: !busy,
            textInputAction: TextInputAction.next,
            validator: (String? v) => Validators.requiredField(v, label: 'Full name'),
            decoration: const InputDecoration(
              labelText: 'Full Name',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _regEmail,
            enabled: !busy,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: Validators.email,
            decoration: const InputDecoration(
              labelText: 'Email Address',
              prefixIcon: Icon(Icons.email_outlined),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _regPhone,
            enabled: !busy,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            validator: Validators.phone,
            decoration: const InputDecoration(
              labelText: 'Mobile Number',
              hintText: '+91 98765 43210',
              prefixIcon: Icon(Icons.phone_outlined),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _regPassword,
            enabled: !busy,
            obscureText: _obscureReg,
            textInputAction: TextInputAction.next,
            validator: Validators.password,
            decoration: InputDecoration(
              labelText: 'Password',
              helperText: '8+ chars with uppercase, lowercase, and a number.',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                tooltip: _obscureReg ? 'Show password' : 'Hide password',
                icon: Icon(
                  _obscureReg
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () => setState(() => _obscureReg = !_obscureReg),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _regConfirm,
            enabled: !busy,
            obscureText: _obscureReg,
            textInputAction: TextInputAction.done,
            validator: (String? v) =>
                Validators.confirmPassword(v, _regPassword.text),
            decoration: const InputDecoration(
              labelText: 'Confirm Password',
              prefixIcon: Icon(Icons.lock_reset_outlined),
            ),
          ),
          const SizedBox(height: 8),
          CheckboxListTile(
            value: _acceptedTerms,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text('I accept the Privacy Notice and Terms'),
            subtitle: const Text(
              'Your medical details remain private until you explicitly consent to share them.',
            ),
            onChanged: busy
                ? null
                : (bool? v) {
                    setState(() {
                      _acceptedTerms = v ?? false;
                      if (_acceptedTerms) _showTermsError = false;
                    });
                  },
          ),
          if (_showTermsError)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                'Please accept the Privacy Notice to create an account.',
                style: TextStyle(
                  color: theme.colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: busy ? null : _submitRegister,
            icon: busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.person_add),
            label: Text(busy ? 'Creating account...' : 'Create Account'),
          ),
        ],
      ),
    );
  }
}
