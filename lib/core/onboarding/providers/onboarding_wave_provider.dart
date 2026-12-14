import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:floww/config/constants/app_constants.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/utils/text/wave_line_budget.dart';
import 'package:floww/config/utils/text/wave_reveal.dart';

import '../data/onboarding_wave_lines.dart';
import '../data/onboarding_wave_openers.dart';
import '../models/onboarding_models.dart';
import '../models/onboarding_wave_request.dart';

typedef OnboardingLineFor =
    String? Function(OnboardingQuestion answered, Map<String, dynamic> answers);
typedef OnboardingAiReply =
    Future<String?> Function(OnboardingWaveRequest request);

class OnboardingWaveProvider extends ChangeNotifier {
  OnboardingWaveProvider({
    OnboardingLineFor? lineFor,
    OnboardingWaveOpeners? openers,
    this.aiReply,
  }) : _lineFor = lineFor ?? OnboardingWaveLines.lineFor,
       _openers = openers ?? OnboardingWaveOpeners();

  static const int _recentLimit = 4;
  static const int _contextLimit = 8;
  static const String _nameId = 'name';

  final OnboardingLineFor _lineFor;
  final OnboardingWaveOpeners _openers;
  final OnboardingAiReply? aiReply;
  final List<String> _recent = [];
  final Map<String, String> _context = {};
  final Map<String, String> _lastChanged = {};
  final Map<String, _PreparedLine> _prepared = {};
  int _cycle = 0;
  bool _disposed = false;

  String? _line;
  int _turn = 0;
  bool _isThinking = false;
  bool _isListening = false;
  bool _isAsking = true;
  Timer? _pending;
  Timer? _done;
  Timer? _listen;
  Timer? _prepare;

  String? get line => _line;
  int get turn => _turn;
  bool get isThinking => _isThinking;
  bool get isAsking => _isAsking;
  bool get isListening => _isListening;
  bool get isSpeaking => _isAsking || _isThinking || _line != null;
  bool get isHolding => _isThinking || _line != null;

  static Duration readTimeFor(String line) {
    final words = WaveReveal.tokensOf(line).length;
    final reading = AppMotion.onboardingReadPerWord * words;
    final clamped = reading < AppMotion.onboardingReadMin
        ? AppMotion.onboardingReadMin
        : reading > AppMotion.onboardingReadMax
        ? AppMotion.onboardingReadMax
        : reading;
    return WaveReveal.durationFor(
          line,
          perWord: AppMotion.onboardingRevealPerWord,
        ) +
        clamped;
  }

  void ask() {
    dismiss();
    if (_isAsking) return;
    _isAsking = true;
    notifyListeners();
  }

  void skip() {
    if (_line == null) return;
    ask();
  }

  void finishAsking() {
    if (!_isAsking) return;
    _isAsking = false;
    notifyListeners();
  }

  void answered(
    OnboardingQuestion page,
    String changedId,
    Object? previous,
    Map<String, dynamic> answers,
  ) {
    final answered = _find(page, changedId);
    if (answered == null) return;
    if (previous == null && _isSlider(answered)) return;
    _lastChanged[page.id] = answered.id;
    _prepare?.cancel();
    _prepare = Timer(
      _isContinuous(answered)
          ? AppMotion.onboardingReactSettle
          : AppMotion.onboardingReactTap,
      () => _prepareFor(page, answers),
    );
    _listen?.cancel();
    _listen = Timer(AppMotion.onboardingReactSettle, () {
      _isListening = false;
      notifyListeners();
    });
    if (_isListening) return;
    _isListening = true;
    notifyListeners();
  }

  void react(OnboardingQuestion page, Map<String, dynamic> answers) {
    _prepare?.cancel();
    final prepared = _preparedFor(page, Map<String, dynamic>.of(answers));
    if (prepared == null) {
      ask();
      return;
    }
    _cancel();
    _line = null;
    _isAsking = false;
    _isListening = false;
    final ready = prepared.value;
    if (prepared.isDone && ready != null) {
      _show(ready);
      return;
    }
    if (prepared.isDone) {
      ask();
      return;
    }
    _isThinking = true;
    notifyListeners();
    final cycle = _cycle;
    prepared.line.then((line) {
      if (_disposed || cycle != _cycle) return;
      if (line == null) {
        _isThinking = false;
        ask();
        return;
      }
      _show(line);
    });
  }

