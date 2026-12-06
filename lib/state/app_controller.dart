import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:vovofacil/app_config.dart';
import 'package:vovofacil/data/app_repository.dart';
import 'package:vovofacil/logic/day_key.dart';
import 'package:vovofacil/logic/doses.dart';
import 'package:vovofacil/logic/emergency_plan.dart';
import 'package:vovofacil/logic/phones.dart';
import 'package:vovofacil/models/app_state.dart';
import 'package:vovofacil/premium/premium_gate.dart';
import 'package:vovofacil/services/external_actions.dart';
import 'package:vovofacil/services/medicine_scheduler.dart';
import 'package:vovofacil/services/speaker.dart';
import 'package:vovofacil/theme/app_theme.dart';

class AppController extends ChangeNotifier {
  AppController({
    required this.repository,
    required this.actions,
    required this.scheduler,
    required this.speaker,
    this.premium = const PremiumGate(),
    DateTime Function()? clock,
    String Function()? ids,
  }) : clock = clock ?? DateTime.now,
       _ids = ids ?? _defaultId;

  final AppRepository repository;
  final ExternalActions actions;
  final MedicineScheduler scheduler;
  final Speaker speaker;
  final PremiumGate premium;
  final DateTime Function() clock;

  final String Function() _ids;
  AppStateData state = AppStateData.initial();

  static int _sequence = 0;

  static String _defaultId() =>
      '${DateTime.now().microsecondsSinceEpoch}-${_sequence++}';

  FamilyContact? get primary => primaryContactOf(state);

  FamilyContact? get sosContact => sosContactOf(state);

  bool get checkedInToday => state.checkInDays.contains(dayKey(clock()));

  Future<void> load() async {
    state = await repository.load();
    notifyListeners();
  }

  Future<void> reload() => load();

  Future<void> _commit(AppStateData next) async {
    state = next;
    await repository.save(state);
    notifyListeners();
  }

  void speakIfEnabled(String text) {
    if (!state.voiceEnabled || text.trim().isEmpty) return;
    unawaited(speaker.speak(text));
  }

  Future<String?> completeSetup({
    required String userName,
    required String contactName,
    required String phone,
    bool whatsAppSameAsPhone = true,
    String whatsAppPhone = '',
  }) async {
    final name = userName.trim();
    final familyName = contactName.trim();
    final normalized = PhoneNumbers.toE164(phone);
    if (name.isEmpty) return 'Diga o seu nome.';
    if (name.length > 40) return 'O nome está longo demais.';
    if (familyName.isEmpty) return 'Diga o nome de quem vai ajudar.';
    if (familyName.length > 40) return 'O nome está longo demais.';
    if (normalized.isEmpty) {
      return 'O telefone precisa ter DDD e número.';
    }
    final whatsApp = _normalizeWhatsApp(
      sameAsPhone: whatsAppSameAsPhone,
      phone: normalized,
      whatsAppPhone: whatsAppPhone,
    );
    if (whatsApp == null) {
      return 'O WhatsApp precisa ter DDD e número.';
    }
    final id = _ids();
    await _commit(
      state.copyWith(
        userName: name,
        setupComplete: true,
        sosContactId: id,
        contacts: [
          FamilyContact(
            id: id,
            name: familyName,
            phone: normalized,
            isPrimary: true,
            whatsAppSameAsPhone: whatsAppSameAsPhone,
            whatsAppPhone: whatsAppSameAsPhone ? null : whatsApp,
          ),
        ],
      ),
    );
    return null;
  }

  String? _normalizeWhatsApp({
    required bool sameAsPhone,
    required String phone,
    required String whatsAppPhone,
  }) {
    if (sameAsPhone) return phone;
    final normalized = PhoneNumbers.toE164(whatsAppPhone);
    if (normalized.isEmpty) return null;
    return normalized;
  }

  Future<void> setTextSize(TextSize size) async {
    if (state.textSize == size) return;
    await _commit(state.copyWith(textSize: size));
  }

  Future<void> setVoiceEnabled(bool enabled) async {
    if (state.voiceEnabled == enabled) return;
    await _commit(state.copyWith(voiceEnabled: enabled));
  }

  Future<void> recordCheckIn() async {
    final day = dayKey(clock());
    if (state.checkInDays.contains(day)) return;
    await _commit(state.copyWith(checkInDays: {...state.checkInDays, day}));
  }

