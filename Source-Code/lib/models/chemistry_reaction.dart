import 'package:flutter/material.dart';

class ChemistryReaction {
  final String id;
  final String name;
  final String categoryLabel;
  final List<String> materials;
  final String result;
  final String observation;
  final String explanation;
  final List<String> safety;
  final Color liquidColor;
  final Color accentColor;
  final IconData icon;
  final String visualType; // 'fizz', 'curd', 'indicator', 'layers', 'dissolve'

  const ChemistryReaction({
    required this.id,
    required this.name,
    required this.categoryLabel,
    required this.materials,
    required this.result,
    required this.observation,
    required this.explanation,
    required this.safety,
    required this.liquidColor,
    required this.accentColor,
    required this.icon,
    required this.visualType,
  });
}
