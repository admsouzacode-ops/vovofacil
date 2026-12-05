import 'package:material_ui/material_ui.dart';
import 'package:vovofacil/theme/app_theme.dart';
import 'package:vovofacil/widgets/app_scope.dart';

class BigButton extends StatelessWidget {
  const BigButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.background = AppColors.ink,
    this.foreground = Colors.white,
    this.semanticsLabel,
    this.subtitle,
    this.minHeight = 88,
    this.speak = true,
    this.filled = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color background;
  final Color foreground;
  final String? semanticsLabel;
  final String? subtitle;
  final double minHeight;
  final bool speak;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fg = filled ? foreground : AppColors.ink;
    final bg = filled ? background : AppColors.card;
    final titleStyle = theme.textTheme.titleLarge?.copyWith(
      color: fg,
      fontWeight: FontWeight.w800,
    );
    final subtitleStyle = theme.textTheme.bodyLarge?.copyWith(
      color: fg,
      fontWeight: FontWeight.w500,
    );

    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: semanticsLabel ?? label,
      child: ExcludeSemantics(
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: bg,
              foregroundColor: fg,
              disabledBackgroundColor: bg.withValues(alpha: 0.5),
              disabledForegroundColor: fg,
              minimumSize: Size.fromHeight(minHeight),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              elevation: 0,
              side: filled
                  ? BorderSide.none
                  : const BorderSide(color: AppColors.ink, width: 3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              textStyle: titleStyle,
            ),
            onPressed: onPressed == null
                ? null
                : () {
                    if (speak) {
                      AppScope.of(context).speakIfEnabled(label);
                    }
                    onPressed!();
                  },
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 40, color: fg),
                  const SizedBox(width: 14),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(label, style: titleStyle),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(subtitle!, style: subtitleStyle),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
