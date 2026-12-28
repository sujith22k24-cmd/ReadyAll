import 'package:flutter/material.dart';

import 'core/config/api_config.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/contacts/contacts_share_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/evacuation/evacuation_plan_screen.dart';
import 'screens/info_card/info_card_screen.dart';
import 'services/api_client.dart';
import 'services/local_storage_service.dart';
import 'services/readyall_api_service.dart';
import 'services/token_storage.dart';
import 'state/readyall_controller.dart';

/// Root Material 3 application shell wired to ReadyAllController & backend API.
class ReadyAllApp extends StatefulWidget {
  const ReadyAllApp({
    super.key,
    this.controller,
    this.skipLoginOverride,
  });

  /// Optional injection for deterministic widget/integration tests.
  final ReadyAllController? controller;

  /// Optional override for testing normal vs. dev-bypass login gating.
  final bool? skipLoginOverride;

  @override
  State<ReadyAllApp> createState() => _ReadyAllAppState();
}

class _ReadyAllAppState extends State<ReadyAllApp> {
  late final ReadyAllController _controller;
  late final bool _ownsController;

  bool get _shouldSkipLogin =>
      widget.skipLoginOverride ?? AppConstants.devSkipLogin;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ??
        ReadyAllController(
          storage: const LocalStorageService(),
          tokenStorage: SecureTokenStorage(),
          api: ReadyAllApiService(
            client: ApiClient(baseUrl: ApiConfig.defaultBaseUrl),
          ),
        );
    _controller.devBypassEnabled = _shouldSkipLogin;
    _controller.initialize();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (BuildContext context, _) {
        final settings = _controller.state.settings;
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(highContrast: settings.highContrast),
          darkTheme: AppTheme.dark(highContrast: settings.highContrast),
          themeMode: settings.themeMode,
          builder: (BuildContext context, Widget? child) {
            final MediaQueryData media = MediaQuery.of(context);
            final double baseScale = settings.largeTextBoost ? 1.2 : 1.0;
            return MediaQuery(
              data: media.copyWith(
                textScaler: TextScaler.linear(
                  media.textScaler.scale(baseScale).clamp(1.0, 2.0),
                ),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: _RootGate(
            controller: _controller,
            skipLogin: _shouldSkipLogin,
          ),
        );
      },
    );
  }
}

class _RootGate extends StatelessWidget {
  const _RootGate({
    required this.controller,
    required this.skipLogin,
  });

  final ReadyAllController controller;
  final bool skipLogin;

  @override
  Widget build(BuildContext context) {
    if (controller.isInitializing) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Loading ReadyAll...'),
            ],
          ),
        ),
      );
    }
    if (!controller.isAuthenticated && !skipLogin) {
      return AuthScreen(controller: controller);
    }
    if (controller.isAdmin) {
      return AdminDashboardScreen(controller: controller);
    }
    return _AppShell(controller: controller);
  }
}

class _AppShell extends StatefulWidget {
  const _AppShell({required this.controller});

  final ReadyAllController controller;

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  int _currentIndex = 0;

  void _selectTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = <Widget>[
      DashboardScreen(
        controller: widget.controller,
        onNavigateTab: _selectTab,
      ),
      InfoCardScreen(controller: widget.controller),
      EvacuationPlanScreen(controller: widget.controller),
      ContactsShareScreen(controller: widget.controller),
    ];

    return Scaffold(
      body: screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _selectTab,
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.badge_outlined),
            selectedIcon: Icon(Icons.badge),
            label: 'Info Card',
          ),
          NavigationDestination(
            icon: Icon(Icons.exit_to_app_outlined),
            selectedIcon: Icon(Icons.exit_to_app),
            label: 'Evac Plan',
          ),
          NavigationDestination(
            icon: Icon(Icons.share_outlined),
            selectedIcon: Icon(Icons.share),
            label: 'Share',
          ),
        ],
      ),
    );
  }
}
