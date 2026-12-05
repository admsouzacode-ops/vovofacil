import 'package:material_ui/material_ui.dart';
import 'package:vovofacil/theme/app_theme.dart';
import 'package:vovofacil/widgets/app_scope.dart';
import 'package:vovofacil/widgets/big_button.dart';
import 'package:vovofacil/widgets/screen_scaffold.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final size = app.state.textSize;
    final voice = app.state.voiceEnabled;
    return ScreenScaffold(
      title: 'Ajustes',
      summary:
          'Ajustes. O texto está ${size.label}. '
          'A voz está ${voice ? 'ligada' : 'desligada'}.',
      children: [
        Text(
          'Tamanho do texto',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 12),
        BigButton(
          label: 'GRANDE',
          semanticsLabel: size == TextSize.grande
              ? 'Grande, selecionado'
              : 'Grande',
          icon: size == TextSize.grande
              ? Icons.check_circle
              : Icons.text_fields,
          background: AppColors.medicine,
          filled: size == TextSize.grande,
          onPressed: () => app.setTextSize(TextSize.grande),
        ),
        const SizedBox(height: 12),
        BigButton(
          label: 'MUITO GRANDE',
          semanticsLabel: size == TextSize.muitoGrande
              ? 'Muito grande, selecionado'
              : 'Muito grande',
          icon: size == TextSize.muitoGrande
              ? Icons.check_circle
              : Icons.text_increase,
          background: AppColors.medicine,
          filled: size == TextSize.muitoGrande,
          onPressed: () => app.setTextSize(TextSize.muitoGrande),
        ),
        const SizedBox(height: 24),
        Text('Voz', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          'Com a voz ligada, cada botão fala o nome quando você toca.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 12),
        BigButton(
          label: 'VOZ LIGADA',
          semanticsLabel: voice ? 'Voz ligada, selecionado' : 'Voz ligada',
          icon: Icons.volume_up,
          background: AppColors.checkIn,
          filled: voice,
          onPressed: () => app.setVoiceEnabled(true),
        ),
        const SizedBox(height: 12),
        BigButton(
          label: 'VOZ DESLIGADA',
          semanticsLabel: voice
              ? 'Voz desligada'
              : 'Voz desligada, selecionado',
          icon: Icons.volume_off,
          background: AppColors.ink,
          filled: !voice,
          onPressed: () => app.setVoiceEnabled(false),
        ),
      ],
    );
  }
}
