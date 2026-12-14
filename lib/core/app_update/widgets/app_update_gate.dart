import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/core/app_update/providers/app_update_provider.dart';
import 'package:floww/core/app_update/views/force_update_view.dart';

class AppUpdateGate extends StatelessWidget {
  const AppUpdateGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isRequired = context.select<AppUpdateProvider, bool>(
      (provider) => provider.isRequired,
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(
          offstage: isRequired,
          child: TickerMode(
            enabled: !isRequired,
            child: ExcludeFocus(excluding: isRequired, child: child),
          ),
        ),
        if (isRequired) const ForceUpdateView(),
      ],
    );
  }
}
