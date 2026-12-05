import 'package:material_ui/material_ui.dart';
import 'package:vovofacil/theme/app_theme.dart';
import 'package:vovofacil/widgets/big_button.dart';

Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
  Color confirmColor = AppColors.emergency,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) {
      return Dialog(
        insetPadding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 12),
              Text(body, style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 16),
              BigButton(
                label: confirmLabel,
                background: confirmColor,
                onPressed: () => Navigator.pop(context, true),
              ),
              const SizedBox(height: 12),
              BigButton(
                label: 'NÃO',
                filled: false,
                onPressed: () => Navigator.pop(context, false),
              ),
            ],
          ),
        ),
      );
    },
  );
  return result ?? false;
}
