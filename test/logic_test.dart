import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vovofacil/app_config.dart';
import 'package:vovofacil/data/app_repository.dart';
import 'package:vovofacil/data/prefs_repository.dart';
import 'package:vovofacil/logic/doses.dart';
import 'package:vovofacil/logic/emergency_plan.dart';
import 'package:vovofacil/logic/phones.dart';
import 'package:vovofacil/logic/sos_countdown.dart';
import 'package:vovofacil/models/app_state.dart';
import 'package:vovofacil/services/external_actions.dart';
import 'package:vovofacil/services/medicine_scheduler.dart';
import 'package:vovofacil/services/speaker.dart';
import 'package:vovofacil/state/app_controller.dart';
import 'package:vovofacil/theme/app_theme.dart';

import 'support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('phone numbers format, validate, and add Brazil country code', () {
    expect(PhoneNumbers.format('11987654321'), '(11) 98765-4321');
    expect(PhoneNumbers.format('1134567890'), '(11) 3456-7890');
    expect(PhoneNumbers.format('5511987654321'), '+55 (11) 98765-4321');
    expect(PhoneNumbers.isValid('11987654321'), isTrue);
    expect(PhoneNumbers.isValid('123'), isFalse);
    expect(PhoneNumbers.forWhatsApp('11987654321'), '5511987654321');
    expect(PhoneNumbers.forWhatsApp('5511987654321'), '5511987654321');
    expect(PhoneNumbers.toE164('11987654321'), '+5511987654321');
    expect(PhoneNumbers.toE164('+5511987654321'), '+5511987654321');
    expect(PhoneNumbers.toE164('1134567890'), '+551134567890');
    expect(PhoneNumbers.toE164('123'), '');
  });

  test('SOS countdown waits five seconds and stops when cancelled', () {
    expect(SosCountdown.remaining(Duration.zero), 5);
    expect(SosCountdown.remaining(const Duration(seconds: 1)), 4);
    expect(SosCountdown.remaining(const Duration(seconds: 5)), 0);
    expect(
      SosCountdown.shouldPlaceCall(
        elapsed: const Duration(seconds: 4),
        cancelled: false,
      ),
      isFalse,
    );
    expect(
      SosCountdown.shouldPlaceCall(
        elapsed: const Duration(seconds: 5),
        cancelled: false,
      ),
      isTrue,
    );
    expect(
      SosCountdown.shouldPlaceCall(
        elapsed: const Duration(seconds: 5),
        cancelled: true,
      ),
      isFalse,
    );
  });

  test('emergency uses the primary contact, or SAMU when there is none', () {
    final withFamily = AppStateData(
      userName: 'Ana',
      contacts: const [
        FamilyContact(
          id: '1',
          name: 'Maria',
          phone: '11987654321',
          isPrimary: true,
        ),
      ],
    );
    final plan = emergencyPlanFor(withFamily);
    expect(plan.number, '11987654321');
    expect(plan.who, 'Maria');
    expect(plan.usesSamu, isFalse);
    expect(
      plan.message,
      'EMERGÊNCIA! Ana precisa de ajuda agora. Por favor ligue.',
    );
    expect(plan.canWhatsApp, isTrue);

    final alone = emergencyPlanFor(const AppStateData(userName: 'Ana'));
    expect(alone.number, AppConfig.samuNumber);
    expect(alone.usesSamu, isTrue);
    expect(alone.canWhatsApp, isFalse);
  });

  test('check-in message is the fixed family text', () {
    expect(AppConfig.checkInMessage, 'Estou bem hoje! ❤️');
  });

  test('dose status and taken payload', () {
    final now = DateTime(2026, 12, 5, 10);
    expect(
      evaluateDose(now: now, time: '11:00', taken: false),
      DoseState.upcoming,
    );
    expect(evaluateDose(now: now, time: '10:00', taken: false), DoseState.due);
    expect(
      evaluateDose(now: now, time: '08:00', taken: false),
      DoseState.missed,
    );
    expect(evaluateDose(now: now, time: '08:00', taken: true), DoseState.taken);

    const state = AppStateData();
    final once = applyTakenPayload(state, 'took|m1|08:00', now);
    expect(once!.takenDoses, {'m1|08:00|2026-12-05'});
    final twice = applyTakenPayload(once, 'took|m1|08:00', now);
    expect(twice!.takenDoses, once.takenDoses);
    expect(applyTakenPayload(state, 'nope', now), isNull);

    expect(
      hasMissedDose(
        const AppStateData(
          medicines: [
            Medicine(id: 'm1', name: 'Dipirona', times: ['08:00']),
          ],
        ),
        now,
      ),
      isTrue,
    );
  });

  test('state json roundtrip and corrupt prefs reset', () async {
    const original = AppStateData(
      userName: 'Ana',
      setupComplete: true,
      voiceEnabled: false,
      textSize: TextSize.muitoGrande,
      contacts: [
        FamilyContact(
          id: 'c1',
          name: 'Maria',
          phone: '11987654321',
          isPrimary: true,
        ),
      ],
      medicines: [
        Medicine(id: 'm1', name: 'Dipirona', times: ['08:00', '20:00']),
      ],
      checkInDays: {'2026-12-05'},
      takenDoses: {'m1|08:00|2026-12-05'},
    );
    final restored = AppStateData.fromJson(
      jsonDecode(jsonEncode(original.toJson())) as Map<String, dynamic>,
    );
    expect(restored.userName, 'Ana');
    expect(restored.textSize, TextSize.muitoGrande);
    expect(restored.contacts.single.name, 'Maria');
    expect(restored.medicines.single.times, ['08:00', '20:00']);
    expect(restored.checkInDays, {'2026-12-05'});

    SharedPreferences.setMockInitialValues({
      PrefsRepository.storageKey: '{not json',
    });
    final prefs = await SharedPreferences.getInstance();
    final repository = PrefsRepository(prefs);
    expect((await repository.load()).setupComplete, isFalse);
    await repository.save(original);
    expect((await repository.load()).userName, 'Ana');
  });

  test('contact cap, primary replacement, and check-in day', () async {
    final harness = Harness();
    final controller = AppController(
      repository: MemoryRepository(harness.readyState()),
      actions: harness.actions = RecordingActions(),
      scheduler: NoopScheduler(),
      speaker: FakeSpeaker(),
      clock: () => harness.now,
      ids: () {
        harness.ids += 1;
        return 'id-${harness.ids}';
      },
    );
    await controller.load();
    await controller.recordCheckIn();
    expect(controller.checkedInToday, isTrue);
    await controller.recordCheckIn();
    expect(controller.state.checkInDays.length, 1);

    for (var i = 0; i < 4; i++) {
      expect(
        await controller.saveContact(name: 'Pessoa $i', phone: '1199999000$i'),
        isNull,
      );
    }
    expect(controller.state.contacts.length, 5);
    expect(
      await controller.saveContact(name: 'Extra', phone: '11988887777'),
      isNotNull,
    );

    final second = controller.state.contacts[1];
    await controller.makePrimary(second.id);
    expect(controller.primary?.id, second.id);
    await controller.deleteContact(second.id);
    expect(controller.primary?.isPrimary, isTrue);
  });

  test('button colors clear WCAG AAA against white text', () {
    const white = Color(0xFFFFFFFF);
    expect(contrastRatio(white, AppColors.emergency), greaterThanOrEqualTo(7));
    expect(contrastRatio(white, AppColors.checkIn), greaterThanOrEqualTo(7));
    expect(contrastRatio(white, AppColors.medicine), greaterThanOrEqualTo(7));
    expect(contrastRatio(white, AppColors.family), greaterThanOrEqualTo(7));
    expect(
      contrastRatio(AppColors.ink, AppColors.background),
      greaterThanOrEqualTo(7),
    );
    expect(TextSize.grande.base, greaterThanOrEqualTo(22));
    expect(TextSize.muitoGrande.base, greaterThan(TextSize.grande.base));
  });
}
