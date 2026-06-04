import 'package:ecotaqa/config/constants.dart';

/// Solar energy yield estimation based on sunshine availability.
///
/// This model focuses on *energy gain* (kWh) instead of costs/ROI.
///
/// Inputs are expressed per square meter so the UI can show:
/// - kWh per m² per month/year
/// - total kWh for a given roof/system area
class SolarYield {
  /// Panel/collector area provided by the user.
  final double areaSqm;

  /// Estimated kWh generated per m² per year.
  final double annualKwhPerSqm;

  /// 12 values, Jan..Dec.
  final List<double> monthlyKwhPerSqm;

  SolarYield({
    required this.areaSqm,
    required this.annualKwhPerSqm,
    required this.monthlyKwhPerSqm,
  }) : assert(monthlyKwhPerSqm.length == 12, 'monthlyKwhPerSqm must have 12 items');

  double get annualKwhTotal => annualKwhPerSqm * areaSqm;

  List<double> get monthlyKwhTotal => monthlyKwhPerSqm.map((v) => v * areaSqm).toList(growable: false);

  /// Converts sunshine duration hours into PV kWh.
  ///
  /// Heuristic:
  /// - Peak-sun-hours ≈ sunshine hours (already partially accounts for clouds)
  /// - PV output (kW) ≈ area * efficiency * 1kW/m² * (1 - systemLosses)
  /// - Energy (kWh) = kW * peakSunHours
  ///
  /// This keeps things simple and explainable, and it uses the *previous year*
  /// sunshine pattern if passed data is from archive.
  static SolarYield fromMonthlySunshineHours({
    required double areaSqm,
    required List<double> monthlySunshineHours,
    double? panelEfficiency,
    double? systemLosses,
  }) {
    assert(monthlySunshineHours.length == 12, 'monthlySunshineHours must have 12 items');

    final eff = panelEfficiency ?? AppConstants.solarPanelEfficiency;
    final losses = systemLosses ?? AppConstants.systemLosses;

    // kW capacity per m² (at 1kW/m² irradiance): eff kW per m²
    final kwPerSqm = eff * (1.0 - losses);

    final monthlyKwhPerSqm = monthlySunshineHours.map((h) => kwPerSqm * h).toList(growable: false);
    final annual = monthlyKwhPerSqm.fold<double>(0.0, (p, e) => p + e);

    return SolarYield(
      areaSqm: areaSqm,
      annualKwhPerSqm: annual,
      monthlyKwhPerSqm: monthlyKwhPerSqm,
    );
  }
}

