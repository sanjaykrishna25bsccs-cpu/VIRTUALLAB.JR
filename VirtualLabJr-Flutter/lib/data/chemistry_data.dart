import 'package:flutter/material.dart';
import '../models/chemistry_reaction.dart';

class ChemistryData {
  static const List<ChemistryReaction> reactions = [
    ChemistryReaction(
      id: 'vinegar_baking_soda',
      name: 'Vinegar + Baking Soda',
      categoryLabel: 'Acid-Base Gas',
      materials: ['Vinegar', 'Baking Soda'],
      result: 'Fizzing bubbles rush to the top!',
      observation: 'White foam and fast-rising bubbles appear with a fizzing sound as gas escapes.',
      explanation:
          'Vinegar (an acid) reacts with baking soda (a base) to produce carbon dioxide (CO₂) gas. Those escaping gas bubbles make the fizzy foam!',
      safety: [
        'Wear safety goggles in a real laboratory.',
        'Never taste or swallow chemicals.',
        'Perform real reactions with a teacher or adult.',
      ],
      liquidColor: Color(0xFFFFD180),
      accentColor: Color(0xFFFF6D00),
      icon: Icons.bubble_chart,
      visualType: 'fizz',
    ),
    ChemistryReaction(
      id: 'baking_soda_lemon',
      name: 'Lemon Juice + Baking Soda',
      categoryLabel: 'Acid-Base Gas',
      materials: ['Lemon Juice', 'Baking Soda'],
      result: 'Citrusy fizzing bubbles form!',
      observation: 'Bubbles fizz vigorously across the top of the yellow liquid as gas is released.',
      explanation:
          'Lemon juice contains citric acid. When it mixes with baking soda (a base), a chemical reaction releases carbon dioxide gas bubbles — similar to vinegar!',
      safety: [
        'Keep lemon juice away from your eyes.',
        'Wipe up sticky spills right away.',
        'Wash hands after handling materials.',
      ],
      liquidColor: Color(0xFFFFF59D),
      accentColor: Color(0xFFFBC02D),
      icon: Icons.auto_awesome,
      visualType: 'fizz',
    ),
    ChemistryReaction(
      id: 'cabbage_lemon',
      name: 'Red Cabbage Indicator + Lemon Juice',
      categoryLabel: 'pH Color Change',
      materials: ['Red Cabbage Indicator', 'Lemon Juice'],
      result: 'The purple liquid turns bright pink-red!',
      observation: 'As lemon juice mixes in, the deep purple indicator shifts dramatically to pink/red.',
      explanation:
          'Red cabbage juice contains anthocyanin, a natural pH indicator. Acids like lemon juice turn it pink or red, helping scientists identify acidic liquids.',
      safety: [
        'Avoid splashing indicator juice onto clothes (it stains).',
        'Do not mix unknown household cleaners.',
        'Keep liquids away from eyes.',
      ],
      liquidColor: Color(0xFFF48FB1),
      accentColor: Color(0xFFD81B60),
      icon: Icons.palette,
      visualType: 'indicator',
    ),
    ChemistryReaction(
      id: 'milk_vinegar',
      name: 'Milk + Vinegar',
      categoryLabel: 'Protein Change',
      materials: ['Milk', 'Vinegar'],
      result: 'White curds separate from the liquid!',
      observation: 'The smooth white milk thickens and separates into lumpy curds and clear whey.',
      explanation:
          'The acid in vinegar changes the shape of milk proteins (casein) so they clump together. This chemical change is called curdling — the same idea used to make cheese!',
      safety: [
        'Do not drink the mixture after the experiment.',
        'Use clean cups and wash hands afterwards.',
        'Clean containers promptly so they stay fresh.',
      ],
      liquidColor: Color(0xFFECEFF1),
      accentColor: Color(0xFF607D8B),
      icon: Icons.science,
      visualType: 'curd',
    ),
    ChemistryReaction(
      id: 'oil_water',
      name: 'Oil + Water',
      categoryLabel: 'Density & Layers',
      materials: ['Oil', 'Water'],
      result: 'They separate into two distinct layers!',
      observation: 'Golden oil floats cleanly on top of the clear blue water without mixing.',
      explanation:
          'Water molecules attract each other more strongly than oil molecules, so they do not mix (immiscible). Because oil is less dense than water, it floats on top.',
      safety: [
        'Clean spills immediately to prevent slipping.',
        'Do not pour large amounts of cooking oil down sinks.',
        'Handle glassware carefully.',
      ],
      liquidColor: Color(0xFF81D4FA),
      accentColor: Color(0xFFFFC107),
      icon: Icons.layers,
      visualType: 'layers',
    ),
    ChemistryReaction(
      id: 'water_salt',
      name: 'Water + Salt',
      categoryLabel: 'Physical Dissolving',
      materials: ['Water', 'Salt'],
      result: 'Salt crystals dissolve into clear water!',
      observation: 'When stirred into water, the white salt crystals gradually disappear, leaving a clear salty solution.',
      explanation:
          'Dissolving salt in water is a physical change, not a chemical reaction. The water pulls salt particles apart evenly, and you could get the salt back by evaporating the water!',
      safety: [
        'Do not drink salty lab water.',
        'Keep work surfaces dry and clean.',
        'Label containers clearly in real labs.',
      ],
      liquidColor: Color(0xFFB3E5FC),
      accentColor: Color(0xFF0288D1),
      icon: Icons.water_drop,
      visualType: 'dissolve',
    ),
  ];

  static List<String> get allMaterials {
    final set = <String>{};
    for (final r in reactions) {
      set.addAll(r.materials);
    }
    return set.toList()..sort();
  }

  static ChemistryReaction? findReaction(String materialA, String materialB) {
    if (materialA == materialB) return null;
    final pair = {materialA, materialB};
    for (final r in reactions) {
      if (r.materials.toSet().containsAll(pair) && r.materials.length == 2) {
        return r;
      }
    }
    return null;
  }
}
