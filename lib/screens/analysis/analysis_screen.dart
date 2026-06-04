import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:ecotaqa/config/theme.dart';
import 'package:ecotaqa/config/constants.dart';
import 'package:ecotaqa/l10n/app_localizations.dart';
import 'package:ecotaqa/providers/app_provider.dart';
import 'package:ecotaqa/services/appliance_insights_service.dart';

class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({super.key});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  Map<String, dynamic>? _analysis;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAnalysis();
  }

  Future<void> _loadAnalysis() async {
    final provider = context.read<AppProvider>();
    if (provider.bills.isEmpty) return;
    
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final analysis = await provider.analyzeEnergyPatterns();
      setState(() {
        _analysis = analysis;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        if (provider.bills.isEmpty) {
          return _buildEmptyState();
        }

        return CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 80,
              floating: false,
              pinned: true,
              backgroundColor: AppTheme.backgroundDark,
              title: Text(AppLocalizations.of(context)!.energyAnalysis),
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: _loadAnalysis,
                ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Efficiency Score
                  _buildEfficiencyCard(provider),
                  const SizedBox(height: 20),
                  
                  // Consumption Chart
                  _buildConsumptionChart(provider),
                  const SizedBox(height: 20),
                  
                  // Peer Comparison
                  _buildPeerComparison(provider),
                  const SizedBox(height: 20),
                  
                  // Appliance Insights
                  _buildApplianceInsights(provider),
                  const SizedBox(height: 20),

                  // AI Insights
                  if (_isLoading)
                    _buildLoadingInsights()
                  else if (_analysis != null)
                    _buildAIInsights()
                  else if (_error != null)
                    _buildErrorCard(),
                  
                  const SizedBox(height: 100),
                ]),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.analytics,
                size: 64,
                color: AppTheme.primaryLight,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              AppLocalizations.of(context)!.noDataYet,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Text(
              AppLocalizations.of(context)!.addOneBillToSeeAnalysis,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEfficiencyCard(AppProvider provider) {
    final avgBill = provider.avgMonthlyCost;
    final neighborhoodAvg = AppConstants.neighborhoodAverages[
      provider.homeProfile?.neighborhood ?? 'Default'
    ] ?? 35.0;
    
    final efficiencyPercent = avgBill > 0 
        ? ((1 - (avgBill - neighborhoodAvg).abs() / neighborhoodAvg) * 100).clamp(0, 100)
        : 50.0;
    
    String grade;
    Color gradeColor;
    if (efficiencyPercent >= 80) {
      grade = 'A';
      gradeColor = AppTheme.success;
    } else if (efficiencyPercent >= 60) {
      grade = 'B';
      gradeColor = AppTheme.primaryLight;
    } else if (efficiencyPercent >= 40) {
      grade = 'C';
      gradeColor = AppTheme.warning;
    } else {
      grade = 'D';
      gradeColor = AppTheme.error;
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            gradeColor.withOpacity(0.2),
            gradeColor.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        border: Border.all(color: gradeColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: gradeColor.withOpacity(0.2),
              border: Border.all(color: gradeColor, width: 3),
            ),
            child: Center(
              child: Text(
                grade,
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: gradeColor,
                ),
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.efficiencyScore,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppLocalizations.of(context)!.percentEfficient(efficiencyPercent.toStringAsFixed(0)),
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: gradeColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  avgBill < neighborhoodAvg
                      ? AppLocalizations.of(context)!.betterThanArea(provider.homeProfile?.neighborhood ?? 'average')
                      : AppLocalizations.of(context)!.roomForImprovement,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.1);
  }

  Widget _buildConsumptionChart(AppProvider provider) {
    final bills = provider.bills.take(6).toList().reversed.toList();
    
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)!.consumptionTrend,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: bills.isEmpty
                ? Center(child: Text(AppLocalizations.of(context)!.noData))
                : BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: bills.map((b) => b.consumptionKWh).reduce((a, b) => a > b ? a : b) * 1.2,
                      barTouchData: BarTouchData(
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipColor: (_) => AppTheme.backgroundCard,
                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                            return BarTooltipItem(
                              '${rod.toY.toStringAsFixed(0)} kWh',
                              const TextStyle(color: Colors.white),
                            );
                          },
                        ),
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              if (value.toInt() < bills.length) {
                                final bill = bills[value.toInt()];
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    DateFormat('MMM').format(bill.billingPeriodEnd),
                                    style: const TextStyle(
                                      color: AppTheme.textMuted,
                                      fontSize: 10,
                                    ),
                                  ),
                                );
                              }
                              return const Text('');
                            },
                          ),
                        ),
                        leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: 100,
                        getDrawingHorizontalLine: (value) {
                          return FlLine(
                            color: Colors.white.withOpacity(0.05),
                            strokeWidth: 1,
                          );
                        },
                      ),
                      borderData: FlBorderData(show: false),
                      barGroups: bills.asMap().entries.map((entry) {
                        return BarChartGroupData(
                          x: entry.key,
                          barRods: [
                            BarChartRodData(
                              toY: entry.value.consumptionKWh,
                              gradient: AppTheme.primaryGradient,
                              width: 24,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(6),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1);
  }

  Widget _buildPeerComparison(AppProvider provider) {
    final yourCost = provider.avgMonthlyCost;
    final neighborhood = provider.homeProfile?.neighborhood ?? 'Default';
    final neighborhoodAvg = AppConstants.neighborhoodAverages[neighborhood] ?? 35.0;
    final efficientAvg = AppConstants.neighborhoodAverages['Default']! * 0.7;
    
    final maxValue = [yourCost, neighborhoodAvg, efficientAvg].reduce((a, b) => a > b ? a : b) * 1.2;

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.people, color: AppTheme.primaryLight),
              const SizedBox(width: 12),
              Text(
                AppLocalizations.of(context)!.peerComparison,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildComparisonBar(AppLocalizations.of(context)!.yourHome, yourCost, maxValue, AppTheme.accentGold),
          const SizedBox(height: 16),
          _buildComparisonBar(AppLocalizations.of(context)!.neighborhoodAvg(neighborhood), neighborhoodAvg, maxValue, AppTheme.primaryLight),
          const SizedBox(height: 16),
          _buildComparisonBar(AppLocalizations.of(context)!.efficientHome, efficientAvg, maxValue, AppTheme.success),

          const SizedBox(height: 20),
          
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: yourCost <= neighborhoodAvg 
                  ? AppTheme.success.withOpacity(0.1)
                  : AppTheme.warning.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  yourCost <= neighborhoodAvg ? Icons.thumb_up : Icons.trending_up,
                  color: yourCost <= neighborhoodAvg ? AppTheme.success : AppTheme.warning,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    yourCost <= neighborhoodAvg
                        ? AppLocalizations.of(context)!.belowAverage((neighborhoodAvg - yourCost).toStringAsFixed(0))
                        : AppLocalizations.of(context)!.couldSave((yourCost - efficientAvg).toStringAsFixed(0)),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1);
  }

  Widget _buildComparisonBar(String label, double value, double maxValue, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppTheme.textSecondary),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${value.toStringAsFixed(0)} JOD',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: value / maxValue,
            backgroundColor: Colors.white.withOpacity(0.1),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 8,
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingInsights() {
    return GlassCard(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          const CircularProgressIndicator(color: AppTheme.primaryLight),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.aiAnalyzing,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildAIInsights() {
    final insights = _analysis!;
    final recommendations = insights['recommendations'] as List? ?? [];
    final phantomWarnings = insights['phantomLoadWarnings'] as List? ?? [];
    final summary = insights['summary'] as String? ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: AppTheme.goldGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.auto_awesome, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            Text(
              AppLocalizations.of(context)!.aiInsights,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        
        if (summary.isNotEmpty)
          GlassCard(
            padding: const EdgeInsets.all(16),
            child: Text(
              summary,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                height: 1.6,
              ),
            ),
          ),
        
        if (phantomWarnings.isNotEmpty) ...[
          const SizedBox(height: 16),
          ...phantomWarnings.map((warning) => Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.warning.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.warning.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.warning_amber, color: AppTheme.warning, size: 20),
                const SizedBox(width: 12),
                Expanded(child: Text(warning.toString())),
              ],
            ),
          )),
        ],
        
        if (recommendations.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.recommendations,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 12),
          ...recommendations.take(3).map((rec) {
            final r = rec as Map<String, dynamic>;
            return GlassCard(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getPriorityColor(r['priority']).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          (r['priority'] as String?)?.toUpperCase() ?? 'TIP',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: _getPriorityColor(r['priority']),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Save ~${r['estimatedMonthlySaving'] ?? 0} JOD/mo',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: const TextStyle(
                            color: AppTheme.success,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    r['title'] ?? '',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    r['description'] ?? '',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ],
    ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1);
  }

  Color _getPriorityColor(String? priority) {
    switch (priority?.toLowerCase()) {
      case 'high':
        return AppTheme.error;
      case 'medium':
        return AppTheme.warning;
      default:
        return AppTheme.info;
    }
  }

  Widget _buildErrorCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.error.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppTheme.error),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _error ?? AppLocalizations.of(context)!.couldNotLoadAnalysis,
              style: const TextStyle(color: AppTheme.textSecondary),
            ),
          ),
          TextButton(
            onPressed: _loadAnalysis,
            child: Text(AppLocalizations.of(context)!.retry),
          ),
        ],
      ),
    );
  }

  Widget _buildApplianceInsights(AppProvider provider) {
    final appliances = provider.homeProfile?.appliances ?? const [];
    if (appliances.isEmpty) {
      return GlassCard(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            const Icon(Icons.devices_other_outlined, color: AppTheme.textMuted),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                AppLocalizations.of(context)!.addAppliancesHint,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
              ),
            ),
          ],
        ),
      );
    }

    // Use most recent bill cost/kWh if possible; fallback to tariff constant.
    final recent = provider.bills.isNotEmpty ? provider.bills.first : null;
    final avgCostPerKwh = (recent != null && recent.costPerKWh > 0)
        ? recent.costPerKWh
        : AppConstants.electricityTariffJOD;

    final service = ApplianceInsightsService();
    final insights = service.buildInsights(
      appliances: appliances,
      bills: provider.bills,
      averageCostPerKwhJod: avgCostPerKwh,
    );

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.devices_other_outlined, color: AppTheme.primaryLight),
              const SizedBox(width: 12),
              Text(
                AppLocalizations.of(context)!.applianceInsights,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...insights.map((i) {
            final a = i.appliance;
            final installed = a.installedAt != null
                ? DateFormat('MMM d, yyyy').format(a.installedAt!)
                : null;

            final estCost = i.estimatedMonthlyCostJod;
            final estKwh = i.estimatedMonthlyKwh;

            final deltaKwh = i.deltaKwhSinceInstall;
            final deltaCost = i.deltaCostJodSinceInstall;

            String line1 = a.name;
            if (installed != null) line1 += ' • Installed $installed';

            final lines = <String>[];
            if (estKwh != null && estCost != null) {
              lines.add(
                  'Estimated: ${estKwh.toStringAsFixed(0)} kWh/month (~${estCost.toStringAsFixed(2)} JOD)');
            } else {
              lines.add('Add wattage + hours/day to estimate monthly cost.');
            }

            if (a.installedAt == null) {
              lines.add('Add installed date to estimate impact since installation.');
            } else if (!i.hasEnoughData) {
              lines.add('Need bills before and after install date to estimate impact.');
            } else if (deltaKwh != null && deltaCost != null) {
              final sign = deltaKwh >= 0 ? '+' : '';
              lines.add(
                  'Change since install: $sign${deltaKwh.toStringAsFixed(0)} kWh/month ($sign${deltaCost.toStringAsFixed(2)} JOD)');
            }

            return Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.backgroundSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withOpacity(0.06)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      line1,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 6),
                    ...lines.map(
                      (t) => Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          t,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppTheme.textSecondary,
                                height: 1.35,
                              ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 12),
          Text(
            'Estimates use your latest bill cost/kWh when available (otherwise ${AppConstants.electricityTariffJOD} JOD/kWh).',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textMuted,
                ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 250.ms).slideY(begin: 0.1);
  }
}
