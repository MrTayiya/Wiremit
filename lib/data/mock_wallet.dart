import '../domain/wallet.dart';

class MockCardSecretsRepository implements CardSecretsRepository {
  MockCardSecretsRepository({this.delay = const Duration(milliseconds: 400)});

  final Duration delay;

  @override
  Future<CardSecrets> fetch(String cardId) async {
    await Future<void>.delayed(delay);
    return const CardSecrets(number: '4000001234564417', cvv: '123');
  }
}

class MockWalletProvisioner implements WalletProvisioner {
  MockWalletProvisioner({
    required this.isCardFrozen,
    this.stepDelay = const Duration(milliseconds: 600),
  });

  static const rejectedCode = '000000';

  final bool Function() isCardFrozen;
  final Duration stepDelay;

  @override
  Future<bool> isEligible() async {
    await Future<void>.delayed(stepDelay);
    return !isCardFrozen();
  }

  @override
  Future<void> sendCode() => Future<void>.delayed(stepDelay);

  @override
  Future<ProvisionOutcome> verifyAndAdd(
    String code, {
    required void Function(double progress) onProgress,
  }) async {
    await Future<void>.delayed(stepDelay);
    onProgress(0.35);
    if (code == rejectedCode) return ProvisionOutcome.wrongCode;
    await Future<void>.delayed(stepDelay);
    onProgress(0.7);
    await Future<void>.delayed(stepDelay);
    onProgress(1);
    return ProvisionOutcome.added;
  }
}