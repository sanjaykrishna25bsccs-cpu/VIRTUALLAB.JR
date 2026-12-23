import 'package:flutter/material.dart';

enum PlantStage {
  seed,
  germination,
  sprout,
  youngPlant,
  flowering,
  maturePlant,
}

class PlantCondition {
  final String label;
  final String message;
  final String visual; // healthy | wilt | pale | wilt-pale | flood
  final double growthDelta;
  final double healthDelta;
  final Color color;

  const PlantCondition({
    required this.label,
    required this.message,
    required this.visual,
    required this.growthDelta,
    required this.healthDelta,
    required this.color,
  });
}

class PlantSimulation {
  final double water; // 0..100
  final double sunlight; // 0..100
  final int day;
  final double growth; // 0..100
  final double health; // 10..100

  const PlantSimulation({
    this.water = 60,
    this.sunlight = 65,
    this.day = 1,
    this.growth = 18,
    this.health = 88,
  });

  PlantStage get stage {
    if (growth >= 94) return PlantStage.maturePlant;
    if (growth >= 76) return PlantStage.flowering;
    if (growth >= 54) return PlantStage.youngPlant;
    if (growth >= 32) return PlantStage.sprout;
    if (growth >= 15) return PlantStage.germination;
    return PlantStage.seed;
  }

  int get stageNumber => stage.index + 1;

  String get stageLabel {
    switch (stage) {
      case PlantStage.seed:
        return 'Seed';
      case PlantStage.germination:
        return 'Germination';
      case PlantStage.sprout:
        return 'Sprout';
      case PlantStage.youngPlant:
        return 'Young Plant';
      case PlantStage.flowering:
        return 'Flowering';
      case PlantStage.maturePlant:
        return 'Mature Plant';
    }
  }

  PlantCondition get condition {
    if (water < 25 && sunlight < 25) {
      return const PlantCondition(
        label: 'Critical — Needs Water & Sunlight',
        message: 'Without enough water and sunlight, photosynthesis stops and the plant cannot grow.',
        visual: 'wilt-pale',
        growthDelta: 0.5,
        healthDelta: -10,
        color: Color(0xFFEF4444),
      );
    }
    if (water < 25) {
      return const PlantCondition(
        label: 'Dry — Insufficient Water',
        message: 'Soil is too dry! Leaves begin to droop because water keeps plant cells firm and carries nutrients.',
        visual: 'wilt',
        growthDelta: 1.5,
        healthDelta: -8,
        color: Color(0xFFF59E0B),
      );
    }
    if (water > 86) {
      return const PlantCondition(
        label: 'Waterlogged — Too Much Water',
        message: 'Excess water pushes air out of the soil, stressing roots and slowing growth.',
        visual: 'flood',
        growthDelta: 2,
        healthDelta: -6,
        color: Color(0xFFF59E0B),
      );
    }
    if (sunlight < 25) {
      return const PlantCondition(
        label: 'Shaded — Insufficient Sunlight',
        message: 'Leaves look pale yellow-green because plants need sunlight to power chlorophyll and make food.',
        visual: 'pale',
        growthDelta: 2,
        healthDelta: -7,
        color: Color(0xFFF59E0B),
      );
    }
    if (sunlight > 90 && water < 42) {
      return const PlantCondition(
        label: 'Scorching — Hot Sun & Low Water',
        message: 'Intense sunlight causes water to evaporate quickly. Increase water to protect the leaves!',
        visual: 'wilt',
        growthDelta: 2,
        healthDelta: -7,
        color: Color(0xFFEF4444),
      );
    }
    return const PlantCondition(
      label: 'Healthy Optimal Growth!',
      message: 'Balanced water and sunlight power photosynthesis and release fresh oxygen (O₂)!',
      visual: 'healthy',
      growthDelta: 14,
      healthDelta: 6,
      color: Color(0xFF10B981),
    );
  }

  bool get isCompletedCondition => growth >= 54;

  PlantSimulation advanceDay() {
    final c = condition;
    return PlantSimulation(
      water: water,
      sunlight: sunlight,
      day: day + 1,
      growth: (growth + c.growthDelta).clamp(0, 100),
      health: (health + c.healthDelta).clamp(10, 100),
    );
  }

  PlantSimulation copyWith({
    double? water,
    double? sunlight,
    int? day,
    double? growth,
    double? health,
  }) {
    return PlantSimulation(
      water: water ?? this.water,
      sunlight: sunlight ?? this.sunlight,
      day: day ?? this.day,
      growth: growth ?? this.growth,
      health: health ?? this.health,
    );
  }
}
