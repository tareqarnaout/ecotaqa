import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ecotaqa/config/theme.dart';
import 'package:ecotaqa/l10n/app_localizations.dart';
import 'package:ecotaqa/providers/app_provider.dart';

class QuickStatsCard extends StatelessWidget {
  const QuickStatsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final stats = provider.storageService.getStatistics();

        return Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                icon: Icons.electric_bolt,
                iconColor: AppTheme.accentGold,
                label: l.avgUsage,
                value: '${(stats['avgConsumption'] as double).toStringAsFixed(0)} kWh',
                subtitle: l.perMonth,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                context,
                icon: Icons.payments,
                iconColor: AppTheme.primaryLight,
                label: l.avgCost,
                value: '${(stats['avgCost'] as double).toStringAsFixed(1)} JOD',
                subtitle: l.perMonth,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    required String subtitle,
  }) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppTheme.textMuted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppTheme.textMuted,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
