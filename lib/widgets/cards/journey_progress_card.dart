import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ecotaqa/config/theme.dart';
import 'package:ecotaqa/config/constants.dart';
import 'package:ecotaqa/l10n/app_localizations.dart';
import 'package:ecotaqa/providers/app_provider.dart';

class JourneyProgressCard extends StatelessWidget {
  const JourneyProgressCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final stage = provider.journeyStage;
        final progress = _getProgress(stage, provider);

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryGreen.withOpacity(0.4),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.yourGreenJourney,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _getStageName(context, stage),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.white.withOpacity(0.8),
                              ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      _getStageIcon(stage),
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.white.withOpacity(0.2),
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  minHeight: 8,
                ),
              ),

              const SizedBox(height: 16),

              // Stage indicators
              Row(
                children: [
                  Expanded(
                    child: _buildStageIndicator(
                      context,
                      AppLocalizations.of(context)!.stageAuditShort,
                      stage.index >= 0,
                      stage == JourneyStage.audit,
                      align: TextAlign.left,
                    ),
                  ),
                  Expanded(
                    child: _buildStageIndicator(
                      context,
                      AppLocalizations.of(context)!.stageOptimizeShort,
                      stage.index >= 1,
                      stage == JourneyStage.optimization,
                      align: TextAlign.center,
                    ),
                  ),
                  Expanded(
                    child: _buildStageIndicator(
                      context,
                      AppLocalizations.of(context)!.stageTransitionShort,
                      stage.index >= 2,
                      stage == JourneyStage.transition,
                      align: TextAlign.right,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  double _getProgress(JourneyStage stage, AppProvider provider) {
    switch (stage) {
      case JourneyStage.audit:
        return provider.bills.isEmpty ? 0.05 : 0.33;
      case JourneyStage.optimization:
        return 0.66;
      case JourneyStage.transition:
        return 0.85;
    }
  }

  String _getStageName(BuildContext context, JourneyStage stage) {
    final l = AppLocalizations.of(context)!;
    switch (stage) {
      case JourneyStage.audit:
        return l.stageAudit;
      case JourneyStage.optimization:
        return l.stageOptimize;
      case JourneyStage.transition:
        return l.stageTransition;
    }
  }

  IconData _getStageIcon(JourneyStage stage) {
    switch (stage) {
      case JourneyStage.audit:
        return Icons.search;
      case JourneyStage.optimization:
        return Icons.trending_down;
      case JourneyStage.transition:
        return Icons.solar_power;
    }
  }

  Widget _buildStageIndicator(
    BuildContext context,
    String label,
    bool completed,
    bool active, {
    TextAlign align = TextAlign.left,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: align == TextAlign.right
          ? MainAxisAlignment.end
          : (align == TextAlign.center
              ? MainAxisAlignment.center
              : MainAxisAlignment.start),
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: completed ? Colors.white : Colors.white.withOpacity(0.3),
            border: active
                ? Border.all(color: AppTheme.accentGold, width: 2)
                : null,
          ),
          child: completed
              ? const Icon(Icons.check, size: 14, color: AppTheme.primaryGreen)
              : null,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: align,
            style: TextStyle(
              color: completed ? Colors.white : Colors.white.withOpacity(0.5),
              fontSize: 12,
              fontWeight: active ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }
}
