class AppUpdateConfig {
  const AppUpdateConfig({
    required this.isRequired,
    required this.title,
    required this.message,
    required this.storeUrl,
  });

  static const AppUpdateConfig none = AppUpdateConfig(
    isRequired: false,
    title: '',
    message: '',
    storeUrl: '',
  );

  final bool isRequired;
  final String title;
  final String message;
  final String storeUrl;
}
