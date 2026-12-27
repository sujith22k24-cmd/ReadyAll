import 'package:flutter/material.dart';

import '../../core/utils/validators.dart';
import '../../models/trusted_contact.dart';

/// Dialog for creating or editing a trusted contact and their privacy flags.
class ContactFormDialog extends StatefulWidget {
  const ContactFormDialog({super.key, this.existing});

  final TrustedContact? existing;

  static Future<TrustedContact?> show(
    BuildContext context, {
    TrustedContact? existing,
  }) {
    return showDialog<TrustedContact>(
      context: context,
      builder: (_) => ContactFormDialog(existing: existing),
    );
  }

  @override
  State<ContactFormDialog> createState() => _ContactFormDialogState();
}

class _ContactFormDialogState extends State<ContactFormDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _email;
  late final TextEditingController _notes;
  late ContactRole _role;
  late bool _shareMobility;
  late bool _shareMedical;
  late bool _shareCommunication;
  late bool _shareEvacuation;

  @override
  void initState() {
    super.initState();
    final TrustedContact? e = widget.existing;
    _name = TextEditingController(text: e?.name ?? '');
    _phone = TextEditingController(text: e?.phone ?? '');
    _email = TextEditingController(text: e?.email ?? '');
    _notes = TextEditingController(text: e?.notes ?? '');
    _role = e?.role ?? ContactRole.neighbour;
    _shareMobility = e?.shareMobility ?? true;
    _shareMedical = e?.shareMedical ?? false; // Privacy default: opt-in only
    _shareCommunication = e?.shareCommunication ?? true;
    _shareEvacuation = e?.shareEvacuation ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      TrustedContact(
        id: widget.existing?.id ?? '',
        name: _name.text.trim(),
        role: _role,
        phone: _phone.text.trim(),
        email: _email.text.trim(),
        notes: _notes.text.trim(),
        priority: widget.existing?.priority ?? 1,
        shareMobility: _shareMobility,
        shareMedical: _shareMedical,
        shareCommunication: _shareCommunication,
        shareEvacuation: _shareEvacuation,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing == null ? 'Add Trusted Contact' : 'Edit Contact'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TextFormField(
                controller: _name,
                validator: (String? v) => Validators.requiredField(v, label: 'Name'),
                decoration: const InputDecoration(labelText: 'Full Name'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<ContactRole>(
                initialValue: _role,
                decoration: const InputDecoration(labelText: 'Role'),
                items: ContactRole.values
                    .map(
                      (ContactRole r) => DropdownMenuItem<ContactRole>(
                        value: r,
                        child: Text(r.label),
                      ),
                    )
                    .toList(),
                onChanged: (ContactRole? v) {
                  if (v != null) setState(() => _role = v);
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                validator: Validators.phone,
                decoration: const InputDecoration(labelText: 'Phone Number'),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                validator: (String? v) => Validators.email(v, required: false),
                decoration:
                    const InputDecoration(labelText: 'Email (optional)'),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _notes,
                decoration: const InputDecoration(labelText: 'Notes (optional)'),
              ),
              const SizedBox(height: 12),
              Text(
                'Sharing Permissions',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Mobility needs'),
                value: _shareMobility,
                onChanged: (bool v) => setState(() => _shareMobility = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Medical & allergies (opt-in)'),
                value: _shareMedical,
                onChanged: (bool v) => setState(() => _shareMedical = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Communication needs'),
                value: _shareCommunication,
                onChanged: (bool v) => setState(() => _shareCommunication = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Evacuation plan'),
                value: _shareEvacuation,
                onChanged: (bool v) => setState(() => _shareEvacuation = v),
              ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
