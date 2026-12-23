import 'package:flutter/material.dart';

enum PlantStage { seed, sprout, youngPlant, healthyPlant, struggling }

class PlantSimulation {
  final double water; // 0..100
  final double sunlight; // 0..100
  final int day; // 1..30

  const PlantSimulation({
    required this.water,
    required this.sunlight,
    required this.day,
  });

  /// Optimal water is around 60% and optimal sunlight is around 70%.
  double get healthScore {
    final waterPenalty = (water - 60).abs() / 60;
    final sunPenalty = (sunlight - 70).abs() / 70;
    final waterScore = (1 - waterPenalty).clamp(0.0, 1.0);
    final sunScore = (1 - sunPenalty).clamp(0.0, 1.0);
    return (waterScore * 0.5 + sunScore * 0.5).clamp(0.0, 1.0);
  }

  int get healthPercent => (healthScore * 100).round();

  PlantStage get stage {
    if (healthScore < 0.28) return PlantStage.struggling;
    if (day < 5) return PlantStage.seed;
    if (day < 10) return PlantStage.sprout;
    if (day < 18) return PlantStage.youngPlant;
    return PlantStage.healthyPlant;
  }

  String get stageLabel {
    switch (stage) {
      case PlantStage.seed:
        return 'Seed';
      case PlantStage.sprout:
        return 'Sprout';
      case PlantStage.youngPlant:
        return 'Young Plant';
      case PlantStage.healthyPlant:
        return 'Healthy Flowering Plant';
      case PlantStage.struggling:
        return 'Struggling Plant';
    }
  }

  String get stageMessage {
    if (stage == PlantStage.struggling) {
      if (water < 25) return 'The plant is wilting! It urgently needs more water.';
      if (water > 88) return 'The soil is waterlogged! Too much water stops roots from breathing.';
      if (sunlight < 25) return 'The plant looks pale and weak. Give it more sunlight for photosynthesis.';
      return 'Too much harsh sunlight is drying the plant out. Try balancing water and light.';
    }
    switch (stage) {
      case PlantStage.seed:
        return 'Your seed is soaking up moisture inside the soil. Advance days to see it sprout!';
      case PlantStage.sprout:
        return 'A tiny sprout broke through the soil! Its first leaves are catching sunlight.';
      case PlantStage.youngPlant:
        return 'Growing taller! Sunlight helps its leaves turn water and air into food (photosynthesis).';
      case PlantStage.healthyPlant:
        return 'Wonderful care! Balanced water and sunlight produced a strong, blooming plant.';
      case PlantStage.struggling:
        return 'Balance water and sunlight to help the plant recover.';
    }
  }

  String get waterStatus {
    if (water < 25) return 'Too Dry';
    if (water < 45) return 'Low';
    if (water <= 75) return 'Ideal';
    if (water <= 88) return 'High';
    return 'Waterlogged';
  }

  String get sunlightStatus {
    if (sunlight < 25) return 'Too Dark';
    if (sunlight < 50) return 'Dim';
    if (sunlight <= 85) return 'Ideal';
    return 'Harsh';
  }

  Color get stageColor {
    switch (stage) {
      case PlantStage.seed:
        return const Color(0xFF795548);
      case PlantStage.sprout:
        return const Color(0xFF7CB342);
      case PlantStage.youngPlant:
        return const Color(0xFF2E7D32);
      case PlantStage.healthyPlant:
        return const Color(0xFF00897B);
      case PlantStage.struggling:
        return const Color(0xFFE65100);
    }
  }

  bool get isCompletedCondition => day >= 18 && healthScore >= 0.55;
}
