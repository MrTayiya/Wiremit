import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/device_auth.dart';
import '../../core/validators.dart';
import '../../data/mock_wallet.dart';
import '../../domain/models.dart';
import '../../domain/wallet.dart';
import '../dashboard/dashboard_providers.dart';

// ---------------------------------------------------------------------------
// Wiring: which implementation the card features use.
// ---------------------------------------------------------------------------

final cardSecretsRepositoryProvider = Provider<CardSecretsRepository>(
  (ref) => MockCardSecretsRepository(),
);

final walletProvisionerProvider = Provider<WalletProvisioner>(
  (ref) => MockWalletProvisioner(
    isCardFrozen: () => ref.read(cardControlsProvider).frozen,
  ),
);

// ---------------------------------------------------------------------------
// Card controls (freeze, contactless, online). In memory only.
// ---------------------------------------------------------------------------

@immutable
class CardControls {
  const CardControls({
    this.frozen = false,
    this.contactless = true,
    this.online = true,
  });

  final bool frozen;
  final bool contactless;
  final bool online;

  CardControls copyWith({bool? frozen, bool? contactless, bool? online}) =>
      CardControls(
        frozen: frozen ?? this.frozen,
        contactless: contactless ?? this.contactless,
        online: online ?? this.online,
      );
}

class CardControlsNotifier extends Notifier<CardControls> {
  @override
  CardControls build() => const CardControls();

  void setFrozen(bool value) => state = state.copyWith(frozen: value);
  void setContactless(bool value) => state = state.copyWith(contactless: value);
  void setOnline(bool value) => state = state.copyWith(online: value);
}

final cardControlsProvider =
    NotifierProvider<CardControlsNotifier, CardControls>(
  CardControlsNotifier.new,
);

// ---------------------------------------------------------------------------
// Show details: device authentication, then 30 seconds visible.
// ---------------------------------------------------------------------------

const revealSeconds = 30;

enum RevealNotice { none, authFailed, authUnavailable }

@immutable
class CardRevealState {
  const CardRevealState({
    this.secrets,
    this.secondsLeft = 0,
    this.isAuthenticating = false,
    this.notice = RevealNotice.none,
  });

  final CardSecrets? secrets;
  final int secondsLeft;
  final bool isAuthenticating;
  final RevealNotice notice;

  bool get isRevealed => secrets != null;
}

class CardRevealNotifier extends Notifier<CardRevealState> {
  Timer? _timer;
  bool _alive = true;

  @override
  CardRevealState build() {
    _alive = true;
    ref.onDispose(() {
      _alive = false;
      _timer?.cancel();
    });
    return const CardRevealState();
  }

  Future<void> reveal(String cardId) async {
    if (state.isAuthenticating || state.isRevealed) return;
    state = const CardRevealState(isAuthenticating: true);

    final result = await ref.read(deviceAuthenticatorProvider).authenticate(
          reason: 'Confirm it\u2019s you to show your card details',
        );
    if (!_alive) return;

    switch (result) {
      case DeviceAuthResult.success:
        try {
          final secrets =
              await ref.read(cardSecretsRepositoryProvider).fetch(cardId);
          if (!_alive) return;
          state = CardRevealState(secrets: secrets, secondsLeft: revealSeconds);
          _timer?.cancel();
          _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
        } catch (_) {
          if (_alive) {
            state = const CardRevealState(notice: RevealNotice.authFailed);
          }
        }
      case DeviceAuthResult.failed:
        state = const CardRevealState(notice: RevealNotice.authFailed);
      case DeviceAuthResult.unavailable:
        state = const CardRevealState(notice: RevealNotice.authUnavailable);
    }
  }

  void _tick() {
    final left = state.secondsLeft - 1;
    if (left <= 0) {
      hide();
    } else {
      state = CardRevealState(secrets: state.secrets, secondsLeft: left);
    }
  }

  /// Hides the details straight away. Also called when the app is left.
  void hide() {
    if (!state.isRevealed) return;
    _timer?.cancel();
    _timer = null;
    state = const CardRevealState();
  }
}

/// Auto-disposes: closing the card screen drops the details from memory.
final cardRevealProvider =
    NotifierProvider.autoDispose<CardRevealNotifier, CardRevealState>(
  CardRevealNotifier.new,
);

// ---------------------------------------------------------------------------
// Add to wallet flow.
// ---------------------------------------------------------------------------

enum WalletStage { checking, confirm, adding, success, failure }

enum WalletFailure { notEligible, tooManyAttempts, unexpected }

const maxCodeAttempts = 3;
const resendSeconds = 30;

