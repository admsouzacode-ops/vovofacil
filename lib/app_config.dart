/// User-facing brand and the few product strings that identify the app.
///
/// When the name changes, update only:
/// 1. [appName] and [tagline] here.
/// 2. `app_name` in `android/app/src/main/res/values/strings.xml`.
/// 3. Docs that quote the name: `docs/privacy-policy.html`,
///    `store/listing-pt-BR.md`, and `README.md`.
///
/// The Play application id is not here. Change the single `appApplicationId`
/// value in `android/app/build.gradle.kts`.
class AppConfig {
  const AppConfig._();

  static const String appName = 'Alô de Casa';

  /// Play Store title. The launcher label is [appName] only.
  static const String storeTitle = 'Alô de Casa - Cuidado e SOS';

  static const String tagline = 'Cuidado e SOS';

  static const String supportEmail = 'contato@souzacode.com.br';

  /// Dialed when there is no primary family phone.
  static const String samuNumber = '192';

  static const String samuLabel = 'SAMU';

  static const String checkInMessage = 'Estou bem hoje! ❤️';

  static const String whatsAppHello = 'Oi, sou eu!';

  static const int maxFamilyContacts = 5;

  static const int maxMedicineTimes = 6;

  static const String ttsLanguage = 'pt-BR';

  static String emergencyMessage(String userName) {
    final name = userName.trim();
    final who = name.isEmpty ? 'Preciso' : '$name precisa';
    return 'EMERGÊNCIA! $who de ajuda agora. Por favor ligue.';
  }

  static String tookMedicineMessage(String medicineName, String time) {
    return 'Tomei o remédio $medicineName das $time.';
  }

  static String missedMedicineMessage(String medicineName, String time) {
    return 'Ainda não tomei o remédio $medicineName das $time.';
  }
}
