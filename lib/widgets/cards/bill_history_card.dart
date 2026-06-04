import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ecotaqa/config/theme.dart';
import 'package:ecotaqa/l10n/app_localizations.dart';
import 'package:ecotaqa/models/bill.dart';

class BillHistoryCard extends StatelessWidget {
  final Bill bill;
  final VoidCallback? onDelete;

  const BillHistoryCard({super.key, required this.bill, this.onDelete});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM d');
    final periodText = '${dateFormat.format(bill.billingPeriodStart)} - ${dateFormat.format(bill.billingPeriodEnd)}';
    
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  DateFormat('MMM').format(bill.billingPeriodEnd).toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryLight,
                  ),
                ),
                Text(
                  DateFormat('yy').format(bill.billingPeriodEnd),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  periodText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.electric_bolt,
                      size: 14,
                      color: AppTheme.accentGold.withOpacity(0.8),
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        '${bill.consumptionKWh.toStringAsFixed(0)} kWh',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        '${bill.dailyAverage.toStringAsFixed(1)} kWh/day',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      '${bill.amountJOD.toStringAsFixed(2)} JOD',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: _getCostColor(bill.amountJOD),
                          ),
                    ),
                  ),

                  if (onDelete != null) ...[
                    const SizedBox(width: 8),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      tooltip: 'Delete bill',
                      icon: const Icon(Icons.delete_outline, size: 18),
                      color: AppTheme.error,
                      onPressed: () => _confirmDelete(context),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: _getCostColor(bill.amountJOD).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _getCostLabel(context, bill.amountJOD),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: _getCostColor(bill.amountJOD),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final l = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.deleteBillTitle),
        content: Text(
          l.deleteBillContent(
            DateFormat('MMM d').format(bill.billingPeriodStart),
            DateFormat('MMM d').format(bill.billingPeriodEnd),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l.delete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      onDelete?.call();
    }
  }

  Color _getCostColor(double amount) {
    if (amount < 30) return AppTheme.success;
    if (amount < 50) return AppTheme.warning;
    return AppTheme.error;
  }

  String _getCostLabel(BuildContext context, double amount) {
    final l = AppLocalizations.of(context)!;
    if (amount < 30) return l.costLow;
    if (amount < 50) return l.costModerate;
    return l.costHigh;
  }
}
