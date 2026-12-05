/// Opens the dialer, WhatsApp, or the system share sheet.
///
/// Implementations must use intents (`tel:`, `wa.me`, `ACTION_SEND`).
/// They must not place a call or send a message by themselves.
abstract class ExternalActions {
  Future<bool> dial(String number);

  Future<bool> openWhatsApp(String phone, String message);

  Future<bool> share(String message);
}

class RecordingActions implements ExternalActions {
  final List<String> dials = [];
  final List<(String, String)> whatsApps = [];
  final List<String> shares = [];
  bool dialSucceeds = true;
  bool whatsAppSucceeds = true;
  bool shareSucceeds = true;

  @override
  Future<bool> dial(String number) async {
    dials.add(number);
    return dialSucceeds;
  }

  @override
  Future<bool> openWhatsApp(String phone, String message) async {
    whatsApps.add((phone, message));
    return whatsAppSucceeds;
  }

  @override
  Future<bool> share(String message) async {
    shares.add(message);
    return shareSucceeds;
  }
}
