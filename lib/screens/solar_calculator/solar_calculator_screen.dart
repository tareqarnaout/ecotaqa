import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:ecotaqa/config/theme.dart';
import 'package:ecotaqa/l10n/app_localizations.dart';
import 'package:ecotaqa/providers/app_provider.dart';
import 'package:ecotaqa/models/solar_yield.dart';
import 'package:ecotaqa/config/constants.dart';
import 'dart:math';

class SolarCalculatorScreen extends StatefulWidget {
  const SolarCalculatorScreen({super.key});

  @override
  State<SolarCalculatorScreen> createState() => _SolarCalculatorScreenState();
}

class _SolarCalculatorScreenState extends State<SolarCalculatorScreen> {
  double _roofArea = 30;
  SolarYield? _yield;
  bool _isLoading = false;
  String? _error;

  double? _usedLat;
  double? _usedLon;
  int? _usedYear;

  @override
  void initState() {
    super.initState();
    _loadYield();
  }

  Future<void> _loadYield() async {
    final provider = context.read<AppProvider>();
    final lat = provider.homeProfile?.latitude;
    final lon = provider.homeProfile?.longitude;

    final now = DateTime.now();
    final year = now.year - 1;

    setState(() {
      _isLoading = true;
      _error = null;
      _usedLat = lat;
      _usedLon = lon;
      _usedYear = year;
    });

    try {
      final monthlySunshine = await provider.weatherService.getLastYearMonthlySunshineHours(
        latitude: lat,
        longitude: lon,
      );

      final hasAny = monthlySunshine.any((e) => e > 0.01);
      if (!hasAny) {
        throw Exception('Archive sunshine data returned 0 hours.');
      }

      final y = SolarYield.fromMonthlySunshineHours(
        areaSqm: _roofArea,
        monthlySunshineHours: monthlySunshine,
      );

      if (!mounted) return;
      setState(() {
        _yield = y;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _yield = null;
        _isLoading = false;
        _error = 'Could not load Open‑Meteo archive sunshine data. '
            'Check internet access, date/time on device, and that Open‑Meteo archive is reachable.\n\n'
            'Details: $e';
      });
    }
  }

