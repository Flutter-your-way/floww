import 'package:flutter/foundation.dart';

/// The two plans on the paywall.
enum FlowwPlan {
  yearly('year'),
  monthly('month');

  const FlowwPlan(this.id);

  /// The name used inside the onboarding page.
  final String id;

  static FlowwPlan? fromId(Object? id) => switch (id) {
        'year' => FlowwPlan.yearly,
        'month' => FlowwPlan.monthly,
        _ => null,
      };
}

/// What the store says the plans cost. Never hard code these: read them from
/// the App Store and Google Play (for example through RevenueCat).
@immutable
class FlowwPrices {
  const FlowwPrices({
    required this.yearly,
    required this.monthly,
    required this.currencyCode,
    this.trialDays = 0,
    this.locale,
  });

  final double yearly;
  final double monthly;

  /// ISO code from the store, such as `INR` or `USD`.
  final String currencyCode;

  /// Free days this person can really get. Use 0 when there is no trial or
  /// when it was used before: the words on the paywall change with it.
  final int trialDays;

  /// How numbers are written, such as `en-IN`. The phone's own by default.
  final String? locale;

  Map<String, Object?> toJson(String fallbackLocale) => {
        'year': yearly,
        'month': monthly,
        'code': currencyCode,
        'trialDays': trialDays,
        'locale': locale ?? (currencyCode == 'INR' ? 'en-IN' : fallbackLocale),
      };
}

enum SignInMethod { google, apple, email }

/// What the person asked for on the account screens.
///
/// For [SignInMethod.email] this holds the password. Hand it to your auth
/// service and forget it: never log it or store it.
@immutable
class SignInRequest {
  const SignInRequest({
    required this.method,
    this.createAccount = false,
    this.email,
    this.password,
  });

  final SignInMethod method;

  /// Email only: true for Create Account, false for Sign In.
  final bool createAccount;
  final String? email;
  final String? password;

  @override
  String toString() => 'SignInRequest($method)';
}

@immutable
class SignInResult {
  /// Signed in. With [existingUser] the onboarding stops after "You're in" and
  /// calls [onExistingUser], so people who come back skip the questions.
  const SignInResult.success({
    this.email,
    this.displayName,
    this.existingUser = false,
  })  : ok = true,
        cancelled = false,
        message = null;

  /// The person closed the sign-in sheet. Nothing is shown.
  const SignInResult.cancelled()
      : ok = false,
        cancelled = true,
        email = null,
        displayName = null,
        existingUser = false,
        message = null;

  /// [message] is shown on the screen, so write it for people.
  const SignInResult.failed([this.message])
      : ok = false,
        cancelled = false,
        email = null,
        displayName = null,
        existingUser = false;

  final bool ok;
  final bool cancelled;
  final String? email;
  final String? displayName;
  final bool existingUser;
  final String? message;

  Map<String, Object?> toJson() => {
        'ok': ok,
        'cancelled': cancelled,
        'email': email,
        'name': displayName,
        'existing': existingUser,
        'message': message,
      };
}

/// What Apple Health or Health Connect gave you. Everything is optional.
@immutable
class HealthResult {
  const HealthResult.granted({
    this.weightKg,
    this.heightCm,
    this.birthDate,
    this.stepsToday,
    this.lastSleep,
    this.restingBpm,
  })  : ok = true,
        message = null;

  const HealthResult.denied([this.message])
      : ok = false,
        weightKg = null,
        heightCm = null,
        birthDate = null,
        stepsToday = null,
        lastSleep = null,
        restingBpm = null;

  final bool ok;
  final String? message;

  /// These three are filled in on the next screens, for the person to confirm.
  final double? weightKg;
  final double? heightCm;
  final DateTime? birthDate;

  /// These three are shown on the wearables screen, after the plan.
  final int? stepsToday;
  final Duration? lastSleep;
  final int? restingBpm;

  Map<String, Object?> toJson() => {
        'ok': ok,
        'message': message,
        'weightKg': weightKg,
        'heightCm': heightCm,
        'born': birthDate == null ? null : _isoDay(birthDate!),
        'steps': stepsToday,
        'sleepMinutes': lastSleep?.inMinutes,
        'restingBpm': restingBpm,
      };
}