@immutable
class WalletFlowState {
  const WalletFlowState({
    this.stage = WalletStage.checking,
    this.failure,
    this.termsAccepted = false,
    this.wrongAttempts = 0,
    this.resendIn = 0,
    this.progress = 0,
    this.codeRejected = false,
  });

  final WalletStage stage;
  final WalletFailure? failure;
  final bool termsAccepted;
  final int wrongAttempts;
  final int resendIn;
  final double progress;
  final bool codeRejected;

  WalletFlowState copyWith({
    WalletStage? stage,
    WalletFailure? failure,
    bool? termsAccepted,
    int? wrongAttempts,
    int? resendIn,
    double? progress,
    bool? codeRejected,
  }) =>
      WalletFlowState(
        stage: stage ?? this.stage,
        failure: failure ?? this.failure,
        termsAccepted: termsAccepted ?? this.termsAccepted,
        wrongAttempts: wrongAttempts ?? this.wrongAttempts,
        resendIn: resendIn ?? this.resendIn,
        progress: progress ?? this.progress,
        codeRejected: codeRejected ?? this.codeRejected,
      );
}

class WalletFlowNotifier extends Notifier<WalletFlowState> {
  Timer? _timer;
  bool _alive = true;

  @override
  WalletFlowState build() {
    _alive = true;
    ref.onDispose(() {
      _alive = false;
      _timer?.cancel();
    });
    return const WalletFlowState();
  }

  WalletProvisioner get _provisioner => ref.read(walletProvisionerProvider);

  /// Starts (or restarts) the flow: eligibility check, then send the code.
  Future<void> start() async {
    _timer?.cancel();
    state = const WalletFlowState();
    try {
      final eligible = await _provisioner.isEligible();
      if (!_alive) return;
      if (!eligible) {
        state = const WalletFlowState(
          stage: WalletStage.failure,
          failure: WalletFailure.notEligible,
        );
        return;
      }
      await _provisioner.sendCode();
      if (!_alive) return;
      state = const WalletFlowState(stage: WalletStage.confirm);
      _startResendTimer();
    } catch (_) {
      if (_alive) {
        state = const WalletFlowState(
          stage: WalletStage.failure,
          failure: WalletFailure.unexpected,
        );
      }
    }
  }

  void _startResendTimer() {
    _timer?.cancel();
    state = state.copyWith(resendIn: resendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final left = state.resendIn - 1;
      if (left <= 0) {
        timer.cancel();
        state = state.copyWith(resendIn: 0);
      } else {
        state = state.copyWith(resendIn: left);
      }
    });
  }

  void setTermsAccepted(bool value) =>
      state = state.copyWith(termsAccepted: value);

  void clearCodeError() {
    if (state.codeRejected) state = state.copyWith(codeRejected: false);
  }

  Future<void> resend() async {
    if (state.resendIn > 0 || state.stage != WalletStage.confirm) return;
    try {
      await _provisioner.sendCode();
      if (!_alive) return;
      state = state.copyWith(codeRejected: false);
      _startResendTimer();
    } catch (_) {
      // Keep the button available so the customer can try again.
    }
  }

  Future<void> submit(String code) async {
    if (state.stage != WalletStage.confirm ||
        !state.termsAccepted ||
        !isValidOtp(code)) {
      return;
    }
    state = state.copyWith(
      stage: WalletStage.adding,
      progress: 0,
      codeRejected: false,
    );

    try {
      final outcome = await _provisioner.verifyAndAdd(
        code,
        onProgress: (value) {
          if (_alive) state = state.copyWith(progress: value);
        },
      );
      if (!_alive) return;

      switch (outcome) {
        case ProvisionOutcome.added:
          _timer?.cancel();
          ref.read(walletStatusProvider.notifier).set(WalletStatus.added);
          state = state.copyWith(stage: WalletStage.success, progress: 1);
        case ProvisionOutcome.wrongCode:
          final attempts = state.wrongAttempts + 1;
          if (attempts >= maxCodeAttempts) {
            _timer?.cancel();
            state = WalletFlowState(
              stage: WalletStage.failure,
              failure: WalletFailure.tooManyAttempts,
              wrongAttempts: attempts,
            );
          } else {
            state = state.copyWith(
              stage: WalletStage.confirm,
              wrongAttempts: attempts,
              codeRejected: true,
              progress: 0,
            );
          }
      }
    } catch (_) {
      if (_alive) {
        state = const WalletFlowState(
          stage: WalletStage.failure,
          failure: WalletFailure.unexpected,
        );
      }
    }
  }
}

final walletFlowProvider =
    NotifierProvider.autoDispose<WalletFlowNotifier, WalletFlowState>(
  WalletFlowNotifier.new,
);