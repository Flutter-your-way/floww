import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';

import 'package:floww/core/recovery/models/muscle_group.dart';
import 'package:floww/core/recovery/widgets/anatomy/anatomy_camera.dart';

class AnatomyMotion extends ChangeNotifier {
  AnatomyMotion({required double yaw}) : _yaw = yaw, _target = yaw;

  static const double _stiffness = 110;
  static const double _damping = 21;
  static const double _friction = 2.2;
  static const double _settle = 0.002;
  static const double _drift = 0.02;
  static const double _maxSpin = 14;
  static const double _pitchLimit = 0.5;
  static const double _zoomMin = 1;
  static const double _zoomMax = 2.6;
  static const double _zoomReturn = 12;
  static const double _step = 1 / 240;
  static const double _maxFrame = 1 / 20;
  static const double _fullTurn = math.pi * 2;

  double _yaw;
  double _pitch = 0;
  double _zoom = 1;
  Offset _pan = Offset.zero;
  double _yawVelocity = 0;
  double _pitchVelocity = 0;
  double _target;
  bool _seeking = false;
  bool _held = false;
  double _reveal = 1;
  double _revealSeconds = 0;
  MuscleGroup? _focus;
  AnatomyFrame? _frame;
  AnatomyFrame? _frameFrom;
  AnatomyFrame? _frameTo;
  double _frameProgress = 1;
  double _frameSeconds = 0;
  Curve _frameCurve = Curves.linear;
  double _closeness = 0;
  double _closenessFrom = 0;
  double _closenessTo = 0;
  double _zoomFrom = 1;
  Offset _panFrom = Offset.zero;
  double spin = 0;

  double get yaw => _yaw;

  double get zoom => _zoom;

  double get reveal => _reveal;

  bool get isHeld => _held;

  double get closeness => _closeness;

  AnatomyCamera get camera => AnatomyCamera(
    yaw: _yaw,
    pitch: _pitch,
    zoom: _zoom,
    pan: _pan,
    focus: _focus,
    frame: _frame,
  );

  bool get isSettled {
    if (_reveal < 1 || _frameProgress < 1) return false;
    if (_held) return true;
    if (spin != 0) return false;
    if (_seeking || _yawVelocity != 0) return false;
    if (_pitch.abs() > _settle || _pitchVelocity.abs() > _settle) return false;
    if (_zoom < _zoomMin) return false;
    return _zoom > _zoomMin || _pan == Offset.zero;
  }

  set focus(MuscleGroup? focus) {
    if (_focus == focus) return;
    _focus = focus;
    notifyListeners();
  }

  void refresh() => notifyListeners();

  void intro({required double turn, required Duration duration}) {
    _yaw = _target - turn;
    _seeking = true;
    _reveal = 0;
    _revealSeconds = duration.inMicroseconds / Duration.microsecondsPerSecond;
  }

  void frameTo(
    AnatomyFrame target, {
    required AnatomyFrame from,
    required bool close,
    required Duration duration,
    required Curve curve,
  }) {
    _frameFrom = _frame ?? from;
    _frameTo = target;
    _frameProgress = 0;
    _frameSeconds = duration.inMicroseconds / Duration.microsecondsPerSecond;
    _frameCurve = curve;
    _closenessFrom = _closeness;
    _closenessTo = close ? 1 : 0;
    _zoomFrom = _zoom;
    _panFrom = _pan;
  }

  void seek(double yaw) {
    _target = _nearest(yaw);
    _seeking = true;
  }

  void jump(double yaw) {
    _yaw = yaw;
    _target = yaw;
    _yawVelocity = 0;
    _seeking = false;
    notifyListeners();
  }

  void hold() {
    _held = true;
    _seeking = false;
    _yawVelocity = 0;
    _pitchVelocity = 0;
  }

  void rotate(double yawDelta, double pitchDelta) {
    _yaw += yawDelta;
    _pitch = (_pitch + pitchDelta).clamp(-_pitchLimit, _pitchLimit);
    notifyListeners();
  }

  void scale(double zoom, Offset panDelta) {
    _zoom = zoom.clamp(_zoomMin * 0.8, _zoomMax);
    _pan += panDelta;
    notifyListeners();
  }

  void release({double yawVelocity = 0, double? home}) {
    _held = false;
    _yawVelocity = yawVelocity.clamp(-_maxSpin, _maxSpin);
    if (home != null) seek(home);
  }

  void step(double seconds) {
    var remaining = math.min(seconds, _maxFrame);
    while (remaining > 0) {
      final h = math.min(_step, remaining);
      remaining -= h;
      _integrate(h);
    }
    if (_seeking &&
        (_yaw - _target).abs() < _settle &&
        _yawVelocity.abs() < _settle) {
      _yaw = _target;
      _yawVelocity = 0;
      _seeking = false;
    }
    if (!_seeking && _yawVelocity.abs() < _drift) _yawVelocity = 0;
    if (_pitch.abs() < _settle && _pitchVelocity.abs() < _settle) {
      _pitch = 0;
      _pitchVelocity = 0;
    }
    if (_zoom <= _zoomMin && (_pan.distance < _settle)) {
      _zoom = math.max(_zoom, _zoomMin);
      _pan = Offset.zero;
    }
    notifyListeners();
  }

  void _integrate(double h) {
    if (_revealSeconds > 0) {
      _reveal = math.min(1, _reveal + h / _revealSeconds);
    }
    _advanceFrame(h);
    if (_held) return;
    if (_seeking) {
      final force = -_stiffness * (_yaw - _target) - _damping * _yawVelocity;
      _yawVelocity += force * h;
    } else {
      _yawVelocity *= math.exp(-_friction * h);
      if (spin != 0) _yaw = (_yaw + spin * h) % _fullTurn;
    }
    _yaw += _yawVelocity * h;
    final pitchForce = -_stiffness * _pitch - _damping * _pitchVelocity;
    _pitchVelocity += pitchForce * h;
    _pitch += _pitchVelocity * h;
    final ease = math.min(1.0, _zoomReturn * h);
    if (_zoom < _zoomMin) _zoom += (_zoomMin - _zoom) * ease;
    if (_zoom <= _zoomMin + _settle) {
      _pan = Offset.lerp(_pan, Offset.zero, ease)!;
    }
  }

  void _advanceFrame(double h) {
    final from = _frameFrom;
    final to = _frameTo;
    if (_frameProgress >= 1 || from == null || to == null) return;
    _frameProgress = _frameSeconds <= 0
        ? 1
        : math.min(1, _frameProgress + h / _frameSeconds);
    final t = _frameCurve.transform(_frameProgress);
    _frame = from.lerp(to, t);
    _closeness = lerpDouble(_closenessFrom, _closenessTo, t)!;
    if (_held) return;
    _zoom = lerpDouble(_zoomFrom, _zoomMin, t)!;
    _pan = Offset.lerp(_panFrom, Offset.zero, t)!;
  }

  double _nearest(double yaw) =>
      yaw + _fullTurn * ((_yaw - yaw) / _fullTurn).roundToDouble();
}
