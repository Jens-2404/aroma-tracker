import 'package:flutter/material.dart';

/// Oil Details Screen - placeholder
class OilDetailsScreen extends StatelessWidget {
  const OilDetailsScreen({
    required this.oilId,
    super.key,
  });

  final String oilId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Öl Details'),
      ),
      body: Center(
        child: Text('Oil ID: $oilId\n\nDetails coming soon...'),
      ),
    );
  }
}
