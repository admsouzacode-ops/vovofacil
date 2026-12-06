import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vovofacil/app_config.dart';
import 'package:vovofacil/logic/phones.dart';
import 'package:vovofacil/models/app_state.dart';
import 'package:vovofacil/screens/contact_form_screen.dart';
import 'package:vovofacil/theme/app_theme.dart';
import 'package:vovofacil/widgets/app_scope.dart';
import 'package:vovofacil/widgets/big_button.dart';
import 'package:vovofacil/widgets/confirm_sheet.dart';
import 'package:vovofacil/widgets/screen_scaffold.dart';

class FamilyScreen extends StatelessWidget {
  const FamilyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final contacts = app.state.contacts;
    final canAdd = contacts.length < AppConfig.maxFamilyContacts;
    return ScreenScaffold(
      title: 'Família',
      summary: contacts.isEmpty
          ? 'Família. Ninguém salvo ainda.'
          : 'Família. ${contacts.length} ${contacts.length == 1 ? 'pessoa' : 'pessoas'}.',
      children: [
        if (contacts.isEmpty)
          Text(
            'Ninguém salvo ainda.',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        for (final contact in contacts) ...[
          _ContactCard(contact: contact),
          const SizedBox(height: 16),
        ],
        if (canAdd)
          BigButton(
            key: const Key('add-contact'),
            label: 'ADICIONAR PESSOA',
            semanticsLabel: 'Adicionar pessoa',
            icon: Icons.person_add,
            background: AppColors.family,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ContactFormScreen(),
                ),
              );
            },
          )
        else
          Text(
            'Limite de ${AppConfig.maxFamilyContacts} pessoas.',
            style: Theme.of(context).textTheme.titleLarge,
          ),
      ],
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({required this.contact});

  final FamilyContact contact;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final phone = PhoneNumbers.format(contact.phone);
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
          Text(contact.name, style: Theme.of(context).textTheme.headlineMedium),
          Text(phone, style: Theme.of(context).textTheme.titleLarge),
          if (contact.isPrimary) ...[
            const SizedBox(height: 8),
            Text(
              'PRINCIPAL',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(color: AppColors.family),
            ),
          ],
          const SizedBox(height: 12),
          BigButton(
            label: 'LIGAR',
            semanticsLabel: 'Ligar para ${contact.name}, $phone',
            icon: Icons.phone_in_talk,
            background: AppColors.emergency,
            onPressed: () async {
              final opened = await app.actions.dial(contact.phone);
              if (!context.mounted) return;
              if (opened) {
                HapticFeedback.heavyImpact();
                app.speakIfEnabled('Ligando para ${contact.name}.');
              }
            },
          ),
          const SizedBox(height: 8),
          BigButton(
            label: 'WHATSAPP',
            semanticsLabel: 'Abrir WhatsApp de ${contact.name}',
            icon: Icons.chat,
            background: AppColors.checkIn,
            onPressed: () async {
              final opened = await app.actions.openWhatsApp(
                contact.whatsAppNumber,
                AppConfig.whatsAppHello,
              );
              if (!opened) {
                await app.actions.share(AppConfig.whatsAppHello);
              }
            },
          ),
          if (!contact.isPrimary) ...[
            const SizedBox(height: 8),
            BigButton(
              label: 'TORNAR PRINCIPAL',
              semanticsLabel: 'Tornar ${contact.name} o contato principal',
              filled: false,
              onPressed: () => app.makePrimary(contact.id),
            ),
          ],
          const SizedBox(height: 8),
          BigButton(
            label: 'EDITAR',
            semanticsLabel: 'Editar ${contact.name}',
            filled: false,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ContactFormScreen(existing: contact),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          BigButton(
            label: 'APAGAR',
            semanticsLabel: 'Apagar ${contact.name}',
            background: AppColors.emergency,
            onPressed: () async {
              final ok = await confirmAction(
                context,
                title: 'Apagar ${contact.name}?',
                body: 'O telefone sai deste celular.',
                confirmLabel: 'SIM, APAGAR',
              );
              if (!ok) return;
              await app.deleteContact(contact.id);
            },
          ),
        ],
      ),
    );
  }
}
