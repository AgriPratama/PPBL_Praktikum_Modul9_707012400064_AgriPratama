import 'package:flutter/material.dart';

class SensorStatusChip extends StatelessWidget {
  const SensorStatusChip({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'Siaga' => Colors.red,
      'Waspada' => Colors.orange,
      _ => Colors.green,
    };
    return Chip(
      label: Text(status),
      avatar: Icon(Icons.circle, color: color, size: 12),
      side: BorderSide(color: color.withValues(alpha: 0.35)),
      backgroundColor: color.withValues(alpha: 0.08),
    );
  }
}