  void _onAreaChanged(double v) {
    setState(() => _roofArea = v);
    // Recompute from same sunshine data if available; otherwise reload.
    if (_yield != null) {
      setState(() {
        _yield = SolarYield(
          areaSqm: _roofArea,
          annualKwhPerSqm: _yield!.annualKwhPerSqm,
          monthlyKwhPerSqm: _yield!.monthlyKwhPerSqm,
        );
      });
    } else {
      _loadYield();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        return CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 80,
              floating: false,
              pinned: true,
              backgroundColor: AppTheme.backgroundDark,
              title: Text(AppLocalizations.of(context)!.solarYield),
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Refresh',
                  onPressed: _isLoading ? null : _loadYield,
                ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildIntroCard(),
                  const SizedBox(height: 24),
                  _buildRoofSlider(),
                  const SizedBox(height: 24),

                  if (_isLoading) _buildLoadingCard(),
                  if (!_isLoading && _error != null) _buildErrorCard(),

                  if (!_isLoading && _yield != null) ...[
                    _buildYieldSummary(),
                    const SizedBox(height: 24),
                    _buildMonthlyChart(),
                    const SizedBox(height: 24),
                  ],

                  const SizedBox(height: 100),
                ]),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildIntroCard() {
    final l = AppLocalizations.of(context)!;
    final lat = _usedLat;
    final lon = _usedLon;
    final year = _usedYear;

    final locationLine = (lat != null && lon != null)
        ? l.locationLabel('${lat.toStringAsFixed(4)}, ${lon.toStringAsFixed(4)}')
        : l.locationDefault('${AppConstants.jordanLatitude.toStringAsFixed(4)}, ${AppConstants.jordanLongitude.toStringAsFixed(4)}');

    final yearLine = year != null ? l.archiveYear(year.toString()) : l.archiveYearLoading;

    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.sunny, color: AppTheme.accentGold),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l.solarIntroTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            l.solarIntroDesc,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondary, height: 1.35),
          ),
          const SizedBox(height: 8),
          Text(
            l.noCostsShown,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.textMuted),
          ),
          const SizedBox(height: 10),
          Text(
            locationLine,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.textMuted),
          ),
          const SizedBox(height: 2),
          Text(
            yearLine,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.textMuted),
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.1);
  }

  Widget _buildRoofSlider() {
    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  AppLocalizations.of(context)!.installedArea,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreen.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('${_roofArea.toStringAsFixed(0)} m²', style: const TextStyle(color: AppTheme.primaryLight)),
              )
            ],
          ),
          const SizedBox(height: 12),
          Slider(
            value: _roofArea,
            min: 1,
            max: 100,
            divisions: 99,
            onChanged: (v) => _onAreaChanged(v),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('1 m²', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.textMuted)),
              Text('100 m²', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.textMuted)),
            ],
          )
        ],
      ),
    ).animate().fadeIn(delay: 80.ms).slideY(begin: 0.1);
  }

  Widget _buildLoadingCard() {
    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          const CircularProgressIndicator(color: AppTheme.primaryLight),
          const SizedBox(width: 16),
          Expanded(child: Text(AppLocalizations.of(context)!.loadingSunshineData)),
        ],
      ),
    );
  }

  Widget _buildErrorCard() {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppTheme.error),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _error ?? AppLocalizations.of(context)!.couldNotLoadSolarYield,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondary),
            ),
          ),
          TextButton(onPressed: _loadYield, child: Text(AppLocalizations.of(context)!.retry)),
        ],
      ),
    );
  }

  Widget _buildYieldSummary() {
    final y = _yield!;
    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppLocalizations.of(context)!.estimatedElectricityGain, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _metric(
                  title: AppLocalizations.of(context)!.perSqmYear,
                  value: '${y.annualKwhPerSqm.toStringAsFixed(0)} kWh',
                  icon: Icons.grid_4x4,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _metric(
                  title: AppLocalizations.of(context)!.totalYear,
                  value: '${y.annualKwhTotal.toStringAsFixed(0)} kWh',
                  icon: Icons.bolt,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            AppLocalizations.of(context)!.basedOnSunshine,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.textMuted),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 120.ms).slideY(begin: 0.1);
  }

  Widget _metric({required String title, required String value, required IconData icon}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.backgroundSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppTheme.primaryLight, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.textMuted)),
                const SizedBox(height: 4),
                Text(value, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
          )
        ],
      ),
    );
  }

  double _chartInterval(List<double> values) {
    if (values.isEmpty) return 1;
    final maxValue = values.reduce(max);
    final target = (maxValue * 1.15) / 4;
    if (target <= 1) return 1;
    return target.ceilToDouble();
  }

  String _formatKwhCompact(double value) {
    if (value.abs() >= 1000) {
      final compact = value / 1000;
      final digits = compact >= 10 ? 0 : 1;
      return '${compact.toStringAsFixed(digits)}k';
    }
    return value.toStringAsFixed(0);
  }

  Widget _buildMonthlyChart() {
    final y = _yield!;
    final monthly = y.monthlyKwhTotal;
    final maxMonthly = monthly.isEmpty ? 0.0 : monthly.reduce(max);
    final chartMaxY = maxMonthly <= 0 ? 1.0 : maxMonthly * 1.15;
    final interval = _chartInterval(monthly);

    final spots = <FlSpot>[];
    for (var i = 0; i < 12; i++) {
      spots.add(FlSpot(i.toDouble(), monthly[i]));
    }

    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppLocalizations.of(context)!.monthlyGainTotal, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          SizedBox(
            height: 220,
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: chartMaxY,
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (spot) => AppTheme.backgroundCard,
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    getTooltipItems: (spots) => spots
                        .map(
                          (spot) => LineTooltipItem(
                            '${_formatKwhCompact(spot.y)} kWh',
                            const TextStyle(color: Colors.white, fontSize: 11),
                          ),
                        )
                        .toList(),
                  ),
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 44,
                      interval: interval,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          _formatKwhCompact(value),
                          style: const TextStyle(color: AppTheme.textMuted, fontSize: 10),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        const labels = ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];
                        final idx = value.toInt();
                        if (idx < 0 || idx > 11) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(labels[idx], style: const TextStyle(color: AppTheme.textMuted, fontSize: 10)),
                        );
                      },
                    ),
                  ),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    barWidth: 3,
                    color: AppTheme.accentGold,
                    belowBarData: BarAreaData(show: true, color: AppTheme.accentGold.withOpacity(0.10)),
                    dotData: const FlDotData(show: false),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context)!.solarTip,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.textMuted),
          )
        ],
      ),
    ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.1);
  }
}
