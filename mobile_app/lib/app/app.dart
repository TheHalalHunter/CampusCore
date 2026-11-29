import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/api_client.dart';
import '../core/services/fcm_service.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class CampusCoreApp extends ConsumerStatefulWidget {
  const CampusCoreApp({super.key});

  @override
  ConsumerState<CampusCoreApp> createState() => _CampusCoreAppState();
}

class _CampusCoreAppState extends ConsumerState<CampusCoreApp> {
  StreamSubscription<User?>? _authSub;
  bool _fcmInitialized = false;

  @override
  void initState() {
    super.initState();

    // Initialize FCM on the first authenticated emission — this fires both
    // for returning users whose Firebase session is restored at cold start
    // and for fresh sign-ins.  Fire-and-forget so a push-setup failure
    // can never surface as a login/startup error.
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null && !_fcmInitialized) {
        _fcmInitialized = true;
        FcmService.init(
          api: () => ref.read(apiClientProvider),
          router: () => ref.read(appRouterProvider),
        ).ignore();
      }
    });
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'CampusCore',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.light(),
      themeMode: ThemeMode.light,
      routerConfig: router,
    );
  }
}
