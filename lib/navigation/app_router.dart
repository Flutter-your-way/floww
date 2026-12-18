import 'package:floww/config/entities/user_model.dart';

class AppRouter {
  AppRouter._();

  static const String splash = '/';
  static const String meetWaves = '/meet_waves';
  static const String accountSetup = '/account_setup';
  static const String emailSignIn = '/email_sign_in';
  static const String forgotPassword = '/forgot_password';
  static const String onboardingQuestion = '/onboardingQuestion';
  static const String connectWearables = '/connect_wearables';
  static const String notificationPermission = '/notification_permission';
  static const String home = '/home';
  static const String foodScan = '/food_scan';
  static const String mealDetails = '/meal_details';
  static const String weeklyNutritionReport = '/weekly_nutrition_report';
  static const String dietPlan = '/diet_plan';
  static const String foodLogHistory = '/food_log_history';
  static const String habitCalendar = '/habit_calendar';
  static const String habitDetails = '/habit_details';
  static const String workoutDetails = '/workout_details';
  static const String todaysWorkout = '/todays_workout';
  static const String activeWorkout = '/active_workout';
  static const String programEditor = '/program_editor';
  static const String programList = '/program_list';
  static const String muscleRecovery = '/muscle_recovery';
  static const String strengthLevel = '/strength_level';
  static const String workoutVolume = '/workout_volume';
  static const String flowScoreReport = '/flow_score_report';
  static const String healthMetricDetail = '/health_metric_detail';
  static const String yogaCourse = '/yoga_course';
  static const String calisthenicsHub = '/calisthenics_hub';
  static const String calisthenicsSkill = '/calisthenics_skill';
  static const String gymPlacement = '/gym_placement';
  static const String achievements = '/achievements';
  static const String profile = '/profile';
  static const String editProfile = '/edit_profile';
  static const String editPersonalInfo = '/edit_personal_info';
  static const String editDailyTargets = '/edit_daily_targets';
  static const String profilePhotoCrop = '/profile_photo_crop';
  static const String profilePhoto = '/profile_photo';
  static const String premium = '/premium';
  static const String premiumUpgrade = '/premium_upgrade';
  static const String premiumInvoices = '/premium_invoices';
  static const String onboardingPaywall = '/onboarding_paywall';
  static const String connectedApps = '/connected_apps';
  static const String notificationSettings = '/notification_settings';
  static const String units = '/units';
  static const String privacyData = '/privacy_data';
  static const String waveMemory = '/wave_memory';
  static const String onboardingAnswers = '/onboarding_answers';
  static const String editOnboardingAnswer = '/edit_onboarding_answer';

  static String routeAfterAuth(UserModel user) {
    if (user.onboardingCompleted) return home;
    if (user.answersSubmitted) return connectWearables;
    return onboardingQuestion;
  }
}
