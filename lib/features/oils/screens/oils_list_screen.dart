import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:aroma_tracker/core/constants/app_colors.dart';
import 'package:aroma_tracker/core/constants/app_sizes.dart';
import 'package:aroma_tracker/core/router/app_router.dart';
import 'package:aroma_tracker/repositories/essential_oil_repository.dart';
import 'package:aroma_tracker/models/essential_oil.dart';

/// Oils List Screen - View all essential oils
class OilsListScreen extends ConsumerWidget {
  const OilsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // TODO: Replace with actual user ID from auth
    const userId = 'temp-user-id';

    final oilsAsync = ref.watch(userOilsProvider(userId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meine Öle'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              // TODO: Show filter dialog
            },
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // TODO: Show search
            },
          ),
        ],
      ),
      body: oilsAsync.when(
        data: (oils) {
          if (oils.isEmpty) {
            return _buildEmptyState(context);
          }
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(userOilsProvider(userId));
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(AppSizes.spaceMD),
              itemCount: oils.length,
              itemBuilder: (context, index) {
                final oil = oils[index];
                return _buildOilCard(context, oil);
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: AppColors.error,
              ),
              const SizedBox(height: AppSizes.spaceMD),
              Text('Fehler: $error'),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.addOil),
        icon: const Icon(Icons.add),
        label: const Text('Öl hinzufügen'),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.spaceLG),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.eco_outlined,
              size: 120,
              color: AppColors.mediumGray,
            ),
            const SizedBox(height: AppSizes.spaceLG),
            Text(
              'Keine Öle vorhanden',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSizes.spaceSM),
            Text(
              'Füge dein erstes ätherisches Öl hinzu,\num deine Sammlung zu starten',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
            const SizedBox(height: AppSizes.spaceLG),
            ElevatedButton.icon(
              onPressed: () => context.push(AppRoutes.addOil),
              icon: const Icon(Icons.add),
              label: const Text('Öl hinzufügen'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOilCard(BuildContext context, dynamic oil) {
    final status = _getOilStatus(oil);

    return Card(
      margin: const EdgeInsets.only(bottom: AppSizes.spaceMD),
      child: InkWell(
        onTap: () => context.go('/oils/${oil.id}'),
        borderRadius: BorderRadius.circular(AppSizes.radiusMD),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.spaceMD),
          child: Row(
            children: [
              // Oil image or placeholder
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(AppSizes.radiusSM),
                ),
                child: oil.photoUrl != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(AppSizes.radiusSM),
                        child: Image.network(
                          oil.photoUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stack) =>
                              const Icon(Icons.eco, color: AppColors.primary),
                        ),
                      )
                    : const Icon(Icons.eco, color: AppColors.primary),
              ),
              const SizedBox(width: AppSizes.spaceMD),

              // Oil info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      oil.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSizes.spaceXS),
                    Text(
                      oil.brand,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                    const SizedBox(height: AppSizes.spaceXS),
                    Row(
                      children: [
                        _buildCategoryChip(oil.category),
                        const SizedBox(width: AppSizes.spaceSM),
                        if (oil.sizeMl != null)
                          Text(
                            '${oil.sizeMl} ml',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              // Status indicator
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: status.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceXS),
                  Text(
                    status.label,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: status.color,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String category) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.spaceSM,
        vertical: AppSizes.spaceXS,
      ),
      decoration: BoxDecoration(
        color: AppColors.secondaryLight,
        borderRadius: BorderRadius.circular(AppSizes.radiusFull),
      ),
      child: Text(
        _formatCategory(category),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  String _formatCategory(String category) {
    switch (category) {
      case 'citrus':
        return 'Zitrus';
      case 'floral':
        return 'Blüten';
      case 'woody':
        return 'Holzig';
      case 'herbal':
        return 'Kräuter';
      case 'spicy':
        return 'Würzig';
      case 'earthy':
        return 'Erdig';
      case 'resinous':
        return 'Harzig';
      case 'minty':
        return 'Minzig';
      default:
        return category;
    }
  }

  ({Color color, String label}) _getOilStatus(dynamic oil) {
    // TODO: Calculate based on actual expiry date
    if (oil.status == OilStatus.expired.name) {
      return (color: AppColors.statusCritical, label: 'Abgelaufen');
    } else if (oil.status == OilStatus.open.name) {
      return (color: AppColors.statusWarning, label: 'Geöffnet');
    } else {
      return (color: AppColors.statusGood, label: 'Verschlossen');
    }
  }
}
