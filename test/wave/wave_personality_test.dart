import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/config/utils/text/wave_reveal.dart';
import 'package:floww/core/flow_mode/models/flow_mode_change.dart';
import 'package:floww/core/onboarding/data/onboarding_data.dart';
import 'package:floww/core/onboarding/providers/onboarding_provider.dart';
import 'package:floww/core/wave/models/wave_reply.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('WaveReveal.chunksOf', () {
    test('keeps server chunks split on blank lines', () {
      expect(WaveReveal.chunksOf('Oh nice.\n\nYou are 40g short.'), [
        'Oh nice.',
        'You are 40g short.',
      ]);
    });

    test('splits a long paragraph into short sentence chunks', () {
      const text =
          'You slept six hours last night, which is under your target. '
          'That is why today is lighter. Keep the session short and easy. '
          'Drink some water before you start, and stretch after. '
          'Tomorrow we can push again if you sleep well tonight.';
      final chunks = WaveReveal.chunksOf(text);
      expect(chunks.length, greaterThan(1));
      expect(chunks.join(' '), text);
      for (final chunk in chunks) {
        expect(chunk.length, lessThanOrEqualTo(170));
      }
    });

    test('keeps a bulleted list together', () {
      const list = '- Squats\n- Lunges\n- Plank for 30 seconds';
      expect(WaveReveal.chunksOf('Here is today.\n\n$list'), [
        'Here is today.',
        list,
      ]);
    });

    test('does not split decimals', () {
      expect(WaveReveal.chunksOf('Drink 2.5 liters today.'), [
        'Drink 2.5 liters today.',
      ]);
    });

    test('total duration includes the gaps between chunks', () {
      const chunks = ['One two three.', 'Four five six.'];
      expect(
        WaveReveal.durationForChunks(chunks),
        WaveReveal.durationFor(chunks.first) +
            WaveReveal.durationFor(chunks.last) +
            AppMotion.waveChunkGap,
      );
    });
  });

  test('WaveReply prefers server chunks over the joined reply', () {
    final reply = WaveReply.fromJson({
      'chunks': ['Oh nice.', 'Go for a walk.'],
      'reply': 'Oh nice. Go for a walk.',
      'card': 'none',
    });
    expect(reply.text, 'Oh nice.\n\nGo for a walk.');
  });

  group('FlowModeCopy', () {
    test('short sleep explains the switch', () {
      const change = FlowModeChange(
        previousMode: AppThemeMode.steady,
        mode: AppThemeMode.restore,
        id: 1,
        reason: FlowModeReason.shortSleep,
      );
      expect(FlowModeCopy.lineOf(change), contains('sleep'));
      expect(FlowModeCopy.lineOf(change), contains('Restore'));
      expect(change.isCelebration, isFalse);
    });

    test('entering flow is a celebration', () {
      const change = FlowModeChange(
        previousMode: AppThemeMode.steady,
        mode: AppThemeMode.flow,
        id: 2,
      );
      expect(change.isCelebration, isTrue);
      expect(FlowModeCopy.lineOf(change), isNotEmpty);
    });
  });

  test('calisthenics days need the placed program session count', () {
    final days = [
      for (final phase in OnboardingData.activePhasesFor({
        'create_plan': 'Yes',
        'training_type': ['Calisthenics'],
      }))
        ...phase.questions,
    ].firstWhere((question) => question.id == 'cal_days');
    expect(days.minSelections, greaterThanOrEqualTo(3));
    final provider = OnboardingProvider(
      initialAnswers: {
        'cal_days': ['Monday'],
      },
    );
    expect(provider.isAnswered(days), isFalse);
    provider.dispose();
  });
}
