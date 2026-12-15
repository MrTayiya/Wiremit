import 'dart:math';

enum LivenessCheck { blink, turnLeft, turnRight, smile }

extension LivenessCheckText on LivenessCheck {
  /// What the customer is asked to do. Also announced to screen readers.
  String get instruction => switch (this) {
        LivenessCheck.blink => 'Blink slowly',
        LivenessCheck.turnLeft => 'Turn your head to the left',
        LivenessCheck.turnRight => 'Turn your head to the right',
        LivenessCheck.smile => 'Smile',
      };
}

enum LivenessStatus { notStarted, running, passed, failed }

enum LivenessFailure { timeout, tooManyMistakes }

/// The rules of one liveness attempt. Time is always passed in, so tests can
/// control it exactly.
class LivenessSequence {
  LivenessSequence({
    required List<LivenessCheck> checks,
    this.timeoutPerCheck = const Duration(seconds: 8),
    this.maxMistakes = 3,
  })  : checks = List.unmodifiable(checks),
        assert(checks.isNotEmpty);

  /// A random selection in a random order, so a recording can't be replayed.
  factory LivenessSequence.random(
    Random random, {
    int length = 3,
    Duration timeoutPerCheck = const Duration(seconds: 8),
  }) {
    final shuffled = List.of(LivenessCheck.values)..shuffle(random);
    return LivenessSequence(
      checks: shuffled.take(length).toList(),
      timeoutPerCheck: timeoutPerCheck,
    );
  }

  final List<LivenessCheck> checks;
  final Duration timeoutPerCheck;

  /// The mistake that reaches this number fails the attempt.
  final int maxMistakes;

  LivenessStatus _status = LivenessStatus.notStarted;
  LivenessFailure? _failure;
  int _index = 0;
  int _mistakes = 0;
  DateTime? _checkStartedAt;

  LivenessStatus get status => _status;
  LivenessFailure? get failure => _failure;
  int get completed => _index;
  int get mistakes => _mistakes;
  double get progress => _index / checks.length;

  /// The gesture being asked for now, or null when not running.
  LivenessCheck? get current =>
      _status == LivenessStatus.running ? checks[_index] : null;

  /// Time left for the current check (zero when not running).
  Duration remaining(DateTime now) {
    final started = _checkStartedAt;
    if (_status != LivenessStatus.running || started == null) {
      return Duration.zero;
    }
    final left = timeoutPerCheck - now.difference(started);
    return left.isNegative ? Duration.zero : left;
  }

  void start(DateTime now) {
    _status = LivenessStatus.running;
    _failure = null;
    _index = 0;
    _mistakes = 0;
    _checkStartedAt = now;
  }

  /// Call regularly; fails the attempt when the current check ran out of time.
  void tick(DateTime now) {
    if (_status != LivenessStatus.running) return;
    if (remaining(now) == Duration.zero) _fail(LivenessFailure.timeout);
  }

  /// The detector saw [observed]. The right gesture moves on; a wrong one is
  /// a mistake.
  void report(LivenessCheck observed, DateTime now) {
    if (_status != LivenessStatus.running) return;
    tick(now);
    if (_status != LivenessStatus.running) return;

    if (observed == checks[_index]) {
      _index++;
      if (_index >= checks.length) {
        _status = LivenessStatus.passed;
        _checkStartedAt = null;
      } else {
        _checkStartedAt = now;
      }
    } else {
      _mistakes++;
      if (_mistakes >= maxMistakes) _fail(LivenessFailure.tooManyMistakes);
    }
  }

  void _fail(LivenessFailure reason) {
    _status = LivenessStatus.failed;
    _failure = reason;
    _checkStartedAt = null;
  }
}