  Future<String?> saveContact({
    String? id,
    required String name,
    required String phone,
    bool whatsAppSameAsPhone = true,
    String whatsAppPhone = '',
  }) async {
    final cleanName = name.trim();
    final cleanPhone = PhoneNumbers.toE164(phone);
    if (cleanName.isEmpty) return 'Diga o nome da pessoa.';
    if (cleanName.length > 40) return 'O nome está longo demais.';
    if (cleanPhone.isEmpty) {
      return 'O telefone precisa ter DDD e número.';
    }
    final whatsApp = _normalizeWhatsApp(
      sameAsPhone: whatsAppSameAsPhone,
      phone: cleanPhone,
      whatsAppPhone: whatsAppPhone,
    );
    if (whatsApp == null) {
      return 'O WhatsApp precisa ter DDD e número.';
    }

    final contacts = [...state.contacts];
    if (id == null) {
      if (!premium.allows(PremiumFeature.whatsAppCheckIn) &&
          contacts.isNotEmpty) {
        return 'Esta função faz parte do plano completo.';
      }
      if (contacts.length >= AppConfig.maxFamilyContacts) {
        return 'Dá para guardar até ${AppConfig.maxFamilyContacts} pessoas.';
      }
      contacts.add(
        FamilyContact(
          id: _ids(),
          name: cleanName,
          phone: cleanPhone,
          isPrimary: contacts.isEmpty,
          whatsAppSameAsPhone: whatsAppSameAsPhone,
          whatsAppPhone: whatsAppSameAsPhone ? null : whatsApp,
        ),
      );
    } else {
      final index = contacts.indexWhere((contact) => contact.id == id);
      if (index < 0) return 'Não encontrei essa pessoa.';
      contacts[index] = contacts[index].copyWith(
        name: cleanName,
        phone: cleanPhone,
        whatsAppSameAsPhone: whatsAppSameAsPhone,
        whatsAppPhone: whatsApp,
        clearWhatsAppPhone: whatsAppSameAsPhone,
      );
    }
    await _commit(state.copyWith(contacts: contacts));
    return null;
  }

  Future<void> setSosContact(String id) async {
    if (!state.contacts.any((contact) => contact.id == id)) return;
    await _commit(state.copyWith(sosContactId: id));
  }

  Future<void> deleteContact(String id) async {
    final remaining = [
      for (final contact in state.contacts)
        if (contact.id != id) contact,
    ];
    if (remaining.isNotEmpty &&
        !remaining.any((contact) => contact.isPrimary)) {
      remaining[0] = remaining[0].copyWith(isPrimary: true);
    }
    final sosGone =
        state.sosContactId != null &&
        !remaining.any((contact) => contact.id == state.sosContactId);
    await _commit(
      state.copyWith(
        contacts: remaining,
        clearSosContact: sosGone,
        sosContactId: sosGone ? null : state.sosContactId,
      ),
    );
  }

  Future<void> makePrimary(String id) async {
    final updated = [
      for (final contact in state.contacts)
        contact.copyWith(isPrimary: contact.id == id),
    ];
    await _commit(state.copyWith(contacts: updated));
  }

  Future<String?> saveMedicine({
    String? id,
    required String name,
    required List<String> times,
  }) async {
    final cleanName = name.trim();
    final cleanTimes = normalizeTimes(times);
    if (cleanName.isEmpty) return 'Diga o nome do remédio.';
    if (cleanName.length > 40) return 'O nome está longo demais.';
    if (cleanTimes.isEmpty) return 'Escolha pelo menos um horário.';
    if (cleanTimes.length > AppConfig.maxMedicineTimes) {
      return 'No máximo ${AppConfig.maxMedicineTimes} horários.';
    }

    final medicines = [...state.medicines];
    if (id == null) {
      medicines.add(Medicine(id: _ids(), name: cleanName, times: cleanTimes));
    } else {
      final index = medicines.indexWhere((medicine) => medicine.id == id);
      if (index < 0) return 'Não encontrei esse remédio.';
      medicines[index] = medicines[index].copyWith(
        name: cleanName,
        times: cleanTimes,
      );
    }
    await _commit(state.copyWith(medicines: medicines));
    await _syncMedicines();
    return null;
  }

  Future<void> deleteMedicine(String id) async {
    final remaining = [
      for (final medicine in state.medicines)
        if (medicine.id != id) medicine,
    ];
    await _commit(state.copyWith(medicines: remaining));
    await _syncMedicines();
  }

  Future<bool> requestNotificationPermission() {
    return scheduler.requestPermission();
  }

  Future<void> markTaken(String medicineId, String time) async {
    final key = doseKey(medicineId, time, clock());
    if (state.takenDoses.contains(key)) return;
    await _commit(state.copyWith(takenDoses: {...state.takenDoses, key}));
  }

  Future<void> handleNotification({
    required String? actionId,
    required String? payload,
  }) async {
    if (actionId != tookActionId || payload == null) return;
    final next = applyTakenPayload(state, payload, clock());
    if (next == null || next.takenDoses.length == state.takenDoses.length) {
      return;
    }
    await _commit(next);
  }

  DoseState statusFor(Medicine medicine, String time) {
    final taken = state.takenDoses.contains(
      doseKey(medicine.id, time, clock()),
    );
    return evaluateDose(now: clock(), time: time, taken: taken);
  }

  Future<void> _syncMedicines() async {
    try {
      await scheduler.sync(state.medicines);
    } catch (_) {}
  }
}
