import 'package:ecotaqa/models/appliance.dart';

class HomeProfile {
  final String id;
  final String name;
  final String? neighborhood;
  final double? roofAreaSqm;
  final int? numberOfRooms;
  final bool hasAC;
  final bool hasElectricHeater;
  final bool hasSolarWaterHeater;
  final bool hasElectricWaterHeater;
  final int numberOfResidents;
  final double? latitude;
  final double? longitude;
  final DateTime createdAt;

  final List<Appliance> appliances;

  HomeProfile({
    required this.id,
    required this.name,
    this.neighborhood,
    this.roofAreaSqm,
    this.numberOfRooms,
    this.hasAC = false,
    this.hasElectricHeater = false,
    this.hasSolarWaterHeater = false,
    this.hasElectricWaterHeater = true,
    this.numberOfResidents = 4,
    this.latitude,
    this.longitude,
    DateTime? createdAt,
    List<Appliance>? appliances,
  })  : createdAt = createdAt ?? DateTime.now(),
        appliances = appliances ?? const [];

  HomeProfile copyWith({
    String? name,
    String? neighborhood,
    double? roofAreaSqm,
    int? numberOfRooms,
    bool? hasAC,
    bool? hasElectricHeater,
    bool? hasSolarWaterHeater,
    bool? hasElectricWaterHeater,
    int? numberOfResidents,
    double? latitude,
    double? longitude,
    List<Appliance>? appliances,
  }) {
    return HomeProfile(
      id: id,
      name: name ?? this.name,
      neighborhood: neighborhood ?? this.neighborhood,
      roofAreaSqm: roofAreaSqm ?? this.roofAreaSqm,
      numberOfRooms: numberOfRooms ?? this.numberOfRooms,
      hasAC: hasAC ?? this.hasAC,
      hasElectricHeater: hasElectricHeater ?? this.hasElectricHeater,
      hasSolarWaterHeater: hasSolarWaterHeater ?? this.hasSolarWaterHeater,
      hasElectricWaterHeater: hasElectricWaterHeater ?? this.hasElectricWaterHeater,
      numberOfResidents: numberOfResidents ?? this.numberOfResidents,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      createdAt: createdAt,
      appliances: appliances ?? this.appliances,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'neighborhood': neighborhood,
      'roofAreaSqm': roofAreaSqm,
      'numberOfRooms': numberOfRooms,
      'hasAC': hasAC,
      'hasElectricHeater': hasElectricHeater,
      'hasSolarWaterHeater': hasSolarWaterHeater,
      'hasElectricWaterHeater': hasElectricWaterHeater,
      'numberOfResidents': numberOfResidents,
      'latitude': latitude,
      'longitude': longitude,
      'createdAt': createdAt.toIso8601String(),
      'appliances': appliances.map((a) => a.toJson()).toList(),
    };
  }

  factory HomeProfile.fromJson(Map<String, dynamic> json) {
    return HomeProfile(
      id: json['id'],
      name: json['name'],
      neighborhood: json['neighborhood'],
      roofAreaSqm: (json['roofAreaSqm'] as num?)?.toDouble(),
      numberOfRooms: json['numberOfRooms'],
      hasAC: json['hasAC'] ?? false,
      hasElectricHeater: json['hasElectricHeater'] ?? false,
      hasSolarWaterHeater: json['hasSolarWaterHeater'] ?? false,
      hasElectricWaterHeater: json['hasElectricWaterHeater'] ?? true,
      numberOfResidents: json['numberOfResidents'] ?? 4,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      createdAt: DateTime.parse(json['createdAt']),
      appliances: (json['appliances'] as List?)
              ?.map((e) => Appliance.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList() ??
          const [],
    );
  }
}
