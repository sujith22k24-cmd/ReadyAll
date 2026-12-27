import 'package:flutter/material.dart';

import '../../models/trusted_contact.dart';
import '../../state/readyall_controller.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/section_card.dart';
import 'contact_form_dialog.dart';
import 'share_preview_sheet.dart';

/// Trusted contacts directory, consent-based sharing, and revocation history.
class ContactsShareScreen extends StatelessWidget {
  const ContactsShareScreen({super.key, required this.controller});

  final ReadyAllController controller;

  Future<void> _openForm(BuildContext context, {TrustedContact? existing}) async {
    final TrustedContact? result =
        await ContactFormDialog.show(context, existing: existing);
    if (result != null) {
      await controller.saveContact(result, isNew: existing == null);
    }
  }

  Future<void> _confirmDelete(BuildContext context, TrustedContact c) async {
    final bool? yes = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmDialog(
        title: 'Delete contact?',
        message: 'Remove ${c.name} from your trusted contacts?',
        confirmLabel: 'Delete',
      ),
    );
    if (yes == true) {
      await controller.deleteContact(c.id);
    }
  }

  void _openSharePreview(BuildContext context, TrustedContact c) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => SharePreviewSheet(controller: controller, contact: c),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, _) {
        final List<TrustedContact> contacts = controller.state.contacts;
        final List<ShareRecord> shares = controller.shareHistory;

        return Scaffold(
          appBar: AppBar(title: const Text('Contacts & Share')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openForm(context),
            icon: const Icon(Icons.person_add_outlined),
            label: const Text('Add Contact'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            children: <Widget>[
              if (contacts.isEmpty)
                const SectionCard(
                  title: 'No trusted contacts yet',
                  child: Text(
                    'Add neighbours, caregivers, family, or workplace wardens '
                    'and choose exactly what information each contact may receive.',
                  ),
                )
              else
                ...contacts.map(
                  (TrustedContact c) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SectionCard(
                      title: c.name,
                      trailing: Chip(label: Text(c.role.label)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text('Phone: ${c.phone}'),
                          if (c.email.isNotEmpty) Text('Email: ${c.email}'),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: <Widget>[
                              if (c.shareMobility)
                                const Chip(label: Text('Mobility')),
                              if (c.shareMedical)
                                const Chip(label: Text('Medical')),
                              if (c.shareCommunication)
                                const Chip(label: Text('Communication')),
                              if (c.shareEvacuation)
                                const Chip(label: Text('Evacuation')),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: <Widget>[
                              FilledButton.icon(
                                icon: const Icon(Icons.share_outlined),
                                label: const Text('Preview & Share'),
                                onPressed: () => _openSharePreview(context, c),
                              ),
                              OutlinedButton.icon(
                                icon: const Icon(Icons.edit_outlined),
                                label: const Text('Edit'),
                                onPressed: () =>
                                    _openForm(context, existing: c),
                              ),
                              TextButton.icon(
                                icon: const Icon(Icons.delete_outline),
                                label: const Text('Delete'),
                                onPressed: () => _confirmDelete(context, c),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              SectionCard(
                title: 'Share History (${shares.length})',
                child: shares.isEmpty
                    ? const Text('No sharing events recorded yet.')
                    : Column(
                        children: shares
                            .map(
                              (ShareRecord s) => ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(s.contactName),
                                subtitle: Text(
                                  'Fields: ${s.includedFields.join(', ')} • Status: ${s.status}',
                                ),
                                trailing: s.isActive
                                    ? TextButton(
                                        onPressed: () =>
                                            controller.revokeShare(s.id),
                                        child: const Text('Revoke'),
                                      )
                                    : const Chip(label: Text('Revoked')),
                              ),
                            )
                            .toList(),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
