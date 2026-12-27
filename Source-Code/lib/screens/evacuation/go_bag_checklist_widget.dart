import 'package:flutter/material.dart';

import '../../models/evacuation_plan.dart';
import '../../state/readyall_controller.dart';

/// Interactive go-bag checklist persisted to MongoDB via ReadyAllController.
class GoBagChecklistWidget extends StatelessWidget {
  const GoBagChecklistWidget({
    super.key,
    required this.controller,
    required this.locationType,
    required this.items,
  });

  final ReadyAllController controller;
  final EvacuationLocationType locationType;
  final List<ChecklistItem> items;

  Future<void> _addItem(BuildContext context) async {
    final TextEditingController labelCtrl = TextEditingController();
    final TextEditingController categoryCtrl =
        TextEditingController(text: 'Essentials');
    String? error;

    await showDialog<void>(
      context: context,
      builder: (BuildContext ctx) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return AlertDialog(
              title: const Text('Add Go-Bag Item'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  TextField(
                    controller: labelCtrl,
                    decoration: InputDecoration(
                      labelText: 'Item name',
                      errorText: error,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: categoryCtrl,
                    decoration: const InputDecoration(labelText: 'Category'),
                  ),
                ],
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () async {
                    if (labelCtrl.text.trim().isEmpty) {
                      setState(() => error = 'Item name is required');
                      return;
                    }
                    final bool ok = await controller.addGoBagItem(
                      locationType,
                      labelCtrl.text.trim(),
                      categoryCtrl.text.trim().isEmpty
                          ? 'Essentials'
                          : categoryCtrl.text.trim(),
                    );
                    if (ok && ctx.mounted) Navigator.of(ctx).pop();
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
    labelCtrl.dispose();
    categoryCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (items.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('No go-bag items yet. Add essential supplies below.'),
          )
        else
          ...items.map(
            (ChecklistItem item) => CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: item.isPacked,
              title: Text(item.label),
              subtitle: Text(item.category),
              secondary: IconButton(
                tooltip: 'Delete ${item.label}',
                icon: const Icon(Icons.delete_outline),
                onPressed: () =>
                    controller.deleteGoBagItem(locationType, item.id),
              ),
              onChanged: (_) => controller.toggleGoBagItem(locationType, item),
            ),
          ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.add),
          label: const Text('Add Go-Bag Item'),
          onPressed: () => _addItem(context),
        ),
      ],
    );
  }
}
