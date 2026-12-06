/// Opens the dialer, WhatsApp, or the system share sheet.
///
/// Implementations must use intents (`tel:`, `wa.me`, `ACTION_SEND`).
/// They must not place a call or send a message by themselves.
abstract class ExternalActions {
  /// Opens the dialer. Does not place the call.
  Future<bool> dial(String number);

  /// Places the call with ACTION_CALL when permission and telephony exist.
  Future<bool> placeDirectCall(String number);

  /// True when a direct call can be placed right now.
  Future<bool> canPlaceDirectCall();

  /// Shows the system permission dialog. False when the user says no.
  Future<bool> requestCallPermission();

  Future<bool> openWhatsApp(String phone, String message);

  Future<bool> share(String message);
}

class RecordingActions implements ExternalActions {
  final List<String> dials = [];
  final List<String> directCalls = [];
  final List<(String, String)> whatsApps = [];
  final List<String> shares = [];
  bool dialSucceeds = true;
  bool directCallSucceeds = true;
  bool canDirectCall = true;
  bool callPermissionGranted = true;
  bool whatsAppSucceeds = true;
  bool shareSucceeds = true;

  @override
  Future<bool> dial(String number) async {
    dials.add(number);
    return dialSucceeds;
  }

  @override
  Future<bool> placeDirectCall(String number) async {
    directCalls.add(number);
    return directCallSucceeds && canDirectCall && callPermissionGranted;
  }

  @override
  Future<bool> canPlaceDirectCall() async =>
      canDirectCall && callPermissionGranted;

  @override
  Future<bool> requestCallPermission() async => callPermissionGranted;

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
