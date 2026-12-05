import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vovofacil/app.dart';
import 'package:vovofacil/data/app_repository.dart';
import 'package:vovofacil/models/app_state.dart';
import 'package:vovofacil/services/external_actions.dart';
import 'package:vovofacil/services/medicine_scheduler.dart';
import 'package:vovofacil/services/speaker.dart';
import 'package:vovofacil/state/app_controller.dart';

class Harness {
  Harness();

  late AppController controller;
  late RecordingActions actions;
  late FakeSpeaker speaker;
  late NoopScheduler scheduler;
  final DateTime now = DateTime(2026, 12, 5, 10);

  Future<void> pump(
    WidgetTester tester, {
    AppStateData? state,
    double textScale = 1,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 5000);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    actions = RecordingActions();
    speaker = FakeSpeaker();
    scheduler = NoopScheduler();
    final initial = state ?? readyState();
    controller = AppController(
      repository: MemoryRepository(initial),
      actions: actions,
      scheduler: scheduler,
      speaker: speaker,
      clock: () => now,
      ids: () {
        ids += 1;
        return 'id-$ids';
      },
    );
    await controller.load();
    await tester.pumpWidget(
      VovoApp(
        controller: controller,
        textScaler: textScale == 1 ? null : TextScaler.linear(textScale),
      ),
    );
    await tester.pumpAndSettle();
  }

  AppStateData readyState() {
    return AppStateData(
      userName: 'Ana',
      setupComplete: true,
      voiceEnabled: false,
      contacts: const [
        FamilyContact(
          id: 'c1',
          name: 'Maria',
          phone: '11987654321',
          isPrimary: true,
        ),
      ],
    );
  }

  int ids = 0;
}
