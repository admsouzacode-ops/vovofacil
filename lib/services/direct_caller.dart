import 'package:flutter/services.dart';
import 'package:vovofacil/logic/phones.dart';

/// Android bridge for ACTION_CALL. Other platforms report that a direct
/// call is unavailable so the UI opens the dialer instead.
class DirectCaller {
  DirectCaller({MethodChannel? channel})
    : _channel =
          channel ?? const MethodChannel('br.com.souzacode.alodecasa/calls');

  final MethodChannel _channel;

  Future<bool> requestPermission() async {
    try {
      return await _channel.invokeMethod<bool>('requestCallPermission') ??
          false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> canCall() async {
    try {
      final allowed =
          await _channel.invokeMethod<bool>('hasCallPermission') ?? false;
      final telephony =
          await _channel.invokeMethod<bool>('hasTelephony') ?? false;
      return allowed && telephony;
    } catch (_) {
      return false;
    }
  }

  Future<bool> call(String number) async {
    final short = PhoneNumbers.digits(number);
    final payload = short.length <= 3 && short.isNotEmpty
        ? short
        : PhoneNumbers.toE164(number);
    if (payload.isEmpty) return false;
    try {
      return await _channel.invokeMethod<bool>('call', {'number': payload}) ??
          false;
    } catch (_) {
      return false;
    }
  }
}
