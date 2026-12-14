import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/core/safety/providers/safety_provider.dart';
import 'package:floww/core/safety/services/safety_service.dart';
import 'package:floww/core/safety/views/stop_sign_emergency_sheet.dart';
import 'package:floww/core/safety/views/stop_signs_sheet.dart';

class StopSignFlow {
  StopSignFlow._();

  static Future<bool> run(
    BuildContext context, {
    required Future<void> Function() endSession,
  }) async {
    HapticManager.medium();
    final safety = context.read<SafetyProvider>();
    final choice = await StopSignsSheet.show(context);
    if (choice == null) return false;
    final symptom = choice.symptom;
    if (symptom != null) {
      try {
        await safety.reportStopSign(symptom);
      } on SafetyException catch (error) {
        debugPrint('StopSignFlow report failed: $error');
      }
    }
    await endSession();
    if (!context.mounted) return true;
    final action = await StopSignEmergencySheet.show(
      context,
      isStopSign: choice.isStopSign,
    );
    if (action == StopSignEmergencyAction.call) await safety.callEmergency();
    return true;
  }
}