  void _prepareFor(OnboardingQuestion page, Map<String, dynamic> answers) {
    if (_disposed) return;
    _preparedFor(page, Map<String, dynamic>.of(answers));
  }

  _PreparedLine? _preparedFor(
    OnboardingQuestion page,
    Map<String, dynamic> answers,
  ) {
    final answered = _reactTarget(page, answers);
    if (answered == null) return null;
    final key =
        '${answered.id}|${OnboardingWaveLines.answerText(answered, answers)}';
    final existing = _prepared[page.id];
    if (existing != null && existing.key == key) return existing;
    final base = _lineFor(answered, answers);
    final prepared = _PreparedLine(
      key,
      base == null ? Future.value(null) : _compose(answered, answers, base),
    );
    _prepared[page.id] = prepared;
    return prepared;
  }

  void dismiss() {
    _cancel();
    if (_line == null && !_isThinking) return;
    _line = null;
    _isThinking = false;
    notifyListeners();
  }

  OnboardingQuestion? _reactTarget(
    OnboardingQuestion page,
    Map<String, dynamic> answers,
  ) {
    if (OnboardingWaveLines.readsWholeScreen(page)) {
      return OnboardingWaveLines.answerText(page, answers) == null
          ? null
          : page;
    }
    final changed = _lastChanged[page.id];
    if (changed != null) {
      final found = _find(page, changed);
      if (found != null) return found;
    }
    if (answers[page.id] != null) return page;
    final subs = page.subQuestions ?? const <OnboardingQuestion>[];
    for (final sub in subs.reversed) {
      if (answers[sub.id] != null) return sub;
    }
    return null;
  }

  Future<String?> _compose(
    OnboardingQuestion answered,
    Map<String, dynamic> answers,
    String base,
  ) async {
    final scripted = _openers.decorate(base, answered.id, answers);
    final reply = OnboardingWaveLines.isScriptedOnly(answered.id)
        ? null
        : await _askAi(answered, answers, scripted);
    return reply ?? scripted;
  }

  Future<String?> _askAi(
    OnboardingQuestion answered,
    Map<String, dynamic> answers,
    String scripted,
  ) async {
    final aiReply = this.aiReply;
    final answer = OnboardingWaveLines.answerText(answered, answers);
    if (answer != null) _remember(answered, answer);
    if (aiReply == null || answer == null) return null;
    final name = answers[_nameId];
    try {
      return await aiReply(
            OnboardingWaveRequest(
              questionId: answered.id,
              question: answered.title,
              answer: answer,
              draft: scripted,
              read: OnboardingWaveLines.readFor(answered, answers),
              name: name is String && name.trim().isNotEmpty
                  ? name.trim().split(' ').first
                  : null,
              recent: List.of(_recent),
              context: _contextExcept(answered.id),
            ),
          )
          .then<String?>((reply) => reply)
          .timeout(AppMotion.onboardingAiBudget, onTimeout: () => null);
    } catch (_) {
      return null;
    }
  }

  void _remember(OnboardingQuestion answered, String answer) {
    if (answered.id == _nameId ||
        OnboardingWaveOpeners.isSensitive(answered.id)) {
      return;
    }
    _context.remove(answered.id);
    _context[answered.id] = '${answered.title} Answer: ${answer.trim()}';
    while (_context.length > _contextLimit + 1) {
      _context.remove(_context.keys.first);
    }
  }

  List<String> _contextExcept(String id) => [
    for (final entry in _context.entries)
      if (entry.key != id) entry.value,
  ].reversed.take(_contextLimit).toList().reversed.toList();

  void _show(String reply) {
    final line = WaveLineBudget.fit(reply, AppLimits.onboardingWaveLineChars);
    _isThinking = false;
    _line = line;
    _turn++;
    _recent.add(line);
    if (_recent.length > _recentLimit) _recent.removeAt(0);
    _done = Timer(readTimeFor(line), ask);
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
    _cycle++;
    _pending?.cancel();
    _done?.cancel();
    _pending = null;
    _done = null;
  }

  @override
  void notifyListeners() {
    if (_disposed) return;
    super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _cancel();
    _listen?.cancel();
    _prepare?.cancel();
    super.dispose();
  }
}

class _PreparedLine {
  _PreparedLine(this.key, this.line) {
    line.then((value) {
      this.value = value;
      isDone = true;
    });
  }

  final String key;
  final Future<String?> line;
  String? value;
  bool isDone = false;
}
