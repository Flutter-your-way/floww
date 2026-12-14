import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/core/safety/providers/safety_provider.dart';
import 'package:floww/core/safety/views/training_locked_view.dart';

class SafetyGate extends StatefulWidget {
  const SafetyGate({super.key, required this.child});

  final Widget child;

  @override
  State<SafetyGate> createState() => _SafetyGateState();
}

class _SafetyGateState extends State<SafetyGate> {
  late final bool _lockedOnOpen = context.read<SafetyProvider>().isLocked;

  @override
  Widget build(BuildContext context) {
    final isLocked = context.select<SafetyProvider, bool>(
      (safety) => safety.isLocked,
    );
    if (_lockedOnOpen && isLocked) return const TrainingLockedView();
    return widget.child;
  }
}
