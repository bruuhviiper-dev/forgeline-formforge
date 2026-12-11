sealed class Entitlement {
  const Entitlement();
}

class EntitlementFree extends Entitlement {
  const EntitlementFree();
}

class EntitlementPro extends Entitlement {
  final String source; // 'subscription' | 'lifetime' | 'restored' | 'cached'
  final DateTime verifiedAt;
  const EntitlementPro({required this.source, required this.verifiedAt});

  static const int cacheDays = 7;

  bool get isCacheValid =>
      DateTime.now().difference(verifiedAt).inDays < cacheDays;
}
