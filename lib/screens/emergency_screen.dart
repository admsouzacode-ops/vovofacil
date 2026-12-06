import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vovofacil/app_config.dart';
import 'package:vovofacil/logic/emergency_plan.dart';
import 'package:vovofacil/logic/phones.dart';
import 'package:vovofacil/logic/sos_countdown.dart';
import 'package:vovofacil/theme/app_theme.dart';
import 'package:vovofacil/widgets/app_scope.dart';
import 'package:vovofacil/widgets/big_button.dart';
import 'package:vovofacil/widgets/screen_scaffold.dart';

class EmergencyScreen extends StatefulWidget {
  const EmergencyScreen({super.key});

  @override
  State<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _CallTarget {
  const _CallTarget({
    required this.number,
    required this.who,
    required this.samu,
  });

  final String number;
  final String who;
  final bool samu;
}

class _EmergencyScreenState extends State<EmergencyScreen> {
  Timer? _timer;
  int _elapsedSeconds = 0;
  bool _cancelled = false;
  bool _counting = true;
  bool _called = false;
  bool _armed = false;
  String? _error;
  _CallTarget _target = const _CallTarget(number: '', who: '', samu: false);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_armed) return;
    _armed = true;
    final plan = emergencyPlanFor(AppScope.of(context).state);
    _target = _CallTarget(
      number: plan.number,
      who: plan.who,
      samu: plan.usesSamu,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _called || _cancelled) return;
      _begin(_target);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _begin(_CallTarget target) {
    _timer?.cancel();
    setState(() {
      _target = target;
      _elapsedSeconds = 0;
      _cancelled = false;
      _counting = true;
      _called = false;
      _error = null;
    });
    final phrase = _phrase(SosCountdown.totalSeconds);
    AppScope.of(context).speakIfEnabled(phrase);
    _timer = Timer.periodic(const Duration(seconds: 1), _tick);
  }

  void _tick(Timer timer) {
    if (!mounted) {
      timer.cancel();
      return;
    }
    final next = _elapsedSeconds + 1;
    final place = SosCountdown.shouldPlaceCall(
      elapsed: Duration(seconds: next),
      cancelled: _cancelled,
    );
    if (place) {
      timer.cancel();
      setState(() => _elapsedSeconds = next);
      unawaited(_placeCall());
      return;
    }
    setState(() => _elapsedSeconds = next);
  }

  String _phrase(int remaining) {
    return 'Ligando para ${_target.who} em $remaining...';
  }

  Future<void> _placeCall() async {
    final app = AppScope.of(context);
    final direct = await app.actions.canPlaceDirectCall();
    var opened = false;
    if (direct) {
      opened = await app.actions.placeDirectCall(_target.number);
    }
    if (!opened) {
      opened = await app.actions.dial(_target.number);
    }
    if (!mounted) return;
    if (!opened) {
      setState(() {
        _counting = false;
        _error = 'Não consegui ligar. Tente de novo.';
      });
      app.speakIfEnabled(_error!);
      return;
    }
    HapticFeedback.heavyImpact();
    app.speakIfEnabled('Ligando para ${_target.who}.');
    setState(() {
      _counting = false;
      _called = true;
      _error = null;
    });
  }

  void _cancel() {
    _cancelled = true;
    _timer?.cancel();
    setState(() => _counting = false);
    AppScope.of(context).speakIfEnabled('Ligação cancelada.');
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
    final remaining = SosCountdown.remaining(
      Duration(seconds: _elapsedSeconds),
    );
    final summary = _counting
        ? _phrase(remaining)
        : 'SOS. Ligar de novo para ${plan.who}, ligar para o SAMU, ou abrir o WhatsApp.';

    return ScreenScaffold(
      title: 'SOS',
      summary: summary,
      announce: true,
      children: [
        if (_counting) ...[
          Text(
            _phrase(remaining),
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 12),
          Text(
            '$remaining',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontSize: 96, color: AppColors.emergency),
          ),
          const SizedBox(height: 16),
          BigButton(
            key: const Key('sos-cancel'),
            label: 'CANCELAR',
            semanticsLabel: 'Cancelar a ligação',
            icon: Icons.close,
            background: AppColors.emergency,
            onPressed: _cancel,
          ),
        ] else ...[
          Text(
            _cancelled
                ? 'Ligação cancelada.'
                : (_called ? 'A ligação foi feita.' : 'A ligação não saiu.'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(color: AppColors.emergency),
            ),
          ],
          const SizedBox(height: 16),
          BigButton(
            key: const Key('sos-again'),
            label: 'LIGAR DE NOVO',
            semanticsLabel: 'Ligar de novo para ${plan.who}',
            icon: Icons.phone_in_talk,
            background: AppColors.emergency,
            onPressed: () => _begin(
              _CallTarget(
                number: plan.number,
                who: plan.who,
                samu: plan.usesSamu,
              ),
            ),
          ),
          const SizedBox(height: 12),
          BigButton(
            key: const Key('sos-samu'),
            label: 'LIGAR 192 (SAMU)',
            semanticsLabel: 'Ligar para o SAMU, número 192',
            icon: Icons.local_hospital,
            background: AppColors.medicine,
            onPressed: () => _begin(
              const _CallTarget(
                number: AppConfig.samuNumber,
                who: AppConfig.samuLabel,
                samu: true,
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (plan.canWhatsApp)
            BigButton(
              key: const Key('emergency-whatsapp'),
              label: 'WHATSAPP',
              semanticsLabel: 'Abrir WhatsApp. ${plan.message}',
              icon: Icons.chat,
              background: AppColors.checkIn,
              onPressed: _whatsApp,
            ),
        ],
        const SizedBox(height: 12),
        Text(
          PhoneNumbers.format(_counting ? _target.number : plan.number),
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ],
    );
  }
}
