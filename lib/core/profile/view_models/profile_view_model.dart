import 'dart:async';

import 'package:flutter/material.dart';

import 'package:floww/config/entities/measurement_system.dart';
import 'package:floww/config/entities/subscription_entity.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/config/utils/formatters/measurement_converter.dart';
import 'package:floww/config/utils/formatters/number_formatter.dart';
import 'package:floww/core/achievements/models/achievement.dart';
import 'package:floww/core/achievements/services/achievements_data.dart';
import 'package:floww/core/auth/services/auth_service.dart';
import 'package:floww/core/premium/providers/premium_access_provider.dart';
import 'package:floww/core/profile/models/profile_account.dart';
import 'package:floww/core/profile/models/profile_photo_args.dart';
import 'package:floww/core/profile/models/profile_view_data.dart';
import 'package:floww/core/profile/services/profile_service.dart';
import 'package:floww/navigation/app_router.dart';
import 'package:floww/config/constants/app_features.dart';
import 'package:floww/config/constants/app_icons.dart';

class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel(this._service, this._authService, [this._access]) {
    _access?.addListener(_notify);
    _subscription = _service.watchAccount().listen(
      (account) {
        _account = account;
        _isLoading = false;
        _errorMessage = null;
        _notify();
      },
      onError: (Object error) {
        debugPrint('profile watch failed: $error');
        _isLoading = false;
        _errorMessage = 'Could not load your profile.';
        _notify();
      },
    );
  }

  static const String _emptyValue = '—';

  final ProfileService _service;
  final AuthService _authService;
  final PremiumAccessProvider? _access;

  ProfileAccount _account = ProfileAccount.empty;
  StreamSubscription<ProfileAccount>? _subscription;
  bool _isLoading = true;
  bool _isSigningOut = false;
  bool _disposed = false;
  String? _errorMessage;

  String get title => 'My Profile';

  bool get isLoading => _isLoading;

  bool get isSigningOut => _isSigningOut;

  String? get errorMessage => _errorMessage;

  ProfileAccount get account => _account;

  ProfileSummary get summary => ProfileSummary(
    initial: _initial,
    name: _account.name ?? 'Your Profile',
    email: _email,
    tags: _identityTags,
    subtitle: _identitySubtitle,
    isPremium: (_access?.hasAccess ?? false) || _account.isPremium,
    avatarUrl: _account.avatarUrl,
  );

  ProfilePhotoArgs get photoArgs =>
      ProfilePhotoArgs(title: photoTitle, imageUrl: _account.avatarUrl);

  String get photoTitle => 'Profile Photo';

  ProfileMetricSection get personalInformation => ProfileMetricSection(
    title: 'Personal Information',
    actionLabel: 'Edit',
    items: [
      ProfileMetricItem(
        icon: AppIcons.bodyComposition,
        label: 'Height',
        value: _heightValue,
        unit: _account.heightCm == null ? null : _heightUnitLabel,
      ),
      ProfileMetricItem(
        icon: AppIcons.bodyComposition,
        label: 'Weight',
        value: _weightValue,
        unit: _account.weightKg == null ? null : _weightUnitLabel,
      ),
      if (AppFeatures.dietPlan)
        ProfileMetricItem(
          icon: AppIcons.meal,
          label: 'Diet',
          value: _account.diet ?? _emptyValue,
        ),
    ],
  );

  ProfileMetricSection get dailyTargets => ProfileMetricSection(
    title: 'Daily Targets',
    actionLabel: 'Edit',
    items: [
      ProfileMetricItem(
        icon: AppIcons.walk,
        label: 'Steps',
        value: _account.stepsTarget == null
            ? _emptyValue
            : NumberFormatter.grouped(_account.stepsTarget!.round()),
        unit: _account.stepsTarget == null ? null : 'steps',
      ),
      ProfileMetricItem(
        icon: AppIcons.sleep,
        label: 'Sleep',
        value: _decimal(_account.sleepTargetHours),
        unit: _account.sleepTargetHours == null ? null : 'hours',
      ),
      ProfileMetricItem(
        icon: AppIcons.water,
        label: 'Water',
        value: _decimal(_account.waterTargetLiters),
        unit: _account.waterTargetLiters == null ? null : 'liters',
      ),
    ],
  );

  ProfileSubscription get subscription {
    final plan = _account.subscription;

    if (plan != null && plan.isActive) {
      final trialDaysLeft = _trialDaysLeft(plan);
      return ProfileSubscription(
        title: 'FLOWW PREMIUM',
        message: trialDaysLeft > 0
            ? 'Free trial active · $trialDaysLeft '
                  '${trialDaysLeft == 1 ? 'day' : 'days'} remaining'
            : 'All features unlocked · Renews '
                  '${AppDateUtils.shortMonthYear(plan.renewsOn)}',
        actionLabel: 'Manage',
        isActive: true,
        hasPlan: true,
        badgeLabel: 'ACTIVE',
      );
    }

    if (plan != null && plan.isCancelled) {
      return ProfileSubscription(
        title: 'FLOWW PREMIUM',
        message:
            'Cancelled · Access until '
            '${AppDateUtils.monthDayYear(plan.renewsOn)}',
        actionLabel: 'Resume Premium',
        isActive: false,
        hasPlan: true,
      );
    }

    return ProfileSubscription(
      title: 'FLOWW PREMIUM',
      message: 'Free plan · Unlock the full WAVE experience',
      actionLabel: 'Upgrade to Premium',
      isActive: false,
      hasPlan: false,
    );
  }

  String get subscriptionRoute =>
      subscription.hasPlan ? AppRouter.premium : AppRouter.premiumUpgrade;

  String get settingsTitle => 'Settings';

  List<ProfileSettingItem> get settings => [
    const ProfileSettingItem(
      icon: AppIcons.wearable,
      title: 'Connected Apps & Devices',
      subtitle: 'Sync recovery & activity automatically.',
      route: AppRouter.connectedApps,
    ),
    const ProfileSettingItem(
      icon: AppIcons.bell,
      title: 'Notifications',
      subtitle: 'Workout, habit & sleep reminders',
      route: AppRouter.notificationSettings,
    ),
    ProfileSettingItem(
      icon: AppIcons.bodyComposition,
      title: 'Units',
      subtitle: 'Currently: $_unitSystemLabel',
      route: AppRouter.units,
    ),
    const ProfileSettingItem(
      icon: AppIcons.insight,
      title: 'WAVE Memory',
      subtitle: 'What WAVE remembers about you',
      route: AppRouter.waveMemory,
    ),
    const ProfileSettingItem(
      icon: AppIcons.program,
      title: 'Onboarding Answers',
      subtitle: 'Review & edit your questionnaire',
      route: AppRouter.onboardingAnswers,
    ),
    const ProfileSettingItem(
      icon: AppIcons.compass,
      title: 'App Tour',
      subtitle: 'Replay the full app walkthrough',
      route: AppRouter.home,
      replaysGuide: true,
    ),
    const ProfileSettingItem(
      icon: AppIcons.lock,
      title: 'Privacy & Data',
      subtitle: 'Export data · Delete account',
      route: AppRouter.privacyData,
    ),
    const ProfileSettingItem(
      icon: AppIcons.trophy,
      title: 'Test Achievement Popup',
      subtitle: 'Play 3 sample unlocks',
      route: AppRouter.achievements,
      playsUnlockSamples: true,
    ),
  ];

  List<Achievement> get unlockSamples => AchievementsData.unlockSamples;

  String get premiumBadgeLabel => 'PREMIUM';

  String get logOutLabel => 'Log Out';

  String get logOutTitle => 'Log out?';

  String get logOutMessage =>
      'You will need to sign in again to reach your plan, workouts and WAVE.';

  String get cancelLabel => 'Cancel';

  String get versionLabel => 'Floww · v1.0';

  Future<bool> logOut() async {
    if (_isSigningOut) return false;
    _isSigningOut = true;
    _errorMessage = null;
    _notify();

    try {
      await _authService.signOut();
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } finally {
      _isSigningOut = false;
      _notify();
    }
  }

  String get _initial {
    final name = _account.name?.trim();
    if (name == null || name.isEmpty) return '?';
    return name.characters.first.toUpperCase();
  }

  String? get _email {
    final email = _account.email?.trim();
    if (email == null || email.isEmpty) return null;
    return email;
  }

  List<String> get _identityTags =>
      [_account.goal, _account.experience].whereType<String>().toList();

  String get _identitySubtitle {
    final parts = _identityTags;
    return parts.isEmpty ? 'Complete your onboarding' : parts.join(' · ');
  }

  bool get _isImperial => _account.unitSystem == MeasurementSystem.imperial;

  String get _heightUnitLabel => _isImperial ? 'in' : 'cm';

  String get _weightUnitLabel => _isImperial ? 'lbs' : 'kg';

  String get _unitSystemLabel => _isImperial
      ? '${MeasurementSystem.imperial.label} (lbs, in)'
      : '${MeasurementSystem.metric.label} (kg, cm)';

  String get _heightValue {
    final heightCm = _account.heightCm;
    if (heightCm == null) return _emptyValue;
    return MeasurementConverter.trimmed(
      _isImperial ? MeasurementConverter.cmToInches(heightCm) : heightCm,
    );
  }

  String get _weightValue {
    final weightKg = _account.weightKg;
    if (weightKg == null) return _emptyValue;
    return MeasurementConverter.trimmed(
      _isImperial ? MeasurementConverter.kgToLbs(weightKg) : weightKg,
    );
  }

  int _trialDaysLeft(SubscriptionEntity plan) {
    final endsOn = plan.trialEndsOn;
    if (endsOn == null) return 0;
    final daysLeft = AppDateUtils.daysBetween(DateTime.now(), endsOn);
    return daysLeft < 0 ? 0 : daysLeft;
  }

  String _decimal(double? value) =>
      value == null ? _emptyValue : MeasurementConverter.trimmed(value);

  void _notify() {
    if (_disposed) return;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _access?.removeListener(_notify);
    _subscription?.cancel();
    super.dispose();
  }
}
