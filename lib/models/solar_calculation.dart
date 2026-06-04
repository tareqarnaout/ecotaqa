import 'package:ecotaqa/config/constants.dart';

/// NOTE: This model is being phased out in favor of energy-yield-only calculations.
/// Use `SolarYield` (lib/models/solar_yield.dart) for kWh per m² estimates.
class SolarCalculation {
  final double monthlyConsumptionKWh;
  final double roofAreaSqm;
  final double latitude;
  final double longitude;
  
  // Calculated values
  final double recommendedSystemSizeKW;
  final double annualProductionKWh;
  final double systemCostJOD;
  final double annualSavingsJOD;
  final double paybackYears;
  final double twentyYearSavingsJOD;
  final double co2OffsetKg;
  final bool isEligibleForREEF;
  final double potentialSubsidyJOD;

  SolarCalculation({
    required this.monthlyConsumptionKWh,
    required this.roofAreaSqm,
    required this.latitude,
    required this.longitude,
    required this.recommendedSystemSizeKW,
    required this.annualProductionKWh,
    required this.systemCostJOD,
    required this.annualSavingsJOD,
    required this.paybackYears,
    required this.twentyYearSavingsJOD,
    required this.co2OffsetKg,
    required this.isEligibleForREEF,
    required this.potentialSubsidyJOD,
  });

  factory SolarCalculation.calculate({
    required double monthlyConsumptionKWh,
    required double monthlyBillJOD,
    required double roofAreaSqm,
    double? latitude,
    double? longitude,
  }) {
    // Calculate system size based on consumption
    final annualConsumption = monthlyConsumptionKWh * 12;
    final sunHours = AppConstants.avgSunHoursPerDay;
    final efficiency = 1 - AppConstants.systemLosses;
    
    // System size to cover 100% of consumption
    final idealSystemSizeKW = annualConsumption / (sunHours * 365 * efficiency);
    
    // Limit by roof area (assuming 7 sqm per kW)
    final maxSystemByRoof = roofAreaSqm / 7;
    final recommendedSystemSizeKW = idealSystemSizeKW.clamp(1.0, maxSystemByRoof);
    
    // Calculate annual production
    final annualProductionKWh = recommendedSystemSizeKW * sunHours * 365 * efficiency;
    
    // Calculate costs and savings
    final systemCostJOD = recommendedSystemSizeKW * 1000 * AppConstants.costPerWattInstalled;
    final annualSavingsJOD = (annualProductionKWh / monthlyConsumptionKWh / 12) * monthlyBillJOD * 12;
    
    // Payback period
    final paybackYears = systemCostJOD / annualSavingsJOD;
    
    // 20-year savings (accounting for panel degradation of 0.5% per year)
    double totalSavings = 0;
    for (int year = 1; year <= 20; year++) {
      final degradation = 1 - (0.005 * year);
      totalSavings += annualSavingsJOD * degradation;
    }
    
    // CO2 offset (0.5 kg CO2 per kWh for Jordan grid)
    final co2OffsetKg = annualProductionKWh * 0.5;
    
    // REEF eligibility (based on income/bill amount)
    final isEligibleForREEF = monthlyBillJOD <= AppConstants.lowIncomeThresholdJOD;
    final potentialSubsidyJOD = isEligibleForREEF 
        ? (systemCostJOD * 0.3).clamp(0.0, AppConstants.reefMaxSubsidy)
        : 0.0;

    return SolarCalculation(
      monthlyConsumptionKWh: monthlyConsumptionKWh,
      roofAreaSqm: roofAreaSqm,
      latitude: latitude ?? AppConstants.jordanLatitude,
      longitude: longitude ?? AppConstants.jordanLongitude,
      recommendedSystemSizeKW: recommendedSystemSizeKW,
      annualProductionKWh: annualProductionKWh,
      systemCostJOD: systemCostJOD,
      annualSavingsJOD: annualSavingsJOD,
      paybackYears: paybackYears,
      twentyYearSavingsJOD: totalSavings - systemCostJOD + potentialSubsidyJOD,
      co2OffsetKg: co2OffsetKg,
      isEligibleForREEF: isEligibleForREEF,
      potentialSubsidyJOD: potentialSubsidyJOD,
    );
  }

  String get roiPercentage => '${((annualSavingsJOD / systemCostJOD) * 100).toStringAsFixed(1)}%';
  
  String get breakEvenFormatted {
    final years = paybackYears.floor();
    final months = ((paybackYears - years) * 12).round();
    if (months == 0) return '$years years';
    return '$years years, $months months';
  }
}

class Vendor {
  final String id;
  final String name;
  final String description;
  final String location;
  final double rating;
  final int reviewCount;
  final String phone;
  final String? email;
  final String? website;
  final List<String> services;
  final bool isVerified;
  final String? imageUrl;

  Vendor({
    required this.id,
    required this.name,
    required this.description,
    required this.location,
    required this.rating,
    required this.reviewCount,
    required this.phone,
    this.email,
    this.website,
    required this.services,
    this.isVerified = false,
    this.imageUrl,
  });

  factory Vendor.fromJson(Map<String, dynamic> json) {
    return Vendor(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      location: json['location'],
      rating: (json['rating'] as num).toDouble(),
      reviewCount: json['reviewCount'],
      phone: json['phone'],
      email: json['email'],
      website: json['website'],
      services: List<String>.from(json['services']),
      isVerified: json['isVerified'] ?? false,
      imageUrl: json['imageUrl'],
    );
  }
}

class GrantApplication {
  final String id;
  final String grantName;
  final GrantStatus status;
  final DateTime appliedAt;
  final double requestedAmount;
  final String? referenceNumber;
  final String? notes;

  GrantApplication({
    required this.id,
    required this.grantName,
    required this.status,
    required this.appliedAt,
    required this.requestedAmount,
    this.referenceNumber,
    this.notes,
  });
}
