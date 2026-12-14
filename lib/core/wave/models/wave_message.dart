import 'package:floww/core/wave/models/wave_card_data.dart';

sealed class WaveMessage {
  const WaveMessage({required this.id, required this.timestamp});

  final String id;
  final DateTime timestamp;
}

class WaveUserMessage extends WaveMessage {
  const WaveUserMessage({
    required super.id,
    required super.timestamp,
    required this.text,
  });

  final String text;
}

class WaveReplyMessage extends WaveMessage {
  const WaveReplyMessage({
    required super.id,
    required super.timestamp,
    required this.text,
    required this.chunks,
  });

  final String text;
  final List<String> chunks;
}

class WaveDailyBriefMessage extends WaveMessage {
  const WaveDailyBriefMessage({
    required super.id,
    required super.timestamp,
    required this.brief,
    this.intro,
  });

  final WaveDailyBrief brief;
  final String? intro;
}

class WavePlanMessage extends WaveMessage {
  const WavePlanMessage({
    required super.id,
    required super.timestamp,
    required this.title,
    required this.items,
  });

  final String title;
  final List<WavePlanItem> items;
}

class WaveInjurySwapMessage extends WaveMessage {
  const WaveInjurySwapMessage({
    required super.id,
    required super.timestamp,
    required this.swap,
  });

  final WaveInjurySwap swap;
}

class WaveConfirmationMessage extends WaveMessage {
  const WaveConfirmationMessage({
    required super.id,
    required super.timestamp,
    required this.title,
    required this.detail,
    this.action,
    this.tone = WaveConfirmationTone.success,
  });

  final String title;
  final String detail;
  final WaveConfirmationAction? action;
  final WaveConfirmationTone tone;
}

class WaveActionPromptMessage extends WaveMessage {
  const WaveActionPromptMessage({
    required super.id,
    required super.timestamp,
    required this.title,
    required this.detail,
    this.isPlanApproval = false,
    this.replacesPlan = false,
  });

  final String title;
  final String detail;
  final bool isPlanApproval;
  final bool replacesPlan;
}

class WaveCheckInMessage extends WaveMessage {
  const WaveCheckInMessage({
    required super.id,
    required super.timestamp,
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;
}

class WaveScoreReportMessage extends WaveMessage {
  const WaveScoreReportMessage({
    required super.id,
    required super.timestamp,
    required this.report,
  });

  final WaveScoreReport report;
}

class WaveMealLogMessage extends WaveMessage {
  const WaveMealLogMessage({
    required super.id,
    required super.timestamp,
    required this.title,
    required this.subtitle,
    required this.foods,
  });

  final String title;
  final String subtitle;
  final List<WaveQuickFood> foods;
}

class WaveDietPlanMessage extends WaveMessage {
  const WaveDietPlanMessage({
    required super.id,
    required super.timestamp,
    required this.plan,
  });

  final WaveDietPlan plan;
}
