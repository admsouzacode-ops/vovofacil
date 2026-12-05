import 'package:material_ui/material_ui.dart';
import 'package:vovofacil/app_config.dart';
import 'package:vovofacil/logic/doses.dart';
import 'package:vovofacil/models/app_state.dart';
import 'package:vovofacil/theme/app_theme.dart';
import 'package:vovofacil/widgets/app_scope.dart';
import 'package:vovofacil/widgets/big_button.dart';
import 'package:vovofacil/widgets/big_text_field.dart';
import 'package:vovofacil/widgets/screen_scaffold.dart';

class MedicineFormScreen extends StatefulWidget {
  const MedicineFormScreen({super.key, this.existing});

  final Medicine? existing;

  @override
  State<MedicineFormScreen> createState() => _MedicineFormScreenState();
}

class _MedicineFormScreenState extends State<MedicineFormScreen> {
  late final TextEditingController _name;
  late List<String> _times;
  int _hour = 8;
  int _minute = 0;
  String? _error;
  String? _notice;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.existing?.name ?? '');
    _times = [
      if (widget.existing != null) ...widget.existing!.times else '08:00',
    ];
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String get _draft =>
      '${_hour.toString().padLeft(2, '0')}:${_minute.toString().padLeft(2, '0')}';

  void _addTime() {
    if (_times.contains(_draft)) return;
    if (_times.length >= AppConfig.maxMedicineTimes) {
      setState(
        () => _error = 'No máximo ${AppConfig.maxMedicineTimes} horários.',
      );
      return;
    }
    setState(() {
      _times = normalizeTimes([..._times, _draft]);
      _error = null;
    });
  }

  Future<void> _save() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _notice = null;
    });
    final app = AppScope.of(context);
    final error = await app.saveMedicine(
      id: widget.existing?.id,
      name: _name.text,
      times: _times,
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
    final allowed = await app.requestNotificationPermission();
    if (!mounted) return;
    if (!allowed) {
      setState(() {
        _notice = 'Remédio salvo. Sem permissão, o celular não avisa sozinho. Você ainda vê o horário aqui.';
        _busy = false;
      });
      app.speakIfEnabled(_notice!);
      return;
    }
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.existing != null;
    return ScreenScaffold(
      title: editing ? 'Editar remédio' : 'Novo remédio',
      summary: 'Remédio. Escolha o nome e o horário. O aviso pode atrasar alguns minutos.',
      children: [
        BigTextField(label: 'Nome do remédio', controller: _name),
        const SizedBox(height: 16),
        Text('Horário', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          _draft,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: BigButton(
                label: 'HORA −',
                semanticsLabel: 'Diminuir a hora',
                filled: false,
                onPressed: () => setState(() {
                  _hour = (_hour + 23) % 24;
                }),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: BigButton(
                label: 'HORA +',
                semanticsLabel: 'Aumentar a hora',
                filled: false,
                onPressed: () => setState(() {
                  _hour = (_hour + 1) % 24;
                }),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final minute in const [0, 15, 30, 45])
              SizedBox(
                width: 150,
                child: BigButton(
                  label: minute.toString().padLeft(2, '0'),
                  semanticsLabel:
                      'Minutos ${minute.toString().padLeft(2, '0')}',
                  filled: _minute == minute,
                  background: AppColors.medicine,
                  onPressed: () => setState(() => _minute = minute),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        BigButton(
          label: 'ADICIONAR ESTE HORÁRIO',
          semanticsLabel: 'Adicionar o horário $_draft',
          icon: Icons.add,
          background: AppColors.medicine,
          onPressed: _addTime,
        ),
        const SizedBox(height: 12),
        for (final time in _times) ...[
          BigButton(
            label: '$time  REMOVER',
            semanticsLabel: 'Remover o horário $time',
            filled: false,
            onPressed: () => setState(() {
              _times = [
                for (final item in _times)
                  if (item != time) item,
              ];
            }),
          ),
          const SizedBox(height: 8),
        ],
        Text(
          'O aviso pode chegar alguns minutos depois. Assim não pedimos permissão especial do Android.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(
            _error!,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: AppColors.emergency),
          ),
        ],
        if (_notice != null) ...[
          const SizedBox(height: 12),
          Text(_notice!, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          BigButton(
            label: 'ENTENDI',
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ],
        const SizedBox(height: 8),
        BigButton(
          key: const Key('save-medicine'),
          label: 'SALVAR',
          semanticsLabel: 'Salvar remédio',
          icon: Icons.check,
          background: AppColors.medicine,
          onPressed: _busy ? null : _save,
        ),
      ],
    );
  }
}
