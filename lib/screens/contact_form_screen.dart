import 'package:material_ui/material_ui.dart';
import 'package:vovofacil/models/app_state.dart';
import 'package:vovofacil/theme/app_theme.dart';
import 'package:vovofacil/widgets/app_scope.dart';
import 'package:vovofacil/widgets/big_button.dart';
import 'package:vovofacil/widgets/big_text_field.dart';
import 'package:vovofacil/widgets/phone_keypad.dart';
import 'package:vovofacil/widgets/screen_scaffold.dart';

class ContactFormScreen extends StatefulWidget {
  const ContactFormScreen({super.key, this.existing});

  final FamilyContact? existing;

  @override
  State<ContactFormScreen> createState() => _ContactFormScreenState();
}

class _ContactFormScreenState extends State<ContactFormScreen> {
  late final TextEditingController _name;
  late String _phone;
  late String _whatsApp;
  late bool _sameNumber;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.existing?.name ?? '');
    _phone = widget.existing?.phone ?? '';
    _sameNumber = widget.existing?.whatsAppSameAsPhone ?? true;
    _whatsApp = widget.existing?.whatsAppPhone ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    setState(() => _busy = true);
    final app = AppScope.of(context);
    final error = await app.saveContact(
      id: widget.existing?.id,
      name: _name.text,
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
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.existing != null;
    return ScreenScaffold(
      title: editing ? 'Editar pessoa' : 'Nova pessoa',
      summary: editing
          ? 'Editar pessoa. Nome, telefone e WhatsApp.'
          : 'Nova pessoa. Diga o nome, o telefone e o WhatsApp.',
      children: [
        BigTextField(label: 'Nome', controller: _name),
        const SizedBox(height: 16),
        Text('Telefone com DDD', style: Theme.of(context).textTheme.titleLarge),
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
                ?.copyWith(color: AppColors.emergency),
          ),
        ],
        const SizedBox(height: 16),
        BigButton(
          label: 'SALVAR',
          semanticsLabel: 'Salvar pessoa',
          icon: Icons.check,
          background: AppColors.family,
          onPressed: _busy ? null : _save,
        ),
      ],
    );
  }
}
