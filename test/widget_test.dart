import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vovofacil/app_config.dart';
import 'package:vovofacil/models/app_state.dart';

import 'support.dart';

void main() {
  testWidgets('home shows four big actions and does not dial yet', (
    tester,
  ) async {
    final harness = Harness();
    final semantics = tester.ensureSemantics();
    try {
      await harness.pump(tester);

      expect(find.text('EMERGÊNCIA'), findsOneWidget);
      expect(find.text('ESTOU BEM'), findsOneWidget);
      expect(find.text('REMÉDIOS'), findsOneWidget);
      expect(find.text('FAMÍLIA'), findsOneWidget);
      expect(find.text(AppConfig.appName), findsWidgets);
      expect(find.text('OUVIR'), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          'Emergência. Liga para Maria, número (11) 98765-4321.',
        ),
        findsOneWidget,
      );

      final emergency = tester.getSize(find.byKey(const Key('home-emergency')));
      expect(emergency.height, greaterThanOrEqualTo(88));
      expect(emergency.width, greaterThanOrEqualTo(300));
      expect(harness.actions.dials, isEmpty);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('SOS countdown can be cancelled before the call', (tester) async {
    final harness = Harness();
    await harness.pump(tester);

    await tester.tap(find.byKey(const Key('home-emergency')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('Ligando para Maria'), findsWidgets);
    expect(harness.actions.directCalls, isEmpty);
    expect(harness.actions.dials, isEmpty);

    await tester.tap(find.byKey(const Key('sos-cancel')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 6));
    expect(harness.actions.directCalls, isEmpty);
    expect(harness.actions.dials, isEmpty);
    expect(find.text('LIGAR DE NOVO'), findsOneWidget);
  });

  testWidgets('SOS places a direct call after five seconds', (tester) async {
    final harness = Harness();
    await harness.pump(tester);

    await tester.tap(find.byKey(const Key('home-emergency')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(seconds: 5));
    expect(harness.actions.directCalls, ['11987654321']);
    expect(harness.actions.dials, isEmpty);
    expect(find.text('LIGAR DE NOVO'), findsOneWidget);

    await tester.tap(find.byKey(const Key('emergency-whatsapp')));
    await tester.pump();
    expect(harness.actions.whatsApps.single.$1, '11987654321');
    expect(
      harness.actions.whatsApps.single.$2,
      'EMERGÊNCIA! Ana precisa de ajuda agora. Por favor ligue.',
    );
  });

  testWidgets('without a family phone, emergency dials SAMU', (tester) async {
    final harness = Harness();
    await harness.pump(
      tester,
      state: const AppStateData(
        userName: 'Ana',
        setupComplete: true,
        voiceEnabled: false,
      ),
    );
    await tester.tap(find.byKey(const Key('home-emergency')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(seconds: 5));
    expect(harness.actions.directCalls, [AppConfig.samuNumber]);
    expect(find.text('WHATSAPP'), findsNothing);
    expect(find.text('LIGAR 192 (SAMU)'), findsOneWidget);
  });

  testWidgets('estou bem records today and opens the family message', (
    tester,
  ) async {
    final harness = Harness();
    await harness.pump(tester);

    await tester.tap(find.byKey(const Key('home-checkin')));
    await tester.pumpAndSettle();

    expect(harness.controller.checkedInToday, isTrue);
    expect(harness.actions.whatsApps.single.$2, AppConfig.checkInMessage);
    expect(find.text('FEITO HOJE'), findsOneWidget);

    await tester.tap(find.byKey(const Key('home-checkin')));
    await tester.pumpAndSettle();
    expect(find.text('Avisar de novo?'), findsOneWidget);
    await tester.tap(find.text('NÃO'));
    await tester.pumpAndSettle();
    expect(harness.actions.whatsApps, hasLength(1));
  });

  testWidgets('setup, medicine, text size, and large font do not overflow', (
    tester,
  ) async {
    final harness = Harness();
    await harness.pump(
      tester,
      state: const AppStateData(voiceEnabled: false),
      textScale: 2,
    );

    await tester.enterText(find.byType(TextField).at(0), 'Ana');
    await tester.enterText(find.byType(TextField).at(1), 'Maria');
    final semantics = tester.ensureSemantics();
    try {
      for (final digit in '11987654321'.split('')) {
        final key = find.bySemanticsLabel('Número $digit');
        await tester.ensureVisible(key);
        await tester.tap(key);
        await tester.pump();
      }
      await tester.ensureVisible(find.text('COMEÇAR'));
      await tester.tap(find.text('COMEÇAR'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('AGORA NÃO'));
      await tester.pumpAndSettle();
    } finally {
      semantics.dispose();
    }
    expect(find.text('EMERGÊNCIA'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const Key('home-medicines')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('add-medicine')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Dipirona');
    await tester.ensureVisible(find.byKey(const Key('save-medicine')));
    await tester.tap(find.byKey(const Key('save-medicine')));
    await tester.pumpAndSettle();
    expect(find.text('Dipirona'), findsOneWidget);
    expect(find.textContaining('08:00'), findsWidgets);
    expect(harness.scheduler.syncs, greaterThan(0));
    expect(tester.takeException(), isNull);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Tem horário atrasado'), findsOneWidget);

    await tester.tap(find.text('AJUSTES'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('MUITO GRANDE'));
    await tester.pumpAndSettle();
    final context = tester.element(find.text('MUITO GRANDE'));
    expect(Theme.of(context).textTheme.bodyLarge?.fontSize, 28);
    expect(tester.takeException(), isNull);
  });

  testWidgets('family stops at five people', (tester) async {
    final harness = Harness();
    await harness.pump(
      tester,
      state: AppStateData(
        userName: 'Ana',
        setupComplete: true,
        voiceEnabled: false,
        contacts: [
          for (var i = 0; i < 5; i++)
            FamilyContact(
              id: 'c$i',
              name: 'Pessoa $i',
              phone: '1199999000$i',
              isPrimary: i == 0,
            ),
        ],
      ),
    );
    await tester.tap(find.byKey(const Key('home-family')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('add-contact')), findsNothing);
    expect(find.text('Limite de 5 pessoas.'), findsOneWidget);
  });

  testWidgets('voice setting speaks the button label', (tester) async {
    final harness = Harness();
    await harness.pump(
      tester,
      state: const AppStateData(
        userName: 'Ana',
        setupComplete: true,
        voiceEnabled: true,
        contacts: [
          FamilyContact(
            id: 'c1',
            name: 'Maria',
            phone: '11987654321',
            isPrimary: true,
          ),
        ],
      ),
    );
    expect(harness.speaker.spoken, isNotEmpty);
    final before = harness.speaker.spoken.length;
    await tester.tap(find.byKey(const Key('home-family')));
    await tester.pumpAndSettle();
    expect(harness.speaker.spoken.skip(before), contains('FAMÍLIA'));
  });
}
