import '../domain/models.dart';

/// These classes mirror the JSON file exactly. Nothing outside the data layer
/// sees them: `toDomain` converts them into the clean domain models.

class MoneyDto {
  const MoneyDto({required this.amount, required this.currency});

  factory MoneyDto.fromJson(Map<String, dynamic> json) => MoneyDto(
        amount: json['amount'] as int,
        currency: json['currency'] as String,
      );

  final int amount;
  final String currency;

  Money toDomain() => Money(minorUnits: amount, currency: currency);
}

class CustomerDto {
  const CustomerDto({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.maskedPhone,
  });

  factory CustomerDto.fromJson(Map<String, dynamic> json) => CustomerDto(
        id: json['id'] as String,
        firstName: json['firstName'] as String,
        lastName: json['lastName'] as String,
        maskedPhone: json['maskedPhone'] as String,
      );

  final String id;
  final String firstName;
  final String lastName;
  final String maskedPhone;

  Customer toDomain() => Customer(
        id: id,
        firstName: firstName,
        lastName: lastName,
        maskedPhone: maskedPhone,
      );
}

class CardDto {
  const CardDto({
    required this.id,
    required this.name,
    required this.brand,
    required this.last4,
    required this.holderName,
    required this.expiryMonth,
    required this.expiryYear,
    required this.status,
  });

  factory CardDto.fromJson(Map<String, dynamic> json) => CardDto(
        id: json['id'] as String,
        name: json['name'] as String,
        brand: json['brand'] as String,
        last4: json['last4'] as String,
        holderName: json['holderName'] as String,
        expiryMonth: json['expiryMonth'] as int,
        expiryYear: json['expiryYear'] as int,
        status: json['status'] as String,
      );

  final String id;
  final String name;
  final String brand;
  final String last4;
  final String holderName;
  final int expiryMonth;
  final int expiryYear;
  final String status;

  CardInfo toDomain() => CardInfo(
        id: id,
        name: name,
        brand: brand,
        last4: last4,
        holderName: holderName,
        expiryMonth: expiryMonth,
        expiryYear: expiryYear,
        status: CardStatus.values.byName(status),
      );
}

class ActivityDto {
  const ActivityDto({
    required this.id,
    required this.counterparty,
    required this.amount,
    required this.status,
    required this.minutesAgo,
  });

  factory ActivityDto.fromJson(Map<String, dynamic> json) => ActivityDto(
        id: json['id'] as String,
        counterparty: json['counterparty'] as String,
        amount: MoneyDto.fromJson(json['amount'] as Map<String, dynamic>),
        status: json['status'] as String,
        minutesAgo: json['minutesAgo'] as int,
      );

  final String id;
  final String counterparty;
  final MoneyDto amount;
  final String status;
  final int minutesAgo;

  ActivityItem toDomain(DateTime now) => ActivityItem(
        id: id,
        counterparty: counterparty,
        amount: amount.toDomain(),
        status: ActivityStatus.values.byName(status),
        occurredAt: now.subtract(Duration(minutes: minutesAgo)),
      );
}

class DashboardDto {
  const DashboardDto({
    required this.customer,
    required this.balance,
    required this.card,
    required this.recentActivity,
  });

  factory DashboardDto.fromJson(Map<String, dynamic> json) => DashboardDto(
        customer:
            CustomerDto.fromJson(json['customer'] as Map<String, dynamic>),
        balance: MoneyDto.fromJson(json['balance'] as Map<String, dynamic>),
        card: CardDto.fromJson(json['card'] as Map<String, dynamic>),
        recentActivity: (json['recentActivity'] as List<dynamic>)
            .map((e) => ActivityDto.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  final CustomerDto customer;
  final MoneyDto balance;
  final CardDto card;
  final List<ActivityDto> recentActivity;

  /// `now` is passed in so tests can fix the clock. Activity times in the
  /// sample JSON are "minutes ago", so the data always looks recent.
  DashboardData toDomain({required DateTime now}) => DashboardData(
        customer: customer.toDomain(),
        balance: balance.toDomain(),
        card: card.toDomain(),
        recentActivity: recentActivity.map((a) => a.toDomain(now)).toList(),
        updatedAt: now,
      );
}