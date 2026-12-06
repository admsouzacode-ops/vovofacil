/// Hook for a later Play Billing gate.
///
/// Version 1.0.1 does not sell anything. [isPremium] stays true, so every
/// feature stays open. A future subscription or lifetime purchase can flip
/// this without rewriting the screens.
enum PremiumFeature { sosCall, whatsAppCheckIn, medicineReminders }

class PremiumGate {
  const PremiumGate({this.isPremium = true});

  final bool isPremium;

  bool allows(PremiumFeature feature) => isPremium;
}
