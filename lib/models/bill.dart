import 'package:ecotaqa/config/constants.dart';

class Bill {
  final String id;
  final BillType type;
  final DateTime billingPeriodStart;
  final DateTime billingPeriodEnd;
  final double consumptionKWh;
  final double amountJOD;
  final String? customerId;
  final String? location;
  final DateTime scannedAt;
  final String? imagePath;

  Bill({
    required this.id,
    required this.type,
    required this.billingPeriodStart,
    required this.billingPeriodEnd,
    required this.consumptionKWh,
    required this.amountJOD,
    this.customerId,
    this.location,
    DateTime? scannedAt,
    this.imagePath,
  }) : scannedAt = scannedAt ?? DateTime.now();

  double get dailyAverage {
    final days = billingPeriodEnd.difference(billingPeriodStart).inDays;
    return days > 0 ? consumptionKWh / days : 0;
  }

  double get costPerKWh => consumptionKWh > 0 ? amountJOD / consumptionKWh : 0;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'billingPeriodStart': billingPeriodStart.toIso8601String(),
      'billingPeriodEnd': billingPeriodEnd.toIso8601String(),
      'consumptionKWh': consumptionKWh,
      'amountJOD': amountJOD,
      'customerId': customerId,
      'location': location,
      'scannedAt': scannedAt.toIso8601String(),
      'imagePath': imagePath,
    };
  }

  factory Bill.fromJson(Map<String, dynamic> json) {
    return Bill(
      id: json['id'],
      type: BillType.values.byName(json['type']),
      billingPeriodStart: DateTime.parse(json['billingPeriodStart']),
      billingPeriodEnd: DateTime.parse(json['billingPeriodEnd']),
      consumptionKWh: (json['consumptionKWh'] as num).toDouble(),
      amountJOD: (json['amountJOD'] as num).toDouble(),
      customerId: json['customerId'],
      location: json['location'],
      scannedAt: DateTime.parse(json['scannedAt']),
      imagePath: json['imagePath'],
    );
  }
}

class BillOcrResult {
  final double? consumptionKWh;
  final double? amountJOD;
  final DateTime? billingPeriodStart;
  final DateTime? billingPeriodEnd;
  final String? customerId;
  final String? meterNumber;
  final String? error;

  BillOcrResult({
    this.consumptionKWh,
    this.amountJOD,
    this.billingPeriodStart,
    this.billingPeriodEnd,
    this.customerId,
    this.meterNumber,
    this.error,
  });

  bool get isValid =>
      consumptionKWh != null &&
      amountJOD != null &&
      billingPeriodStart != null &&
      billingPeriodEnd != null;
}
