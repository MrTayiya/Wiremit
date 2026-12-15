import 'package:flutter/foundation.dart';

/// The wallet the customer sees on this device: Apple Wallet on iOS, Google
/// Wallet everywhere else.
String walletNameFor(TargetPlatform platform) =>
    platform == TargetPlatform.iOS ? 'Apple Wallet' : 'Google Wallet';