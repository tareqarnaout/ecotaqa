import 'package:ecotaqa/models/appliance.dart';
import 'package:ecotaqa/models/bill.dart';

class ApplianceInsight {
  final Appliance appliance;
  final double? estimatedMonthlyKwh;
  final double? estimatedMonthlyCostJod;
  final double? deltaKwhSinceInstall;
  final double? deltaCostJodSinceInstall;
  final bool hasEnoughData;

  ApplianceInsight({
    required this.appliance,
    required this.estimatedMonthlyKwh,
    required this.estimatedMonthlyCostJod,
    required this.deltaKwhSinceInstall,
    required this.deltaCostJodSinceInstall,
    required this.hasEnoughData,
  });
}

/// Produces lightweight, on-device estimates that can be shown even without AI.
///
/// Heuristics:
/// - If wattage & hours/day exist: estimate monthly kWh = wattage * hours/day * 30 / 1000 * quantity
/// - If installedAt is set: compare avg kWh before vs after install date using bill periods
class ApplianceInsightsService {
  List<ApplianceInsight> buildInsights({
    required List<Appliance> appliances,
    required List<Bill> bills,
    required double averageCostPerKwhJod,
  }) {
    final sortedBills = [...bills]
      ..sort((a, b) => a.billingPeriodStart.compareTo(b.billingPeriodStart));

    return appliances.map((a) {
      final estMonthlyKwh = _estimateMonthlyKwh(a);
      final estMonthlyCost =
          estMonthlyKwh != null ? estMonthlyKwh * averageCostPerKwhJod : null;

      final installedAt = a.installedAt;
      double? deltaKwh;
      double? deltaCost;
      bool enough = false;

      if (installedAt != null && sortedBills.length >= 2) {
        final before = sortedBills.where((b) => b.billingPeriodEnd.isBefore(installedAt)).toList();
        final after = sortedBills.where((b) => !b.billingPeriodStart.isAfter(installedAt)).toList();

        // Filter: require at least 1 bill on each side for a naive estimate.
        if (before.isNotEmpty && after.isNotEmpty) {
          final avgBeforeKwh = _avg(before.map((b) => b.consumptionKWh).toList());
          final avgAfterKwh = _avg(after.map((b) => b.consumptionKWh).toList());

          if (avgBeforeKwh != null && avgAfterKwh != null) {
            deltaKwh = avgAfterKwh - avgBeforeKwh;
            deltaCost = deltaKwh * averageCostPerKwhJod;
            enough = true;
          }
        }
      }

      return ApplianceInsight(
        appliance: a,
        estimatedMonthlyKwh: estMonthlyKwh,
        estimatedMonthlyCostJod: estMonthlyCost,
        deltaKwhSinceInstall: deltaKwh,
        deltaCostJodSinceInstall: deltaCost,
        hasEnoughData: enough,
      );
    }).toList();
  }

  double? _estimateMonthlyKwh(Appliance a) {
    if (a.wattage == null || a.hoursPerDay == null) return null;
    final qty = a.quantity <= 0 ? 1 : a.quantity;
    return (a.wattage! * a.hoursPerDay! * 30.0 / 1000.0) * qty;
  }

  double? _avg(List<double> values) {
    if (values.isEmpty) return null;
    final sum = values.fold<double>(0.0, (p, e) => p + e);
    return sum / values.length;
  }
}

