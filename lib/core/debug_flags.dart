import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Switches for demonstrating failure states. Off by default.
@immutable
class DebugFlags {
  const DebugFlags({this.failDashboard = false, this.failLiveness = false});

  /// Makes the next dashboard load throw, to show the error state.
  final bool failDashboard;

  /// Makes the next liveness check fail (used by the identity flow).
  final bool failLiveness;

  DebugFlags copyWith({bool? failDashboard, bool? failLiveness}) => DebugFlags(
        failDashboard: failDashboard ?? this.failDashboard,
        failLiveness: failLiveness ?? this.failLiveness,
      );
}

class DebugFlagsNotifier extends Notifier<DebugFlags> {
  @override
  DebugFlags build() => const DebugFlags();

  void setFailDashboard(bool value) =>
      state = state.copyWith(failDashboard: value);

  void setFailLiveness(bool value) =>
      state = state.copyWith(failLiveness: value);
}

final debugFlagsProvider =
    NotifierProvider<DebugFlagsNotifier, DebugFlags>(DebugFlagsNotifier.new);