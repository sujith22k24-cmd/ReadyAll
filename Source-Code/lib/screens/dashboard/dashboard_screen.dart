import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/readiness_calculator.dart';
import '../../state/readyall_controller.dart';
import '../../widgets/readiness_ring.dart';
import '../../widgets/section_card.dart';
import '../../widgets/status_badge.dart';
import '../admin/admin_dashboard_screen.dart';
import '../auth/auth_screen.dart';
import '../info_card/info_card_preview_screen.dart';
import '../settings/settings_screen.dart';
import '../sos/sos_screen.dart';

/// Live emergency readiness dashboard wired to ReadyAllController.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    required this.onNavigateTab,
  });

  final ReadyAllController controller;
  final ValueChanged<int> onNavigateTab;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, _) {
        final ReadinessSummary readiness = controller.readiness;
        final String name = controller.currentUser?.fullName ?? 'Friend';

        return Scaffold(
          appBar: AppBar(
            title: const Text(AppConstants.appName),
            actions: <Widget>[
              if (controller.isAdmin)
                IconButton(
                  tooltip: 'Admin Dashboard',
                  icon: const Icon(Icons.admin_panel_settings_outlined),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            AdminDashboardScreen(controller: controller),
                      ),
                    );
                  },
                ),
              IconButton(
                tooltip: 'Refresh data',
                icon: const Icon(Icons.refresh),
                onPressed: controller.isBusy ? null : controller.refreshData,
              ),
              IconButton(
                tooltip: 'Profile and Settings',
                icon: const Icon(Icons.settings_outlined),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SettingsScreen(controller: controller),
                    ),
                  );
                },
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: controller.refreshData,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                if (controller.isDevBypassActive) ...<Widget>[
                  Card(
                    color: scheme.secondaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.developer_mode,
                            color: scheme.onSecondaryContainer,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Dev mode: Login skipped. Edits save locally; sign in for backend sync or Admin tools.',
                              style: TextStyle(color: scheme.onSecondaryContainer),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      AuthScreen(controller: controller),
                                ),
                              );
                            },
                            child: const Text('Sign In'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (controller.isOffline) ...<Widget>[
                  Card(
                    color: scheme.errorContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: <Widget>[
                          Icon(Icons.cloud_off, color: scheme.onErrorContainer),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Offline mode — showing cached local data.',
                              style: TextStyle(color: scheme.onErrorContainer),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Text(
                  'Welcome, $name',
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),
                SectionCard(
                  title: 'Emergency Readiness',
                  trailing: ReadinessRing(progress: readiness.progress),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '${readiness.completedSections} of ${readiness.totalSections} sections ready.',
                        style: theme.textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          StatusBadge(
                            label: 'Profile',
                            isComplete: readiness.profileDone,
                          ),
                          StatusBadge(
                            label: 'Mobility',
                            isComplete: readiness.mobilityDone,
                          ),
                          StatusBadge(
                            label: 'Medical',
                            isComplete: readiness.medicalDone,
                          ),
                          StatusBadge(
                            label: 'Comm',
                            isComplete: readiness.communicationDone,
                          ),
                          StatusBadge(
                            label: 'Home Plan',
                            isComplete: readiness.homePlanDone,
                          ),
                          StatusBadge(
                            label: 'Work Plan',
                            isComplete: readiness.workplacePlanDone,
                          ),
                          StatusBadge(
                            label: 'Contacts',
                            isComplete: readiness.contactsDone,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: scheme.error,
                    foregroundColor: scheme.onError,
                    minimumSize: const Size.fromHeight(56),
                  ),
                  icon: const Icon(Icons.sos),
                  label: const Text('SOS Assistance'),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => SosScreen(controller: controller),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  icon: const Icon(Icons.badge_outlined),
                  label: const Text('Show High-Contrast Responder Card'),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            InfoCardPreviewScreen(controller: controller),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                SectionCard(
                  title: 'Quick Navigation',
                  child: Column(
                    children: <Widget>[
                      ListTile(
                        leading: const Icon(Icons.badge_outlined),
                        title: const Text('Emergency Information Card'),
                        subtitle: const Text(
                          'Mobility, medical, allergy & communication needs',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => onNavigateTab(1),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.exit_to_app_outlined),
                        title: const Text('Evacuation Plans'),
                        subtitle: const Text(
                          'Home & workplace routes, steps, and go-bag',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => onNavigateTab(2),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.share_outlined),
                        title: const Text('Contacts & Selective Sharing'),
                        subtitle: const Text(
                          'Trusted neighbours, consent controls & history',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => onNavigateTab(3),
                      ),
                      if (controller.isAdmin) ...<Widget>[
                        const Divider(height: 1),
                        ListTile(
                          leading:
                              const Icon(Icons.admin_panel_settings_outlined),
                          title: const Text('Admin Dashboard'),
                          subtitle: const Text(
                            'Manage users, roles, redacted SOS & audit logs',
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    AdminDashboardScreen(controller: controller),
                              ),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
