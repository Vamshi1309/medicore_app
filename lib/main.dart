import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/core/providers/go_router_provider.dart';
import 'package:frontend/core/services/notifications/background_handler.dart';
import 'package:frontend/core/startup/app_initializer.dart';
import 'package:frontend/core/theme/app_theme.dart';
import 'package:frontend/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // Riverpod 3 retries failed providers automatically (up to 10 times with
  // growing delays), which kept screens spinning on errors like a 404. Fail
  // fast instead: screens show their error state with a "Try again" button.
  runApp(ProviderScope(retry: _noRetry, child: const MyApp()));
}

Duration? _noRetry(int retryCount, Object error) => null;

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);

    return AppInitializer(
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: "MediCore",
        theme: AppTheme.lightTheme,
        routerConfig: router,
      ),
    );
  }
}
