import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import '../shared/router/app_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ChameloApp extends ConsumerWidget {
  const ChameloApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Chamelo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: router,
    );
  }
}
