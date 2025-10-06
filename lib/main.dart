import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aroma_tracker/core/theme/app_theme.dart';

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
    return MaterialApp(
      title: 'Aroma Tracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const PlaceholderHome(),
    );
  }
}

/// Temporary placeholder home screen
class PlaceholderHome extends StatelessWidget {
  const PlaceholderHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Aroma Tracker'),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.eco, size: 64),
            SizedBox(height: 16),
            Text(
              'Aroma Tracker',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('Ätherische Öle Verwaltung'),
          ],
        ),
      ),
    );
  }
}
