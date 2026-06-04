class EnergyAnalysis {
  final String billId;
  final double consumptionKWh;
  final double amountJOD;
  final DateTime periodStart;
  final DateTime periodEnd;
  final List<WeatherInsight> weatherInsights;
  final List<String> phantomLoadWarnings;
  final PeerBenchmark peerBenchmark;
  final List<Recommendation> recommendations;
  final double estimatedWaste;
  final double potentialSavings;

  EnergyAnalysis({
    required this.billId,
    required this.consumptionKWh,
    required this.amountJOD,
    required this.periodStart,
    required this.periodEnd,
    required this.weatherInsights,
    required this.phantomLoadWarnings,
    required this.peerBenchmark,
    required this.recommendations,
    required this.estimatedWaste,
    required this.potentialSavings,
  });

  double get efficiencyScore {
    final baseline = peerBenchmark.efficientAverage;
    if (consumptionKWh <= baseline) return 100;
    final excess = consumptionKWh - baseline;
    final score = 100 - (excess / baseline * 50);
    return score.clamp(0, 100);
  }

  String get efficiencyGrade {
    if (efficiencyScore >= 90) return 'A+';
    if (efficiencyScore >= 80) return 'A';
    if (efficiencyScore >= 70) return 'B';
    if (efficiencyScore >= 60) return 'C';
    if (efficiencyScore >= 50) return 'D';
    return 'F';
  }
}

class WeatherInsight {
  final DateTime date;
  final double temperature;
  final String condition;
  final double estimatedImpactKWh;
  final String explanation;

  WeatherInsight({
    required this.date,
    required this.temperature,
    required this.condition,
    required this.estimatedImpactKWh,
    required this.explanation,
  });
}

class PeerBenchmark {
  final String neighborhood;
  final double userConsumption;
  final double neighborhoodAverage;
  final double efficientAverage;
  final int percentile;

  PeerBenchmark({
    required this.neighborhood,
    required this.userConsumption,
    required this.neighborhoodAverage,
    required this.efficientAverage,
    required this.percentile,
  });

  double get vsNeighborhood => userConsumption - neighborhoodAverage;
  double get vsEfficient => userConsumption - efficientAverage;
  
  String get comparison {
    if (vsNeighborhood <= 0) {
      return 'You\'re doing better than ${100 - percentile}% of homes in $neighborhood!';
    } else {
      return 'You\'re using ${vsNeighborhood.toStringAsFixed(0)} JOD more than similar homes in $neighborhood.';
    }
  }
}

class Recommendation {
  final String id;
  final String title;
  final String description;
  final double estimatedSaving;
  final double implementationCost;
  final String priority; // high, medium, low
  final String category; // behavioral, equipment, infrastructure
  final bool isCompleted;

  Recommendation({
    required this.id,
    required this.title,
    required this.description,
    required this.estimatedSaving,
    required this.implementationCost,
    required this.priority,
    required this.category,
    this.isCompleted = false,
  });

  double get roi => implementationCost > 0 
      ? estimatedSaving * 12 / implementationCost 
      : double.infinity;
      
  int get paybackMonths => estimatedSaving > 0 
      ? (implementationCost / estimatedSaving).ceil() 
      : 0;
}
