import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vovofacil/app_config.dart';
import 'package:vovofacil/logic/doses.dart';
import 'package:vovofacil/logic/emergency_plan.dart';
import 'package:vovofacil/logic/phones.dart';
import 'package:vovofacil/screens/emergency_screen.dart';
import 'package:vovofacil/screens/family_screen.dart';
import 'package:vovofacil/screens/medicines_screen.dart';
import 'package:vovofacil/screens/settings_screen.dart';
import 'package:vovofacil/theme/app_theme.dart';
import 'package:vovofacil/widgets/app_scope.dart';
import 'package:vovofacil/widgets/big_button.dart';
import 'package:vovofacil/widgets/confirm_sheet.dart';
import 'package:vovofacil/widgets/screen_scaffold.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _checkIn(BuildContext context) async {
    final app = AppScope.of(context);
    if (app.checkedInToday) {
      final again = await confirmAction(
        context,
        title: 'Avisar de novo?',
        body: 'Você já avisou que está bem hoje.',
        confirmLabel: 'SIM, AVISAR',
        confirmColor: AppColors.checkIn,
      );
      if (!again || !context.mounted) return;
    }
    await app.recordCheckIn();
    if (!context.mounted) return;
    HapticFeedback.heavyImpact();
    app.speakIfEnabled('Registrado. Você está bem hoje.');
    final message = AppConfig.checkInMessage;
    final contact = app.sosContact;
    var opened = false;
    if (contact != null) {
      opened = await app.actions.openWhatsApp(contact.whatsAppNumber, message);
    }
    if (!opened) {
      await app.actions.share(message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final state = app.state;
    final plan = emergencyPlanFor(state);
    final checked = app.checkedInToday;
    final missed = hasMissedDose(state, app.clock());
    final greeting = state.userName.trim().isEmpty
        ? 'Olá'
        : 'Olá, ${state.userName.trim()}';
    final summary = StringBuffer()
      ..write('$greeting. ${AppConfig.appName}. ${AppConfig.tagline}. ')
      ..write(
        checked
            ? 'Você já avisou que está bem hoje. '
            : 'Você ainda não avisou que está bem hoje. ',
      )
      ..write(
        'Emergência liga para ${plan.who}. '
        'Estou bem, remédios e família.',
      );

    return ScreenScaffold(
      title: AppConfig.appName,
      summary: summary.toString(),
      announce: true,
      children: [
        Text(greeting, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 4),
        Text(AppConfig.tagline, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 16),
        BigButton(
          key: const Key('home-emergency'),
          label: 'EMERGÊNCIA',
          semanticsLabel:
              'Emergência. Liga para ${plan.who}, número ${PhoneNumbers.format(plan.number)}.',
          subtitle: 'Ligar para ${plan.who}',
          icon: Icons.phone_in_talk,
          background: AppColors.emergency,
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const EmergencyScreen()),
            );
          },
        ),
        const SizedBox(height: 12),
        BigButton(
          key: const Key('home-checkin'),
          label: checked ? 'FEITO HOJE' : 'ESTOU BEM',
          semanticsLabel: checked
              ? 'Feito hoje. Toque para avisar a família de novo.'
              : 'Estou bem. Avisar a família que você está bem hoje.',
          subtitle: checked ? 'Toque para avisar de novo' : 'Avisar a família',
          icon: checked ? Icons.check_circle : Icons.favorite,
          background: AppColors.checkIn,
          onPressed: () => _checkIn(context),
        ),
        const SizedBox(height: 12),
        BigButton(
          key: const Key('home-medicines'),
          label: 'REMÉDIOS',
          semanticsLabel: missed
              ? 'Remédios. Tem horário atrasado.'
              : 'Remédios. Ver e cadastrar os horários.',
          subtitle: missed ? 'Tem horário atrasado' : 'Ver os horários',
          icon: Icons.medication,
          background: AppColors.medicine,
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const MedicinesScreen()),
            );
          },
        ),
        const SizedBox(height: 12),
        BigButton(
          key: const Key('home-family'),
          label: 'FAMÍLIA',
          semanticsLabel: 'Família. Ligar ou mandar mensagem.',
          subtitle: state.contacts.isEmpty
              ? 'Adicionar alguém'
              : '${state.contacts.length} ${state.contacts.length == 1 ? 'pessoa' : 'pessoas'}',
          icon: Icons.groups,
          background: AppColors.family,
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const FamilyScreen()),
            );
          },
        ),
        const SizedBox(height: 12),
        BigButton(
          label: 'AJUSTES',
          semanticsLabel: 'Ajustes. Tamanho do texto e voz.',
          icon: Icons.settings,
          filled: false,
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
            );
          },
        ),
      ],
    );
  }
}
