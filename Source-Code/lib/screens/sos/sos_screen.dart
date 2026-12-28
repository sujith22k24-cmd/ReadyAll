import 'package:flutter/material.dart';

import '../../models/sos_request.dart';
import '../../models/trusted_contact.dart';
import '../../state/readyall_controller.dart';
import '../../widgets/section_card.dart';

/// Deliberate, consent-gated SOS assistance screen.
///
/// Clearly informs users that ReadyAll logs the request in the backend and
/// does NOT automatically dispatch emergency services.
class SosScreen extends StatefulWidget {
  const SosScreen({super.key, required this.controller});

  final ReadyAllController controller;

  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends State<SosScreen> {
  final TextEditingController _description = TextEditingController();
  final Set<String> _selectedNeeds = <String>{};
  bool _confirmCheck = false;

  static const List<String> _quickNeeds = <String>[
    'Wheelchair transfer',
    'Cannot use stairs',
    'Guide / sighted assistance',
    'Written communication',
    'Medical support',
  ];

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  Future<void> _sendSos() async {
    if (!_confirmCheck) return;
    final List<String> contactIds = widget.controller.state.contacts
        .map((TrustedContact c) => c.id)
        .toList();
    final bool ok = await widget.controller.sendSos(
      description: _description.text.trim().isEmpty
          ? 'Emergency assistance requested via ReadyAll.'
          : _description.text.trim(),
      assistanceNeeds: _selectedNeeds.toList(),
      contactIds: contactIds,
    );
    if (ok && mounted) {
      _description.clear();
      setState(() {
        _confirmCheck = false;
        _selectedNeeds.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'SOS request logged. Call local emergency services directly if in immediate danger.',
          ),
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.controller.errorMessage ??
                'Could not submit SOS request. Please try again.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('SOS Assistance')),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (BuildContext context, _) {
          final List<SosRequest> history = widget.controller.sosRequests;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              Card(
                color: scheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Important: ReadyAll records your SOS request in the backend '
                    'for your trusted contacts and authorized admins. It does NOT '
                    'automatically dial or dispatch real emergency services.',
                    style: TextStyle(
                      color: scheme.onErrorContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (widget.controller.isDevBypassActive) ...<Widget>[
                Card(
                  color: scheme.secondaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      'Development mode: Login is skipped. Submitting SOS to the '
                      'backend still requires signing in with an account.',
                      style: TextStyle(color: scheme.onSecondaryContainer),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              SectionCard(
                title: 'Create Assistance Request',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    TextField(
                      controller: _description,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'What assistance do you need?',
                        hintText: 'Describe your situation clearly...',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _quickNeeds
                          .map(
                            (String need) => FilterChip(
                              label: Text(need),
                              selected: _selectedNeeds.contains(need),
                              onSelected: (bool selected) {
                                setState(() {
                                  if (selected) {
                                    _selectedNeeds.add(need);
                                  } else {
                                    _selectedNeeds.remove(need);
                                  }
                                });
                              },
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 12),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: _confirmCheck,
                      title: const Text(
                        'I confirm I want to log this SOS assistance request.',
                      ),
                      onChanged: (bool? v) =>
                          setState(() => _confirmCheck = v ?? false),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: scheme.error,
                        foregroundColor: scheme.onError,
                      ),
                      onPressed: (_confirmCheck && !widget.controller.isBusy)
                          ? _sendSos
                          : null,
                      icon: const Icon(Icons.sos),
                      label: const Text('Submit SOS Request'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SectionCard(
                title: 'My SOS History (${history.length})',
                child: history.isEmpty
                    ? const Text('No SOS requests recorded.')
                    : Column(
                        children: history
                            .map(
                              (SosRequest r) => ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(r.description),
                                subtitle: Text('Status: ${r.status}'),
                                trailing: r.status == 'pending'
                                    ? Wrap(
                                        spacing: 4,
                                        children: <Widget>[
                                          TextButton(
                                            onPressed: () => widget.controller
                                                .updateSosStatus(
                                              r.id,
                                              'resolved',
                                            ),
                                            child: const Text('Resolve'),
                                          ),
                                          TextButton(
                                            onPressed: () => widget.controller
                                                .updateSosStatus(
                                              r.id,
                                              'cancelled',
                                            ),
                                            child: const Text('Cancel'),
                                          ),
                                        ],
                                      )
                                    : Chip(label: Text(r.status)),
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
