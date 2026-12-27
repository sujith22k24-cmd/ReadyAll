import 'package:flutter/material.dart';

/// Result returned from [EvacuationStepDialog].
class EvacuationStepInput {
  const EvacuationStepInput({required this.title, required this.details});
  final String title;
  final String details;
}

/// Dialog for creating an evacuation step.
class EvacuationStepDialog extends StatefulWidget {
  const EvacuationStepDialog({super.key});

  static Future<EvacuationStepInput?> show(BuildContext context) {
    return showDialog<EvacuationStepInput>(
      context: context,
      builder: (_) => const EvacuationStepDialog(),
    );
  }

  @override
  State<EvacuationStepDialog> createState() => _EvacuationStepDialogState();
}

class _EvacuationStepDialogState extends State<EvacuationStepDialog> {
  final TextEditingController _title = TextEditingController();
  final TextEditingController _details = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _details.dispose();
    super.dispose();
  }

  void _save() {
    final String t = _title.text.trim();
    if (t.isEmpty) {
      setState(() => _error = 'Step title is required');
      return;
    }
    Navigator.of(context).pop(
      EvacuationStepInput(title: t, details: _details.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Evacuation Step'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          TextField(
            controller: _title,
            decoration: InputDecoration(
              labelText: 'Step title',
              errorText: _error,
              hintText: 'e.g. Grab backup battery and go-bag',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _details,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Details (optional)',
            ),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Add Step')),
      ],
    );
  }
}
