import 'package:flutter/material.dart';

/// Compact completion badge that pairs text with an icon for accessibility.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.isComplete,
  });

  final String label;
  final bool isComplete;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(
        isComplete ? Icons.check_circle_outline : Icons.pending_outlined,
        size: 18,
      ),
      label: Text(label),
    );
  }
}
