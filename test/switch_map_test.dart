import 'dart:async';

import 'package:floww/config/utils/streams/switch_map.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('switches to the newest inner stream when the outer emits', () async {
    final outer = StreamController<String>();
    final inners = <String, StreamController<int>>{
      'a': StreamController<int>(),
      'b': StreamController<int>(),
    };
    final received = <int>[];
    final sub = outer.stream
        .switchMap((key) => inners[key]!.stream)
        .listen(received.add);

    outer.add('a');
    await pumpEventQueue();
    inners['a']!.add(1);
    await pumpEventQueue();

    outer.add('b');
    await pumpEventQueue();
    inners['b']!.add(2);
    await pumpEventQueue();

    expect(received, [1, 2]);
    expect(inners['a']!.hasListener, isFalse);

    await sub.cancel();
    expect(inners['b']!.hasListener, isFalse);
    await outer.close();
  });

  test(
    'a never-ending inner stream does not block the next outer value',
    () async {
      final auth = StreamController<String?>();
      final docs = <String, StreamController<String>>{
        'first': StreamController<String>(),
        'second': StreamController<String>(),
      };
      final received = <String?>[];
      final sub = auth.stream
          .switchMap(
            (uid) => uid == null
                ? Stream<String?>.value(null)
                : docs[uid]!.stream.map((plan) => '$uid:$plan'),
          )
          .listen(received.add);

      auth.add('first');
      await pumpEventQueue();
      docs['first']!.add('free');
      await pumpEventQueue();

      auth.add(null);
      await pumpEventQueue();
      auth.add('second');
      await pumpEventQueue();
      docs['second']!.add('premium');
      await pumpEventQueue();
      docs['first']!.add('stale');
      await pumpEventQueue();

      expect(received, ['first:free', null, 'second:premium']);

      await sub.cancel();
      await auth.close();
    },
  );

  test('closes after the outer and the current inner are both done', () async {
    final outer = StreamController<int>();
    final inner = StreamController<int>();
    var done = false;
    outer.stream
        .switchMap((_) => inner.stream)
        .listen((_) {}, onDone: () => done = true);

    outer.add(1);
    await pumpEventQueue();
    await outer.close();
    await pumpEventQueue();
    expect(done, isFalse);

    await inner.close();
    await pumpEventQueue();
    expect(done, isTrue);
  });
}
