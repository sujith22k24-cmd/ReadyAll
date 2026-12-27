import 'package:flutter/material.dart';

/// Reusable accessible chip for displaying mobility, medical, or communication tags.
class AccessibilityChip extends StatelessWidget {
  const AccessibilityChip({
    super.key,
    required this.label,
    this.icon,
  });

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: icon != null ? Icon(icon, size: 18) : null,
      label: Text(label),
    );
  }
}
