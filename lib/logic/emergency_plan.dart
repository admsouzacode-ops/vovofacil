import 'package:vovofacil/app_config.dart';
import 'package:vovofacil/models/app_state.dart';

class EmergencyPlan {
  const EmergencyPlan({
    required this.number,
    required this.who,
    required this.usesSamu,
    required this.message,
    required this.whatsAppPhone,
  });

  final String number;
  final String who;
  final bool usesSamu;
  final String message;

  /// Empty when there is nobody to message on WhatsApp.
  final String whatsAppPhone;

  bool get canWhatsApp => whatsAppPhone.isNotEmpty;
}

FamilyContact? primaryContactOf(AppStateData state) {
  if (state.contacts.isEmpty) return null;
  for (final contact in state.contacts) {
    if (contact.isPrimary) return contact;
  }
  return state.contacts.first;
}

/// Person who receives the SOS call and the daily "estou bem" message.
FamilyContact? sosContactOf(AppStateData state) {
  final id = state.sosContactId;
  if (id != null) {
    for (final contact in state.contacts) {
      if (contact.id == id) return contact;
    }
  }
  return primaryContactOf(state);
}

EmergencyPlan emergencyPlanFor(AppStateData state) {
  final message = AppConfig.emergencyMessage(state.userName);
  final contact = sosContactOf(state);
  if (contact == null || contact.phone.length < 3) {
    return EmergencyPlan(
      number: AppConfig.samuNumber,
      who: AppConfig.samuLabel,
      usesSamu: true,
      message: message,
      whatsAppPhone: '',
    );
  }
  return EmergencyPlan(
    number: contact.phone,
    who: contact.name,
    usesSamu: false,
    message: message,
    whatsAppPhone: contact.whatsAppNumber,
  );
}
