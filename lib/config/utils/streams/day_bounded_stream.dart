import 'dart:async';

import 'package:floww/config/utils/dates/app_date_utils.dart';

DateTime endOfToday([DateTime? now]) =>
    AppDateUtils.addDays(AppDateUtils.dateOnly(now ?? DateTime.now()), 1);

Stream<T> dayBoundedStream<T>(Stream<T> Function(DateTime end) build) =>
    Stream<T>.multi((controller) {
      StreamSubscription<T>? subscription;
      Timer? rollover;
      var cancelled = false;

      void subscribe() {
        if (cancelled) return;
        final now = DateTime.now();
        final previous = subscription;
        subscription = build(endOfToday(now)).listen(
          controller.addSync,
          onError: controller.addErrorSync,
        );
        previous?.cancel();
        rollover = Timer(AppDateUtils.untilNextDay(now), subscribe);
      }

      subscribe();
      controller.onCancel = () {
        cancelled = true;
        rollover?.cancel();
        return subscription?.cancel();
      };
    });
