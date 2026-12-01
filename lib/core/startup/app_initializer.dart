import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/core/providers/go_router_provider.dart';
import 'package:frontend/core/services/notifications/notification_payload.dart';
import 'package:frontend/core/services/notifications/notification_providers.dart';
import 'package:frontend/core/services/notifications/notification_routes.dart';
import 'package:frontend/features/auth/presentation/providers/auth_provider.dart';
import 'package:frontend/features/auth/presentation/providers/auth_state.dart';

class AppInitializer extends ConsumerStatefulWidget {
  final Widget child;

  const AppInitializer({super.key, required this.child});

  @override
  ConsumerState<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends ConsumerState<AppInitializer> {
  StreamSubscription<NotificationPayload>? _tapSubscription;

  /// Tap waiting for the session to be ready (cold start, or before login).
  NotificationPayload? _pendingTap;

  @override
  void initState() {
    super.initState();

    final notifications = ref.read(notificationServiceProvider);

    // Subscribe before init() so a launch tap is not missed.
    _tapSubscription = notifications.taps.listen((payload) {
      _pendingTap = payload;
      _openPendingTap();
    });
    unawaited(notifications.init());

    ref.listenManual<AuthState>(authProvider, _onAuthChanged);

    Future.microtask(() {
      ref.read(authProvider.notifier).checkAuthentication();
    });
  }

  void _onAuthChanged(AuthState? previous, AuthState next) {
    final wasAuthenticated = previous?.isAuthenticated ?? false;
    final notifications = ref.read(notificationServiceProvider);

    if (next.isAuthenticated && !wasAuthenticated) {
      unawaited(notifications.activate());
    } else if (!next.isAuthenticated && wasAuthenticated) {
      // Covers session expiry; explicit logout already did this.
      unawaited(notifications.deactivate());
      _pendingTap = null;
    }

    _openPendingTap();
  }

  void _openPendingTap() {
    final payload = _pendingTap;
    final auth = ref.read(authProvider);
    final role = auth.user?.role;
    if (payload == null ||
        !auth.isInitialized ||
        !auth.isAuthenticated ||
        role == null) {
      return;
    }

    _pendingTap = null;
    final route = notificationRoute(payload, role);
    if (route == null) return;

    // After the frame, so it runs after the router's own auth redirects.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(goRouterProvider).go(route);
    });
  }

  @override
  void dispose() {
    _tapSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
