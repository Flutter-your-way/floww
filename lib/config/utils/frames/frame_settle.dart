import 'dart:async';

import 'package:flutter/scheduler.dart';

import 'package:floww/config/constants/app_motion.dart';

class FrameSettle {
  FrameSettle._();

  static Future<void> wait(Duration limit) {
    final completer = Completer<void>();
    final scheduler = SchedulerBinding.instance;
    Duration? first;
    Duration? last;
    var steady = 0;

    void onFrame(Duration now) {
      final start = first ??= now;
      final previous = last;
      last = now;
      if (previous != null) {
        steady = now - previous <= AppMotion.steadyFrame ? steady + 1 : 0;
      }
      if (steady >= AppMotion.steadyFrameCount || now - start >= limit) {
        completer.complete();
        return;
      }
      scheduler.scheduleFrameCallback(onFrame);
    }

    scheduler.scheduleFrameCallback(onFrame);
    return completer.future;
  }
}
