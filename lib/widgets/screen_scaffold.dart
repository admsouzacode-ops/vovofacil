import 'package:material_ui/material_ui.dart';
import 'package:vovofacil/widgets/app_scope.dart';
import 'package:vovofacil/widgets/big_button.dart';

class ScreenScaffold extends StatefulWidget {
  const ScreenScaffold({
    super.key,
    required this.title,
    required this.summary,
    required this.children,
    this.announce = false,
  });

  final String title;
  final String summary;
  final List<Widget> children;
  final bool announce;

  @override
  State<ScreenScaffold> createState() => _ScreenScaffoldState();
}

class _ScreenScaffoldState extends State<ScreenScaffold> {
  @override
  void initState() {
    super.initState();
    if (!widget.announce) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      AppScope.of(context).speakIfEnabled(widget.summary);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            ...widget.children,
            const SizedBox(height: 12),
            BigButton(
              label: 'OUVIR',
              semanticsLabel: 'Ouvir esta tela. ${widget.summary}',
              icon: Icons.volume_up,
              filled: false,
              speak: false,
              onPressed: () {
                AppScope.of(context).speaker.speak(widget.summary);
              },
            ),
          ],
        ),
      ),
    );
  }
}
