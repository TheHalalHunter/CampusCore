import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';
import '../presentation/widgets/install_prompt_banner.dart';

class CampusCoreWebApp extends ConsumerWidget {
  const CampusCoreWebApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return InstallPromptBanner(
      child: MaterialApp.router(
        title: 'CampusCore',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        routerConfig: router,
      ),
    );
  }
}
