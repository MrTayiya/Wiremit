import 'package:flutter/foundation.dart';

enum IdentityStatus { notStarted, inReview, verified }

enum WalletStatus { notAdded, added }

enum CardStatus { active, frozen }

enum ActivityStatus { pending, paid, failed, cancelled }

/// Money as whole minor units (cents) so there are no rounding errors.
@immutable
class Money {
  const Money({required this.minorUnits, required this.currency});

  final int minorUnits;
  final String currency;

  @override
  bool operator ==(Object other) =>
      other is Money &&
      other.minorUnits == minorUnits &&
      other.currency == currency;

  @override
  int get hashCode => Object.hash(minorUnits, currency);
}

@immutable
class Customer {
  const Customer({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.maskedPhone,
  });

  final String id;
  final String firstName;
  final String lastName;

  /// Already masked, for example "+263 77 *** 4567".
  final String maskedPhone;

  String get initials {
    final first = firstName.isEmpty ? '' : firstName[0];
    final last = lastName.isEmpty ? '' : lastName[0];
    return '$first$last'.toUpperCase();
  }
}

/// Safe card summary. The full number is never part of this model.
@immutable
class CardInfo {
  const CardInfo({
    required this.id,
    required this.name,
    required this.brand,
    required this.last4,
    required this.holderName,
    required this.expiryMonth,
    required this.expiryYear,
    required this.status,
  });

  final String id;
  final String name;
  final String brand;
  final String last4;
  final String holderName;
  final int expiryMonth;
  final int expiryYear;
  final CardStatus status;
}

@immutable
class ActivityItem {
  const ActivityItem({
    required this.id,
    required this.counterparty,
    required this.amount,
    required this.status,
    required this.occurredAt,
  });

  final String id;
  final String counterparty;
  final Money amount;
  final ActivityStatus status;
  final DateTime occurredAt;

  /// "Tariro M." becomes "TM".
  String get initials {
    final words = counterparty
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .take(2);
    return words.map((w) => w[0]).join().toUpperCase();
  }
}

@immutable
class DashboardData {
  const DashboardData({
    required this.customer,
    required this.balance,
    required this.card,
    required this.recentActivity,
    required this.updatedAt,
  });

  final Customer customer;
  final Money balance;
  final CardInfo card;
  final List<ActivityItem> recentActivity;
  final DateTime updatedAt;
}