@immutable
class FlowwTarget {
  const FlowwTarget({
    required this.value,
    required this.min,
    required this.max,
    required this.why,
  });

  final num value;
  final num min;
  final num max;
  final String why;

  Map<String, Object?> toJson() =>
      {'value': value, 'min': min, 'max': max, 'why': why};
}

@immutable
class FlowwBlueprint {
  const FlowwBlueprint({
    required this.programName,
    required this.split,
    required this.daysPerWeek,
    required this.optionalDays,
    required this.week1Volume,
    required this.week1Label,
    required this.score,
    required this.scoreReason,
    required this.calories,
    required this.proteinG,
    required this.waterLiters,
    required this.sleepHours,
    required this.steps,
    this.medicalNote = '',
  });

  final String programName;
  final String split;
  final int daysPerWeek;
  final int optionalDays;
  final int week1Volume;
  final String week1Label;
  final int score;
  final String scoreReason;
  final FlowwTarget calories;
  final FlowwTarget proteinG;
  final FlowwTarget waterLiters;
  final FlowwTarget sleepHours;
  final FlowwTarget steps;
  final String medicalNote;

  Map<String, Object?> toJson() => {
        'name': programName,
        'split': split,
        'days': daysPerWeek,
        'extra': optionalDays,
        'vol': week1Volume,
        'week1': week1Label,
        'score': score,
        'say': scoreReason,
        'note': medicalNote,
        'targets': [
          for (final target in [
            calories,
            proteinG,
            waterLiters,
            sleepHours,
            steps,
          ])
            target.toJson(),
        ],
      };
}

@immutable
class PlanResult {
  const PlanResult.ready(FlowwBlueprint this.blueprint) : message = null;

  const PlanResult.failed([this.message]) : blueprint = null;

  final FlowwBlueprint? blueprint;
  final String? message;

  Map<String, Object?> toJson() => {
        'ok': blueprint != null,
        'message': message,
        'plan': blueprint?.toJson(),
      };
}

@immutable
class PurchaseResult {
  /// The store said yes. For a restore or a store code, say which [plan].
  const PurchaseResult.success([this.plan])
      : ok = true,
        cancelled = false,
        message = null;

  /// The person closed the store sheet. Nothing is shown.
  const PurchaseResult.cancelled()
      : ok = false,
        cancelled = true,
        plan = null,
        message = null;

  /// [message] is shown on the paywall, so write it for people.
  const PurchaseResult.failed([this.message])
      : ok = false,
        cancelled = false,
        plan = null;

  final bool ok;
  final bool cancelled;
  final FlowwPlan? plan;
  final String? message;

  Map<String, Object?> toJson() => {
        'ok': ok,
        'cancelled': cancelled,
        'plan': plan?.id,
        'message': message,
      };
}

/// How promo codes work on the paywall.
enum PromoMode {
  /// The ticket screen from the design. [FlowwOnboardingHandler.checkPromo]
  /// decides what a code is worth.
  ticket,

  /// The button opens the App Store's own code sheet through
  /// [FlowwOnboardingHandler.redeemStoreCode].
  storeSheet,

  /// No promo code button.
  off,
}

enum PromoUnit { day, week, month, year }

/// What a promo code gives. It must match an offer that really exists in the
/// store, because the store decides what is charged.
@immutable
class PromoOffer {
  /// Such as 30% off the first year, or 50% off the first 3 months.
  ///
  /// Pass [price], the exact price the store will charge in that time. Without
  /// it the price is worked out and can differ from the store by a little.
  const PromoOffer.percentOff({
    required int this.percent,
    required FlowwPlan this.plan,
    this.months = 1,
    this.price,
  })  : amount = null,
        unit = null;

  /// Such as 3 months free. Leave [plan] out when it works on both.
  const PromoOffer.free({
    required int this.amount,
    required PromoUnit this.unit,
    this.plan,
  })  : percent = null,
        months = 1,
        price = null;

  final int? percent;
  final FlowwPlan? plan;

  /// Monthly plan only: how many months the lower price lasts.
  final int months;
  final double? price;
  final int? amount;
  final PromoUnit? unit;

