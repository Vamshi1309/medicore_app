import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:frontend/firebase_options.dart';

/// Runs in a separate isolate when a message arrives while the app is in the
/// background or terminated.
///
/// Messages with a `notification` block are shown by the OS automatically and
/// their taps arrive through `onMessageOpenedApp` / `getInitialMessage`, so
/// nothing has to be displayed here. Keep this handler light: Android kills
/// it after a few seconds.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}
