import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:floww/config/constants/app_subscription.dart';

class LegalLinkService {
  const LegalLinkService();

  Future<bool> openTerms() => _open(AppSubscription.termsUrl);

  Future<bool> openPrivacy() => _open(AppSubscription.privacyUrl);

  Future<bool> _open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) return false;
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('open legal link failed: $e');
      return false;
    }
  }
}