  Map<String, Object?> toJson() => percent != null
      ? {
          'kind': 'percent',
          'percent': percent,
          'plan': plan!.id,
          'months': months,
          'price': price,
        }
      : {
          'kind': 'free',
          'amount': amount,
          'unit': unit!.name,
          'plan': plan?.id,
        };
}

@immutable
class PromoResult {
  const PromoResult.valid(PromoOffer this.offer) : message = null;

  /// [message] is shown under the red ticket, such as "This code has ended."
  const PromoResult.invalid([this.message]) : offer = null;

  final PromoOffer? offer;
  final String? message;

  Map<String, Object?> toJson() =>
      {'ok': offer != null, 'message': message, ...?offer?.toJson()};
}

enum FlowwLink { terms, privacy }

/// Where the person is, so they can carry on later. Save [toJson] and give it
/// back as `FlowwOnboarding.savedProgress`. It holds health answers, so keep it
/// in secure storage and delete it when the onboarding is finished.
@immutable
class FlowwProgress {
  const FlowwProgress(this._data);

  factory FlowwProgress.fromJson(Map<String, dynamic> json) =>
      FlowwProgress(json);

  final Map<String, dynamic> _data;

  /// The screen number of the design. Conditional screens sit in between, such
  /// as 17.4 or 38.6.
  double get screen => (_data['n'] as num? ?? 1).toDouble();

  Map<String, dynamic> toJson() => _data;
}

/// The plan as shown on the Blueprint screen.
@immutable
class FlowwPlanSummary {
  const FlowwPlanSummary(this.raw);

  final Map<String, dynamic> raw;

  String get name => raw['name'] as String? ?? '';
  String get split => raw['split'] as String? ?? '';
  int get daysPerWeek => (raw['daysPerWeek'] as num? ?? 0).toInt();
  int get optionalDays => (raw['optionalDays'] as num? ?? 0).toInt();

  int get score => (raw['score'] as num? ?? 0).toInt();

  /// calories, protein, water, sleep and steps, with the person's own changes.
  Map<String, num> get dailyTargets =>
      (raw['targets'] as Map<String, dynamic>? ?? const {})
          .map((k, v) => MapEntry(k, v as num));

  Map<String, num> get editedTargets =>
      (raw['edits'] as Map<String, dynamic>? ?? const {})
          .map((k, v) => MapEntry(k, v as num));

  /// The advice to see a doctor first, or empty.
  String get medicalNote => raw['note'] as String? ?? '';
}

/// Everything the onboarding found out.
@immutable
class FlowwOnboardingResult {
  const FlowwOnboardingResult(this.raw);

  final Map<String, dynamic> raw;

  /// Only questions this person really saw and answered. The keys are listed in
  /// docs/ANSWERS.md.
  Map<String, dynamic> get answers =>
      raw['answers'] as Map<String, dynamic>? ?? const {};

  FlowwPlanSummary get plan =>
      FlowwPlanSummary(raw['plan'] as Map<String, dynamic>? ?? const {});

  /// True after a purchase or a restore, false when the paywall was closed.
  /// Always check access with the store or your server as well.
  bool get subscribed => raw['subscribed'] == true;
  FlowwPlan? get purchasedPlan => FlowwPlan.fromId(raw['planId']);
  String? get promoCode => raw['promo'] as String?;
  String? get wearable => raw['wearable'] as String?;
  bool get healthConnected => raw['health'] == true;
  bool get notificationsAllowed => raw['notifications'] == true;

  String get name => answers['name'] as String? ?? '';
  String get goal => answers['goal'] as String? ?? '';

  /// Gym, Calisthenics, Yoga or My own program.
  String get training => answers['train'] as String? ?? '';
  DateTime? get birthDate =>
      DateTime.tryParse(answers['born'] as String? ?? '');
  double get weightKg => (answers['weight'] as num? ?? 0).toDouble();
  double get heightCm => (answers['height'] as num? ?? 0).toDouble();
  List<String> get trainingDays => _strings(answers['days']);
  List<String> get injuries => _strings(answers['injuries']);
  List<String> get allergies => _strings(answers['allergies']);
}

List<String> _strings(Object? v) => [
      if (v is List)
        for (final q in v)
          if (q is String && q != 'None') q,
    ];

String _isoDay(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}'
    '-${d.day.toString().padLeft(2, '0')}';
