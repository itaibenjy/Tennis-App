import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tennis_score_app/core/di/providers.dart';
import 'package:tennis_score_app/core/di/router.dart';
import 'package:tennis_score_app/core/utils/app_theme.dart';

class TennisApp extends ConsumerStatefulWidget {
  const TennisApp({super.key});

  @override
  ConsumerState<TennisApp> createState() => _TennisAppState();
}

class _TennisAppState extends ConsumerState<TennisApp> {
  @override
  void initState() {
    super.initState();
    // Initialise notifications after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(notificationServiceProvider).initialise();
    });
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Tennis Live',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      routerConfig: router,
    );
  }
}
