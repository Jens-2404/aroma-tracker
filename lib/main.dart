import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aroma_tracker/core/theme/app_theme.dart';
import 'package:aroma_tracker/core/router/app_router.dart';

void main() {
  runApp(
    const ProviderScope(
      child: AromaTrackerApp(),
    ),
  );
}

class AromaTrackerApp extends StatelessWidget {
  const AromaTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Aroma Tracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: appRouter,
    );
  }
}
