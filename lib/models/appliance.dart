class Appliance {
  final String id;
  final String name;

  /// When the appliance was installed/started being used.
  /// Used to estimate its impact on consumption since installation.
  final DateTime? installedAt;

  /// Optional: estimated wattage for future analysis.
  final double? wattage;

  /// Optional: average hours used per day.
  final double? hoursPerDay;

  /// Optional: quantity of this appliance.
  final int quantity;

  Appliance({
    required this.id,
    required this.name,
    this.installedAt,
    this.wattage,
    this.hoursPerDay,
    this.quantity = 1,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'installedAt': installedAt?.toIso8601String(),
      'wattage': wattage,
      'hoursPerDay': hoursPerDay,
      'quantity': quantity,
    };
  }

  factory Appliance.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] ?? '').toString();
    final name = (json['name'] ?? '').toString();
    final installedAtStr = json['installedAt']?.toString();

    return Appliance(
      id: id.isEmpty ? DateTime.now().millisecondsSinceEpoch.toString() : id,
      name: name.isEmpty ? 'Appliance' : name,
      installedAt: installedAtStr != null ? DateTime.tryParse(installedAtStr) : null,
      wattage: (json['wattage'] as num?)?.toDouble(),
      hoursPerDay: (json['hoursPerDay'] as num?)?.toDouble(),
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
    );
  }
}
