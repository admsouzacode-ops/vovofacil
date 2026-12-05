import 'package:material_ui/material_ui.dart';
import 'package:vovofacil/theme/app_theme.dart';

class BigTextField extends StatelessWidget {
  const BigTextField({
    super.key,
    required this.label,
    required this.controller,
    this.textCapitalization = TextCapitalization.words,
  });

  final String label;
  final TextEditingController controller;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleLarge;
    return TextField(
      controller: controller,
      style: style,
      textCapitalization: textCapitalization,
      textInputAction: TextInputAction.done,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: Theme.of(context).textTheme.bodyLarge,
        filled: true,
        fillColor: AppColors.card,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 22,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.ink, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.medicine, width: 3),
        ),
      ),
    );
  }
}
