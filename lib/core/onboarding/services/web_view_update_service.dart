import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

class WebViewUpdateService {
  const WebViewUpdateService();

  static final Uri _store = Uri.parse(
    'https://play.google.com/store/apps/details?id=com.google.android.webview',
  );

  Future<bool> openStore() async {
    try {
      return await launchUrl(_store, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('open web view store page failed: $e');
      return false;
    }
  }
}
