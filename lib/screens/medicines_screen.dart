import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vovofacil/app_config.dart';
import 'package:vovofacil/logic/doses.dart';
import 'package:vovofacil/models/app_state.dart';
import 'package:vovofacil/screens/medicine_form_screen.dart';
import 'package:vovofacil/theme/app_theme.dart';
import 'package:vovofacil/widgets/app_scope.dart';
import 'package:vovofacil/widgets/big_button.dart';
import 'package:vovofacil/widgets/confirm_sheet.dart';
import 'package:vovofacil/widgets/screen_scaffold.dart';

class MedicinesScreen extends StatelessWidget {
  const MedicinesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final medicines = app.state.medicines;
    return ScreenScaffold(
      title: 'Remédios',
      summary: medicines.isEmpty
          ? 'Remédios. Nenhum remédio ainda.'
          : 'Remédios. ${medicines.length} ${medicines.length == 1 ? 'remédio' : 'remédios'}.',
      children: [
        if (medicines.isEmpty)
          Text(
            'Nenhum remédio ainda.',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        for (final medicine in medicines) ...[
          _MedicineCard(medicine: medicine),
          const SizedBox(height: 16),
        ],
        BigButton(
          key: const Key('add-medicine'),
          label: 'ADICIONAR REMÉDIO',
          semanticsLabel: 'Adicionar remédio',
          icon: Icons.add,
          background: AppColors.medicine,
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const MedicineFormScreen(),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _MedicineCard extends StatelessWidget {
  const _MedicineCard({required this.medicine});

  final Medicine medicine;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.ink, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            medicine.name,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          for (final time in medicine.times) ...[
            _DoseRow(medicine: medicine, time: time),
            const SizedBox(height: 8),
          ],
          BigButton(
            label: 'EDITAR',
            semanticsLabel: 'Editar ${medicine.name}',
            filled: false,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => MedicineFormScreen(existing: medicine),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          BigButton(
            label: 'APAGAR',
            semanticsLabel: 'Apagar ${medicine.name}',
            background: AppColors.emergency,
            onPressed: () async {
              final ok = await confirmAction(
                context,
                title: 'Apagar ${medicine.name}?',
                body: 'Os avisos deste remédio param.',
                confirmLabel: 'SIM, APAGAR',
              );
              if (!ok) return;
              await app.deleteMedicine(medicine.id);
            },
          ),
        ],
      ),
    );
  }
}

class _DoseRow extends StatelessWidget {
  const _DoseRow({required this.medicine, required this.time});

  final Medicine medicine;
  final String time;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final status = app.statusFor(medicine, time);
    final color = switch (status) {
      DoseState.taken => AppColors.checkIn,
      DoseState.missed => AppColors.warning,
      DoseState.due => AppColors.emergency,
      DoseState.upcoming => AppColors.ink,
    };
    final label = doseStateLabel(status);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '$time · $label',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(color: color),
        ),
        if (status != DoseState.taken) ...[
          const SizedBox(height: 8),
          BigButton(
            label: 'TOMEI',
            semanticsLabel: 'Tomei ${medicine.name} das $time',
            icon: Icons.check,
            background: AppColors.checkIn,
            onPressed: () async {
              await app.markTaken(medicine.id, time);
              if (!context.mounted) return;
              HapticFeedback.heavyImpact();
              app.speakIfEnabled('Remédio registrado.');
            },
          ),
        ],
        const SizedBox(height: 8),
        BigButton(
          label: 'AVISAR FAMÍLIA',
          semanticsLabel: status == DoseState.missed
              ? 'Avisar a família que ainda não tomou ${medicine.name} das $time'
              : 'Avisar a família que tomou ${medicine.name} das $time',
          filled: false,
          onPressed: () async {
            final message = status == DoseState.missed
                ? AppConfig.missedMedicineMessage(medicine.name, time)
                : AppConfig.tookMedicineMessage(medicine.name, time);
            final contact = app.primary;
            var opened = false;
            if (contact != null) {
              opened = await app.actions.openWhatsApp(contact.phone, message);
            }
            if (!opened) {
              await app.actions.share(message);
            }
          },
        ),
      ],
    );
  }
}
