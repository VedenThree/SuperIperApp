import 'package:superiper_app/widgets/settings/utils/keep_screen_on.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

Future<void> keepScreenOnIfEnabled() async {
  if (!keepScreenOn.value) return;
  try {
    await WakelockPlus.enable();
  } catch (_) {}
}

Future<void> releaseScreen() async {
  try {
    await WakelockPlus.disable();
  } catch (_) {}
}
