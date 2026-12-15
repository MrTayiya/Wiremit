import 'package:flutter/foundation.dart';

@immutable
class CardSecrets {
  const CardSecrets({required this.number, required this.cvv});

  final String number;
  final String cvv;

  // Stops the values leaking into logs if an instance is ever printed.
  @override
  String toString() => 'CardSecrets(hidden)';
}

abstract interface class CardSecretsRepository {
  Future<CardSecrets> fetch(String cardId);
}

enum ProvisionOutcome { added, wrongCode }

abstract interface class WalletProvisioner {
  Future<bool> isEligible();

  Future<void> sendCode();

  Future<ProvisionOutcome> verifyAndAdd(
    String code, {
    required void Function(double progress) onProgress,
  });
}