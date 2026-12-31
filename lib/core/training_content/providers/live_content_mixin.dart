import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:floww/core/training_content/services/training_content.dart';

mixin LiveContentMixin on ChangeNotifier {
  late final StreamSubscription<void> _contentWatch;

  void watchContent() {
    _contentWatch = TrainingContent.changes.listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    _contentWatch.cancel();
    super.dispose();
  }
}
