import 'package:flutter/foundation.dart';

String walletNameFor(TargetPlatform platform) =>
    isApplePlatform(platform) ? 'Apple Wallet' : 'Google Wallet';
    bool isApplePlatform(TargetPlatform platform) => platform == TargetPlatform.iOS;