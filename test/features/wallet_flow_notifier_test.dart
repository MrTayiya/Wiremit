import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit/domain/models.dart';
import 'package:wiremit/domain/wallet.dart';
import 'package:wiremit/features/card/card_providers.dart';
import 'package:wiremit/features/dashboard/dashboard_providers.dart';

class _FakeProvisioner implements WalletProvisioner {
  _FakeProvisioner({this.eligible = true});

  final bool eligible;

  @override
  Future<bool> isEligible() async => eligible;

  @override
  Future<void> sendCode() async {}

  @override
  Future<ProvisionOutcome> verifyAndAdd(
    String code, {
    required void Function(double progress) onProgress,
  }) async {
    onProgress(1);
    return code == '000000' ? ProvisionOutcome.wrongCode : ProvisionOutcome.added;
  }
}

ProviderContainer _container(WalletProvisioner provisioner) {
  final container = ProviderContainer(
    overrides: [walletProvisionerProvider.overrideWithValue(provisioner)],
  );
  addTearDown(container.dispose);
  // Keeps the auto-dispose provider alive for the whole test.
  container.listen(walletFlowProvider, (_, _) {});
  return container;
}

void main() {
  test('a card that is not eligible fails before any code is sent', () async {
    final container = _container(_FakeProvisioner(eligible: false));

    await container.read(walletFlowProvider.notifier).start();

    final state = container.read(walletFlowProvider);
    expect(state.stage, WalletStage.failure);
    expect(state.failure, WalletFailure.notEligible);
  });

  test('a correct code adds the card and updates the wallet status', () async {
    final container = _container(_FakeProvisioner());
    final flow = container.read(walletFlowProvider.notifier);

    await flow.start();
    expect(container.read(walletFlowProvider).stage, WalletStage.confirm);

    flow.setTermsAccepted(true);
    await flow.submit('481203');

    expect(container.read(walletFlowProvider).stage, WalletStage.success);
    expect(container.read(walletStatusProvider), WalletStatus.added);
  });

  test('one wrong code is rejected and the customer can try again', () async {
    final container = _container(_FakeProvisioner());
    final flow = container.read(walletFlowProvider.notifier);

    await flow.start();
    flow.setTermsAccepted(true);
    await flow.submit('000000');

    var state = container.read(walletFlowProvider);
    expect(state.stage, WalletStage.confirm);
    expect(state.codeRejected, isTrue);
    expect(state.wrongAttempts, 1);

    await flow.submit('481203');
    state = container.read(walletFlowProvider);
    expect(state.stage, WalletStage.success);
  });

  test('three wrong codes stop the attempt and the card is not added', () async {
    final container = _container(_FakeProvisioner());
    final flow = container.read(walletFlowProvider.notifier);

    await flow.start();
    flow.setTermsAccepted(true);
    await flow.submit('000000');
    await flow.submit('000000');
    await flow.submit('000000');

    final state = container.read(walletFlowProvider);
    expect(state.stage, WalletStage.failure);
    expect(state.failure, WalletFailure.tooManyAttempts);
    expect(container.read(walletStatusProvider), WalletStatus.notAdded);
  });

  test('the code is ignored until the terms are accepted', () async {
    final container = _container(_FakeProvisioner());
    final flow = container.read(walletFlowProvider.notifier);

    await flow.start();
    await flow.submit('481203');

    expect(container.read(walletFlowProvider).stage, WalletStage.confirm);
  });
}
