import 'package:material_ui/material_ui.dart';
import 'package:vovofacil/app_config.dart';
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
      summary:
          'Olá. Eu sou ${AppConfig.appName}. ${AppConfig.tagline}. '
          'Diga o seu nome e o telefone de quem vai ajudar.',
      children: [
        Text(AppConfig.tagline, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 16),
        BigTextField(label: 'Seu nome', controller: _name),
        const SizedBox(height: 16),
        BigTextField(label: 'Nome de quem vai ajudar', controller: _contact),
        const SizedBox(height: 16),
        Text('Telefone com DDD', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        PhoneKeypad(
          digits: _phone,
          onChanged: (value) => setState(() => _phone = value),
        ),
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
    );
  }
}
