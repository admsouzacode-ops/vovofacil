import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vovofacil/app.dart';
import 'package:vovofacil/data/prefs_repository.dart';
import 'package:vovofacil/services/local_notification_scheduler.dart';
import 'package:vovofacil/services/tts_speaker.dart';
import 'package:vovofacil/services/url_external_actions.dart';
import 'package:vovofacil/state/app_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final scheduler = LocalNotificationScheduler();
  final speaker = TtsSpeaker();
  await speaker.init();
  final controller = AppController(
    repository: PrefsRepository(prefs),
    actions: UrlExternalActions(),
    scheduler: scheduler,
    speaker: speaker,
  );
  await controller.load();
  scheduler.onResponse = (actionId, payload) {
    controller.handleNotification(actionId: actionId, payload: payload);
  };
  await scheduler.init();
  if (controller.state.setupComplete) {
    await scheduler.sync(controller.state.medicines);
  }
  runApp(VovoApp(controller: controller));
}
