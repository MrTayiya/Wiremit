import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit/domain/liveness.dart';

void main() {
  final t0 = DateTime(2026, 12, 15, 10);
  DateTime after(int seconds) => t0.add(Duration(seconds: seconds));

  LivenessSequence sequence() => LivenessSequence(
        checks: const [
          LivenessCheck.smile,
          LivenessCheck.blink,
          LivenessCheck.turnLeft,
        ],
      );

  group('pass', () {
    test('completing every check in order passes', () {
      final s = sequence()..start(t0);
      expect(s.current, LivenessCheck.smile);

      s.report(LivenessCheck.smile, after(2));
      expect(s.current, LivenessCheck.blink);
      expect(s.progress, closeTo(1 / 3, 0.001));

      s.report(LivenessCheck.blink, after(4));
      s.report(LivenessCheck.turnLeft, after(6));

      expect(s.status, LivenessStatus.passed);
      expect(s.current, isNull);
      expect(s.progress, 1);
    });

    test('each check gets a fresh time limit', () {
      final s = sequence()..start(t0);
      s.report(LivenessCheck.smile, after(7));
      expect(s.remaining(after(7)), const Duration(seconds: 8));
      s.tick(after(14));
      expect(s.status, LivenessStatus.running);
    });
  });

  group('timeout', () {
    test('fails when a check takes longer than the limit', () {
      final s = sequence()..start(t0);
      s.tick(after(7));
      expect(s.status, LivenessStatus.running);

      s.tick(after(8));
      expect(s.status, LivenessStatus.failed);
      expect(s.failure, LivenessFailure.timeout);
    });

    test('a gesture reported too late does not count', () {
      final s = sequence()..start(t0);
      s.report(LivenessCheck.smile, after(9));
      expect(s.status, LivenessStatus.failed);
      expect(s.failure, LivenessFailure.timeout);
    });
  });

  group('fail', () {
    test('wrong gestures are mistakes; the third one fails', () {
      final s = sequence()..start(t0);

      s.report(LivenessCheck.turnRight, after(1));
      s.report(LivenessCheck.turnRight, after(2));
      expect(s.status, LivenessStatus.running);
      expect(s.mistakes, 2);

      s.report(LivenessCheck.blink, after(3));
      expect(s.status, LivenessStatus.failed);
      expect(s.failure, LivenessFailure.tooManyMistakes);
    });

    test('nothing changes after the attempt has ended', () {
      final s = sequence()..start(t0);
      s.tick(after(9));
      s.report(LivenessCheck.smile, after(10));
      expect(s.status, LivenessStatus.failed);
      expect(s.completed, 0);
    });

    test('starting again resets everything', () {
      final s = sequence()..start(t0);
      s.tick(after(9));
      s.start(after(20));
      expect(s.status, LivenessStatus.running);
      expect(s.failure, isNull);
      expect(s.mistakes, 0);
      expect(s.current, LivenessCheck.smile);
    });
  });

  group('random order', () {
    test('picks three different gestures', () {
      final s = LivenessSequence.random(Random(1));
      expect(s.checks.length, 3);
      expect(s.checks.toSet().length, 3);
    });

    test('the order differs between attempts', () {
      final orders = {
        for (var seed = 0; seed < 20; seed++)
          LivenessSequence.random(Random(seed)).checks.join(','),
      };
      expect(orders.length, greaterThan(1));
    });
  });
}