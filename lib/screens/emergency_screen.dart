import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vovofacil/logic/emergency_plan.dart';
import 'package:vovofacil/logic/phones.dart';
import 'package:vovofacil/theme/app_theme.dart';
import 'package:vovofacil/widgets/app_scope.dart';
import 'package:vovofacil/widgets/big_button.dart';
import 'package:vovofacil/widgets/screen_scaffold.dart';

class EmergencyScreen extends StatefulWidget {
  const EmergencyScreen({super.key});

  @override
  State<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends State<EmergencyScreen> {
  bool _dialed = false;
  String? _error;

  Future<void> _dial() async {
    final app = AppScope.of(context);
    final plan = emergencyPlanFor(app.state);
    final opened = await app.actions.dial(plan.number);
    if (!mounted) return;
    if (!opened) {
      setState(() => _error = 'Não consegui abrir o telefone. Tente de novo.');
      app.speakIfEnabled(_error!);
      return;
    }
    HapticFeedback.heavyImpact();
    app.speakIfEnabled('Ligando para ${plan.who}.');
    setState(() {
      _dialed = true;
      _error = null;
    });
  }

  Future<void> _whatsApp() async {
    final app = AppScope.of(context);
    final plan = emergencyPlanFor(app.state);
    if (!plan.canWhatsApp) return;
    final opened = await app.actions.openWhatsApp(
      plan.whatsAppPhone,
      plan.message,
    );
    if (!opened) {
      await app.actions.share(plan.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final plan = emergencyPlanFor(app.state);
    final number = PhoneNumbers.format(plan.number);
    final summary = _dialed
        ? 'O telefone foi aberto para ligar para ${plan.who}. '
              'Você pode avisar a família com a mensagem: ${plan.message}'
        : 'Tem certeza? Vou ligar para ${plan.who}, número $number.';

    return ScreenScaffold(
      title: 'Emergência',
      summary: summary,
      announce: true,
      children: [
        Text('Tem certeza?', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          'Vou ligar para ${plan.who}.',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 4),
        Text(number, style: Theme.of(context).textTheme.headlineMedium),
        if (plan.usesSamu) ...[
          const SizedBox(height: 8),
          Text(
            'Não há um telefone da família salvo. O número é o SAMU.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(
            _error!,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: AppColors.emergency),
          ),
        ],
        const SizedBox(height: 16),
        if (!_dialed)
          BigButton(
            key: const Key('emergency-confirm'),
            label: 'SIM, LIGAR',
            semanticsLabel: 'Sim, ligar para ${plan.who}',
            icon: Icons.phone_in_talk,
            background: AppColors.emergency,
            onPressed: _dial,
          ),
        if (_dialed) ...[
          Text(
            'O telefone foi aberto.',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          if (plan.canWhatsApp)
            BigButton(
              key: const Key('emergency-whatsapp'),
              label: 'AVISAR NO WHATSAPP',
              semanticsLabel: 'Avisar no WhatsApp. ${plan.message}',
              icon: Icons.chat,
              background: AppColors.checkIn,
              onPressed: _whatsApp,
            ),
          const SizedBox(height: 12),
          BigButton(
            label: 'ENVIAR MENSAGEM',
            semanticsLabel:
                'Enviar mensagem por outro aplicativo. ${plan.message}',
            icon: Icons.share,
            filled: false,
            onPressed: () => app.actions.share(plan.message),
          ),
        ],
        const SizedBox(height: 12),
        BigButton(
          label: 'NÃO, VOLTAR',
          semanticsLabel: 'Não, voltar',
          filled: false,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ],
    );
  }
}
