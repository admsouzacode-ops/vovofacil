import 'package:material_ui/material_ui.dart';
import 'package:vovofacil/app_config.dart';
import 'package:vovofacil/theme/app_theme.dart';
import 'package:vovofacil/widgets/app_scope.dart';
import 'package:vovofacil/widgets/big_button.dart';
import 'package:vovofacil/widgets/big_text_field.dart';
import 'package:vovofacil/widgets/phone_keypad.dart';
import 'package:vovofacil/widgets/screen_scaffold.dart';
import 'package:vovofacil/screens/home_screen.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _name = TextEditingController();
  final _contact = TextEditingController();
  String _phone = '';
  String _whatsApp = '';
  bool _sameNumber = true;
  bool _askPermission = false;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _contact.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    if (_busy) return;
    setState(() => _busy = true);
    final app = AppScope.of(context);
    final error = await app.completeSetup(
      userName: _name.text,
      contactName: _contact.text,
      phone: _phone,
      whatsAppSameAsPhone: _sameNumber,
      whatsAppPhone: _whatsApp,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _error = error;
        _busy = false;
      });
      app.speakIfEnabled(error);
      return;
    }
    setState(() {
      _askPermission = true;
      _busy = false;
    });
    app.speakIfEnabled(
      'Para ligar direto no SOS, o aplicativo precisa de permissão para fazer ligações. '
      'A ligação só sai depois de 5 segundos, e você pode cancelar.',
    );
  }

  Future<void> _allowCalls() async {
    final app = AppScope.of(context);
    await app.actions.requestCallPermission();
    if (!mounted) return;
    _goHome();
  }

  void _goHome() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ScreenScaffold(
      title: AppConfig.appName,
      announce: true,
      summary: _askPermission
          ? 'Para ligar direto no SOS, permita as ligações. '
                'A ligação só sai depois de 5 segundos e você pode cancelar.'
          : 'Olá. Eu sou ${AppConfig.appName}. ${AppConfig.tagline}. '
                'Diga o seu nome e o telefone de quem vai ajudar.',
      children: [
        if (_askPermission) ...[
          Text(
            'Posso ligar direto?',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 12),
          Text(
            'No SOS, o ${AppConfig.appName} liga para a pessoa escolhida depois de 5 segundos. '
            'Um botão vermelho grande cancela. Sem esta permissão, o discador abre e você confirma lá.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          BigButton(
            label: 'PERMITIR LIGAÇÃO',
            semanticsLabel: 'Permitir que o aplicativo faça a ligação do SOS',
            icon: Icons.phone_in_talk,
            background: AppColors.emergency,
            onPressed: _allowCalls,
          ),
          const SizedBox(height: 12),
          BigButton(
            label: 'AGORA NÃO',
            semanticsLabel: 'Não permitir ligações diretas agora',
            filled: false,
            onPressed: _goHome,
          ),
        ] else ...[
          Text(AppConfig.tagline, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 16),
          BigTextField(label: 'Seu nome', controller: _name),
          const SizedBox(height: 16),
          BigTextField(label: 'Nome de quem vai ajudar', controller: _contact),
          const SizedBox(height: 16),
          Text(
            'Telefone com DDD',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          PhoneKeypad(
            digits: _phone,
            onChanged: (value) => setState(() => _phone = value),
          ),
          const SizedBox(height: 16),
          Text('WhatsApp', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          BigButton(
            label: 'MESMO NÚMERO',
            semanticsLabel: _sameNumber
                ? 'WhatsApp no mesmo número, selecionado'
                : 'Usar o mesmo número no WhatsApp',
            filled: _sameNumber,
            background: AppColors.checkIn,
            onPressed: () => setState(() => _sameNumber = true),
          ),
          const SizedBox(height: 8),
          BigButton(
            label: 'OUTRO NÚMERO',
            semanticsLabel: _sameNumber
                ? 'Usar outro número no WhatsApp'
                : 'WhatsApp em outro número, selecionado',
            filled: !_sameNumber,
            background: AppColors.checkIn,
            onPressed: () => setState(() => _sameNumber = false),
          ),
          if (!_sameNumber) ...[
            const SizedBox(height: 8),
            PhoneKeypad(
              digits: _whatsApp,
              onChanged: (value) => setState(() => _whatsApp = value),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 16),
          BigButton(
            label: 'COMEÇAR',
            semanticsLabel: 'Começar',
            icon: Icons.check,
            onPressed: _busy ? null : _start,
          ),
        ],
      ],
    );
  }
}
