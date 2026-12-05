import 'package:material_ui/material_ui.dart';
import 'package:vovofacil/app_config.dart';
import 'package:vovofacil/screens/home_screen.dart';
import 'package:vovofacil/screens/setup_screen.dart';
import 'package:vovofacil/state/app_controller.dart';
import 'package:vovofacil/theme/app_theme.dart';
import 'package:vovofacil/widgets/app_scope.dart';

class VovoApp extends StatefulWidget {
  const VovoApp({
    super.key,
    required this.controller,
    this.textScaler,
    this.home,
  });

  final AppController controller;

  /// Test hook. Production leaves this null so the system font scale applies.
  final TextScaler? textScaler;

  /// Test hook. Production leaves this null and picks setup or home.
  final Widget? home;

  @override
  State<VovoApp> createState() => _VovoAppState();
}

class _VovoAppState extends State<VovoApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.controller.reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: widget.controller,
      child: MaterialApp(
        title: AppConfig.appName,
        debugShowCheckedModeBanner: false,
        locale: const Locale('pt', 'BR'),
        supportedLocales: const [Locale('pt', 'BR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: AppTheme.forSize(TextSize.grande),
        builder: (context, child) {
          final media = MediaQuery.of(context);
          final scaled = widget.textScaler == null
              ? media
              : media.copyWith(textScaler: widget.textScaler);
          return AnimatedBuilder(
            animation: widget.controller,
            builder: (context, _) {
              return MediaQuery(
                data: scaled,
                child: Theme(
                  data: AppTheme.forSize(widget.controller.state.textSize),
                  child: child ?? const SizedBox.shrink(),
                ),
              );
            },
          );
        },
        home:
            widget.home ??
            (widget.controller.state.setupComplete
                ? const HomeScreen()
                : const SetupScreen()),
      ),
    );
  }
}
