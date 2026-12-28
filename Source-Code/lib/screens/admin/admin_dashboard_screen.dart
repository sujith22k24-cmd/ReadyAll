import 'package:flutter/material.dart';

import '../../models/admin_models.dart';
import '../../models/user_model.dart';
import '../../state/readyall_controller.dart';
import '../../widgets/section_card.dart';
import '../settings/settings_screen.dart';

/// Role-gated Admin Dashboard (backend also enforces JWT + admin role).
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key, required this.controller});

  final ReadyAllController controller;

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.controller.isAdmin) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.controller.isAdmin) {
          widget.controller.loadAdminData();
        }
      });
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.controller.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Admin Dashboard')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text('Access denied. Administrator role is required.'),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Refresh admin data',
            icon: const Icon(Icons.refresh),
            onPressed: () =>
                widget.controller.loadAdminData(search: _searchCtrl.text),
          ),
          IconButton(
            tooltip: 'Profile and Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SettingsScreen(controller: widget.controller),
                ),
              );
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (BuildContext context, _) {
          final AdminStats stats = widget.controller.adminStats;
          final List<UserAccount> users = widget.controller.adminUsers;
          final List<AdminSosSummary> sosList = widget.controller.adminSos;
          final List<AuditLogEntry> logs = widget.controller.auditLogs;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              SectionCard(
                title: 'Overview',
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: <Widget>[
                    Chip(label: Text('Users: ${stats.totalUsers}')),
                    Chip(label: Text('Active: ${stats.activeUsers}')),
                    Chip(label: Text('Admins: ${stats.adminCount}')),
                    Chip(label: Text('Pending SOS: ${stats.pendingSos}')),
                    Chip(label: Text('Active Shares: ${stats.activeShares}')),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SectionCard(
                title: 'User Management (${users.length})',
                child: Column(
                  children: <Widget>[
                    TextField(
                      controller: _searchCtrl,
                      decoration: InputDecoration(
                        labelText: 'Search users by name or email',
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.search),
                          onPressed: () => widget.controller
                              .loadAdminData(search: _searchCtrl.text),
                        ),
                      ),
                      onSubmitted: (String q) =>
                          widget.controller.loadAdminData(search: q),
                    ),
                    const SizedBox(height: 8),
                    ...users.map(
                      (UserAccount u) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(u.fullName),
                        subtitle: Text(
                          '${u.email} • ${u.role} • ${u.isActive ? "Active" : "Inactive"}',
                        ),
                        trailing: TextButton(
                          onPressed: () =>
                              widget.controller.adminToggleUserStatus(u),
                          child: Text(u.isActive ? 'Deactivate' : 'Activate'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SectionCard(
                title: 'SOS Monitoring (Redacted) (${sosList.length})',
                child: sosList.isEmpty
                    ? const Text('No SOS records.')
                    : Column(
                        children: sosList
                            .map(
                              (AdminSosSummary s) => ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(
                                  'SOS ${s.id.length > 6 ? s.id.substring(0, 6) : s.id}...',
                                ),
                                subtitle: Text(
                                  'Status: ${s.status} • Needs: ${s.assistanceNeedsCount}',
                                ),
                                trailing: s.status == 'pending'
                                    ? TextButton(
                                        onPressed: () => widget.controller
                                            .adminUpdateSosStatus(
                                          s.id,
                                          'acknowledged',
                                        ),
                                        child: const Text('Acknowledge'),
                                      )
                                    : Chip(label: Text(s.status)),
                              ),
                            )
                            .toList(),
                      ),
              ),
              const SizedBox(height: 12),
              SectionCard(
                title: 'Audit Logs (Redacted) (${logs.length})',
                child: logs.isEmpty
                    ? const Text('No audit logs recorded.')
                    : Column(
                        children: logs
                            .take(20)
                            .map(
                              (AuditLogEntry l) => ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: Icon(
                                  l.succeeded
                                      ? Icons.check_circle_outline
                                      : Icons.warning_amber_outlined,
                                ),
                                title: Text(l.eventType),
                                subtitle: Text(l.note),
                              ),
                            )
                            .toList(),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
