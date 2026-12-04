import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/utils/text/wave_reveal.dart';

import '../data/onboarding_wave_lines.dart';
import '../models/onboarding_models.dart';

typedef OnboardingLineFor =
    String? Function(OnboardingQuestion answered, Map<String, dynamic> answers);

class OnboardingWaveProvider extends ChangeNotifier {
  OnboardingWaveProvider({OnboardingLineFor? lineFor})
    : _lineFor = lineFor ?? OnboardingWaveLines.lineFor;

  final OnboardingLineFor _lineFor;

  String? _line;
  int _turn = 0;
  bool _isThinking = false;
  Timer? _pending;
  Timer? _hide;

  String? get line => _line;
  int get turn => _turn;
  bool get isThinking => _isThinking;

  void answered(
    OnboardingQuestion page,
    String changedId,
    Object? previous,
    Map<String, dynamic> answers,
  ) {
    final answered = _find(page, changedId);
    if (answered == null) return;
    if (previous == null && _isSlider(answered)) return;

    _cancel();
    _line = null;
    _isThinking = true;
    notifyListeners();
    _pending = Timer(
      _isContinuous(answered)
          ? AppMotion.onboardingReactSettle
          : AppMotion.onboardingReactTap,
      () => _speak(answered, answers),
    );
  }

  void dismiss() {
    _cancel();
    if (_line == null && !_isThinking) return;
    _line = null;
    _isThinking = false;
    notifyListeners();
  }

  void _speak(OnboardingQuestion answered, Map<String, dynamic> answers) {
    final line = _lineFor(answered, answers);
    _isThinking = false;
    _line = line;
    if (line != null) {
      _turn++;
      _hide = Timer(
        WaveReveal.durationFor(line) + AppMotion.onboardingReactHold,
        dismiss,
      );
    }
    notifyListeners();
  }

  OnboardingQuestion? _find(OnboardingQuestion page, String id) {
    if (page.id == id) return page;
    for (final sub in page.subQuestions ?? const <OnboardingQuestion>[]) {
      if (sub.id == id) return sub;
    }
    return null;
  }

  bool _isSlider(OnboardingQuestion question) =>
      question.inputType == InputType.numberSlider ||
      question.inputType == InputType.inlineSlider;

  bool _isContinuous(OnboardingQuestion question) =>
      _isSlider(question) ||
      question.inputType == InputType.text ||
      question.inputType == InputType.datePicker;

  void _cancel() {
    _pending?.cancel();
    _hide?.cancel();
    _pending = null;
    _hide = null;
  }

  @override
  void dispose() {
    _cancel();
    super.dispose();
  }
}
