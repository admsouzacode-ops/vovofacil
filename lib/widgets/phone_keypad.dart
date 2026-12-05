import 'package:material_ui/material_ui.dart';
import 'package:vovofacil/logic/phones.dart';
import 'package:vovofacil/theme/app_theme.dart';

class PhoneKeypad extends StatelessWidget {
  const PhoneKeypad({super.key, required this.digits, required this.onChanged});

  final String digits;
  final ValueChanged<String> onChanged;

  static const int maxDigits = 13;

  @override
  Widget build(BuildContext context) {
    final shown = digits.isEmpty
        ? 'Toque nos números'
        : PhoneNumbers.format(digits);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          label: digits.isEmpty ? 'Telefone vazio' : 'Telefone $shown',
          child: ExcludeSemantics(
            child: Container(
              constraints: const BoxConstraints(minHeight: 80),
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.ink, width: 2),
              ),
              child: Text(
                shown,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
          ['', '0', 'apagar'],
        ])
          Row(
            children: [
              for (final key in row)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: key.isEmpty ? const SizedBox(height: 80) : _key(key),
                  ),
                ),
            ],
          ),
      ],
    );
  }

  Widget _key(String key) {
    final isDelete = key == 'apagar';
    return Semantics(
      button: true,
      label: isDelete ? 'Apagar último número' : 'Número $key',
      child: ExcludeSemantics(
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: isDelete ? AppColors.ink : AppColors.card,
            foregroundColor: isDelete ? Colors.white : AppColors.ink,
            elevation: 0,
            minimumSize: const Size(0, 80),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: AppColors.ink, width: 2),
            ),
            textStyle: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
          onPressed: () {
            FocusManager.instance.primaryFocus?.unfocus();
            if (isDelete) {
              if (digits.isEmpty) return;
              onChanged(digits.substring(0, digits.length - 1));
              return;
            }
            if (digits.length >= maxDigits) return;
            onChanged('$digits$key');
          },
          child: Text(isDelete ? 'APAGAR' : key),
        ),
      ),
    );
  }
}
