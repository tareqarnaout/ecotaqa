import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ecotaqa/config/theme.dart';
import 'package:ecotaqa/l10n/app_localizations.dart';
import 'package:ecotaqa/providers/app_provider.dart';

class SmartTipCard extends StatefulWidget {
  const SmartTipCard({super.key});

  @override
  State<SmartTipCard> createState() => _SmartTipCardState();
}

class _SmartTipCardState extends State<SmartTipCard> {
  String? _tip;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTip();
  }

  Future<void> _loadTip() async {
    final provider = context.read<AppProvider>();
    final tip = await provider.getDailyTip();
    if (mounted) {
      setState(() {
        _tip = tip;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final weather = provider.currentWeather;
        final current = weather?['current'];
        final temp = current?['temperature']?.toStringAsFixed(0) ?? '--';
        final condition = current?['condition'] ?? 'Loading...';
        
        return GlassCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: AppTheme.goldGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.tips_and_updates,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.smartTip,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.accentGold,
                          ),
                        ),
                        Text(
                          '$temp°C • $condition',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh, color: AppTheme.textMuted),
                    onPressed: () {
                      setState(() => _isLoading = true);
                      _loadTip();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_isLoading)
                const Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppTheme.accentGold,
                    ),
                  ),
                )
              else
                Text(
                  _tip ?? AppLocalizations.of(context)!.loadingSmartTip,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppTheme.textPrimary,
                    height: 1.5,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
