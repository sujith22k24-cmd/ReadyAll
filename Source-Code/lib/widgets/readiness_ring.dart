import 'package:flutter/material.dart';

/// Visual circular indicator showing overall emergency readiness percentage.
class ReadinessRing extends StatelessWidget {
  const ReadinessRing({super.key, required this.progress});

  /// Value between 0.0 and 1.0.
  final double progress;

  @override
  Widget build(BuildContext context) {
    final int percent = (progress.clamp(0.0, 1.0) * 100).round();
    return Semantics(
      label: 'Emergency readiness $percent percent',
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          SizedBox(
            width: 72,
            height: 72,
            child: CircularProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              strokeWidth: 7,
            ),
          ),
          Text('$percent%', style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}
