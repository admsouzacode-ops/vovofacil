import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vovofacil/logic/phones.dart';
import 'package:vovofacil/services/direct_caller.dart';
import 'package:vovofacil/services/external_actions.dart';

class UrlExternalActions implements ExternalActions {
  UrlExternalActions({DirectCaller? caller})
    : _caller = caller ?? DirectCaller();

  final DirectCaller _caller;

  @override
  Future<bool> placeDirectCall(String number) => _caller.call(number);

  @override
  Future<bool> canPlaceDirectCall() => _caller.canCall();

  @override
  Future<bool> requestCallPermission() => _caller.requestPermission();

  @override
  Future<bool> dial(String number) async {
    final digits = PhoneNumbers.digits(number);
    if (digits.isEmpty) return false;
    final uri = Uri(scheme: 'tel', path: digits);
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> openWhatsApp(String phone, String message) async {
    final international = PhoneNumbers.forWhatsApp(phone);
    if (international.isEmpty) return false;
    final uri = Uri.parse(
      'https://wa.me/$international?text=${Uri.encodeComponent(message)}',
    );
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> share(String message) async {
    try {
      final result = await SharePlus.instance.share(ShareParams(text: message));
      return result.status != ShareResultStatus.unavailable;
    } catch (_) {
      return false;
    }
  }
}
