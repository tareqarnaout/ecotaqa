import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:ecotaqa/config/theme.dart';
import 'package:ecotaqa/config/constants.dart';
import 'package:ecotaqa/l10n/app_localizations.dart';
import 'package:ecotaqa/providers/app_provider.dart';

class OptimizationScreen extends StatefulWidget {
  const OptimizationScreen({super.key});

  @override
  State<OptimizationScreen> createState() => _OptimizationScreenState();
}

class _OptimizationScreenState extends State<OptimizationScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AppProvider>().loadAiOptimizationTips();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        // If provider just finished initializing and tips are still empty,
        // trigger a load. This covers the case where initState's callback
        // ran before provider.initialize() completed.
        if (provider.isInitialized &&
            !provider.isOptimizationLoading &&
            provider.aiOptimizationTips.isEmpty &&
            provider.aiOptimizationError == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            provider.loadAiOptimizationTips();
          });
        }
        return CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 80,
              floating: false,
              pinned: true,
              backgroundColor: AppTheme.backgroundDark,
              title: Text(AppLocalizations.of(context)!.navOptimize),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Only: Personalized Tips (Gemini)
                  _buildAiTipsSection(context, provider),
                  const SizedBox(height: 24),

                  // Smart Alerts Section
                  _buildSmartAlertsSection(context, provider),

                  const SizedBox(height: 100),
                ]),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAiTipsSection(BuildContext context, AppProvider provider) {
    final l = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l.personalizedTips,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            IconButton(
              tooltip: l.refresh,
              onPressed: () => provider.loadAiOptimizationTips(force: true),
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          l.basedOnBillsAppliances,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondary,
              ),
        ),
        const SizedBox(height: 16),
        if (provider.isOptimizationLoading)
          GlassCard(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const CircularProgressIndicator(color: AppTheme.primaryLight),
                const SizedBox(width: 16),
                Expanded(child: Text(l.generatingTips)),
              ],
            ),
          )
        else if (provider.aiOptimizationError != null)
          GlassCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.error_outline, color: AppTheme.error),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    provider.aiOptimizationError!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ),
                ),
              ],
            ),
          )
        else if (provider.aiOptimizationTips.isEmpty)
          GlassCard(
            padding: const EdgeInsets.all(16),
            child: Text(
              l.noTipsYet,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
            ),
          )
        else
          ...provider.aiOptimizationTips.take(6).map(
                (t) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GlassCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: _priorityColor((t['priority'] ?? 'low').toString())
                                    .withOpacity(0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                (t['priority'] ?? 'low').toString().toUpperCase(),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: _priorityColor((t['priority'] ?? 'low').toString()),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (t['estimatedMonthlySaving'] != null)
                              Text(
                                l.saveApprox(t['estimatedMonthlySaving'].toString()),
                                style: const TextStyle(
                                  color: AppTheme.success,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          (t['title'] ?? '').toString(),
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          (t['description'] ?? '').toString(),
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppTheme.textSecondary,
                              ),
                        ),
                        if ((t['relatedAppliance'] ?? '').toString().isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            l.related((t['relatedAppliance']).toString()),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppTheme.textMuted,
                                ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
      ],
    );
  }

  Color _priorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return AppTheme.error;
      case 'medium':
        return AppTheme.warning;
      default:
        return AppTheme.primaryLight;
    }
  }

  Widget _buildSmartAlertsSection(BuildContext context, AppProvider provider) {
    final l = AppLocalizations.of(context)!;
    final weather = provider.currentWeather;
    final forecast = weather?['forecast'] as List?;
    
    if (forecast == null || forecast.isEmpty) {
      return const SizedBox.shrink();
    }

    final alerts = <Map<String, dynamic>>[];
    
    // Check for high UV days
    for (final day in forecast.take(3)) {
      final uvIndex = (day['uvIndex'] as num?)?.toDouble() ?? 0;
      if (uvIndex >= 7) {
        alerts.add({
          'icon': Icons.wb_sunny,
          'color': AppTheme.accentGold,
          'title': l.highUvAlert,
          'message': l.highUvMessage(uvIndex.toInt().toString()),
          'date': day['date'],
        });
      }
    }
    
    // Check for cold days
    for (final day in forecast.take(3)) {
      final tempMin = (day['tempMin'] as num?)?.toDouble() ?? 15;
      if (tempMin < 10) {
        alerts.add({
          'icon': Icons.ac_unit,
          'color': AppTheme.info,
          'title': l.coldWeatherAlert,
          'message': l.coldWeatherMessage(tempMin.toInt().toString()),
          'date': day['date'],
        });
      }
    }

    if (alerts.isEmpty) {
      alerts.add({
        'icon': Icons.check_circle,
        'color': AppTheme.success,
        'title': l.weatherOptimal,
        'message': l.weatherOptimalMessage,
        'date': null,
      });
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.notifications_active, color: AppTheme.primaryLight),
            const SizedBox(width: 12),
            Text(
              l.smartAlerts,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...alerts.map((alert) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: (alert['color'] as Color).withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            border: Border.all(
              color: (alert['color'] as Color).withOpacity(0.3),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: (alert['color'] as Color).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  alert['icon'] as IconData,
                  color: alert['color'] as Color,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alert['title'] as String,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      alert['message'] as String,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        )),
      ],
    );
  }
}
