import 'dart:async';
import 'dart:math' as math;

import 'package:floww/config/constants/app_motion.dart';

class HoldRepeater {
  HoldRepeater({required this.onTick});

  final bool Function() onTick;

  Timer? _timer;
  int _ticks = 0;

  bool get isRunning => _timer != null;

  void start() {
    stop();
    if (!onTick()) return;
    _ticks = 0;
    _schedule();
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  Duration get _nextDelay {
    final start = AppMotion.holdRepeatStart.inMicroseconds;
    final scaled = start * math.pow(AppMotion.holdRepeatAcceleration, _ticks);
    return Duration(
      microseconds: math.max(
        AppMotion.holdRepeatMin.inMicroseconds,
        scaled.round(),
      ),
    );
  }

  void _schedule() {
    _timer = Timer(_nextDelay, () {
      _ticks++;
      if (onTick()) {
        _schedule();
      } else {
        _timer = null;
      }
    });
  }
}
