import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:aroma_tracker/core/constants/app_colors.dart';
import 'package:aroma_tracker/core/constants/app_sizes.dart';
import 'package:aroma_tracker/core/router/app_router.dart';
import 'package:aroma_tracker/repositories/essential_oil_repository.dart';
import 'package:aroma_tracker/models/essential_oil.dart';

/// Dashboard Screen - Home view with overview
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // TODO: Replace with actual user ID from auth
    const userId = 'temp-user-id';

    final oilsAsync = ref.watch(userOilsProvider(userId));
    final expiringOilsAsync = ref.watch(expiringOilsProvider(userId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Aroma Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              // TODO: Show notifications
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(userOilsProvider(userId));
          ref.invalidate(expiringOilsProvider(userId));
        },
        child: ListView(
          padding: const EdgeInsets.all(AppSizes.spaceMD),
          children: [
            // Welcome section
            _buildWelcomeSection(context),
            const SizedBox(height: AppSizes.spaceLG),

            // Stats cards
            oilsAsync.when(
              data: (oils) => _buildStatsCards(context, oils),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Text('Error: $error'),
            ),
            const SizedBox(height: AppSizes.spaceLG),

            // Expiring oils section
            expiringOilsAsync.when(
              data: (oils) => _buildExpiringOilsSection(context, oils),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Text('Error: $error'),
            ),
            const SizedBox(height: AppSizes.spaceLG),

            // Quick actions
            _buildQuickActions(context),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Willkommen zurück!',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: AppSizes.spaceXS),
        Text(
          'Hier ist deine Übersicht',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppColors.textSecondary,
              ),
        ),
      ],
    );
  }

  Widget _buildStatsCards(BuildContext context, List<dynamic> oils) {
    final totalOils = oils.length;
    final openOils =
        oils.where((oil) => oil.status == OilStatus.open.name).length;
    final expiredOils =
        oils.where((oil) => oil.status == OilStatus.expired.name).length;

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            context,
            'Gesamt',
            totalOils.toString(),
            Icons.eco,
            AppColors.primary,
          ),
        ),
        const SizedBox(width: AppSizes.spaceSM),
        Expanded(
          child: _buildStatCard(
            context,
            'Geöffnet',
            openOils.toString(),
            Icons.check_circle_outline,
            AppColors.statusGood,
          ),
        ),
        const SizedBox(width: AppSizes.spaceSM),
        Expanded(
          child: _buildStatCard(
            context,
            'Abgelaufen',
            expiredOils.toString(),
            Icons.warning_outlined,
            AppColors.statusCritical,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.spaceMD),
        child: Column(
          children: [
            Icon(icon, color: color, size: AppSizes.iconLG),
            const SizedBox(height: AppSizes.spaceSM),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: AppSizes.spaceXS),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpiringOilsSection(BuildContext context, List<dynamic> oils) {
    // Filter oils that are expiring soon or expired
    final expiringOils = oils.take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Ablaufende Öle',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            TextButton(
              onPressed: () => context.go(AppRoutes.oils),
              child: const Text('Alle anzeigen'),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.spaceSM),
        if (expiringOils.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.spaceLG),
              child: Center(
                child: Text(
                  'Keine ablaufenden Öle',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
              ),
            ),
          )
        else
          ...expiringOils.map((oil) => _buildExpiringOilCard(context, oil)),
      ],
    );
  }

  Widget _buildExpiringOilCard(BuildContext context, dynamic oil) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSizes.spaceSM),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.primaryLight,
          child: const Icon(Icons.eco, color: AppColors.primary),
        ),
        title: Text(oil.name),
        subtitle: Text(oil.brand),
        trailing: Chip(
          label: const Text('Bald ablaufend'),
          backgroundColor: AppColors.statusWarning.withOpacity(0.2),
          labelStyle: const TextStyle(
            color: AppColors.statusWarning,
            fontSize: 12,
          ),
        ),
        onTap: () => context.go('/oils/${oil.id}'),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Schnellzugriff',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: AppSizes.spaceSM),
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                context,
                'Öl hinzufügen',
                Icons.add_circle_outline,
                AppColors.primary,
                () => context.push(AppRoutes.addOil),
              ),
            ),
            const SizedBox(width: AppSizes.spaceSM),
            Expanded(
              child: _buildActionCard(
                context,
                'Mischung erstellen',
                Icons.science_outlined,
                AppColors.accent,
                () => context.go(AppRoutes.blends),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusMD),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.spaceLG),
          child: Column(
            children: [
              Icon(icon, color: color, size: AppSizes.iconXL),
              const SizedBox(height: AppSizes.spaceSM),
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
