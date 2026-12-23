import '../core/routes/app_routes.dart';
import '../models/experiment.dart';

class ExperimentData {
  static const List<Experiment> experiments = [
    Experiment(
      id: 'circuit',
      title: 'Electrical Circuit Simulator',
      category: 'Physics',
      description: 'Connect a battery, wires, switch, and bulb to build a closed circuit and light it up!',
      route: AppRoutes.circuit,
      icon: 'bolt',
      duration: '5 min',
    ),
    Experiment(
      id: 'chem_vinegar',
      title: 'Vinegar & Baking Soda Reaction',
      category: 'Chemistry',
      description: 'Mix an acid and base safely to watch CO₂ fizzing bubbles, foam, and temperature drop.',
      route: AppRoutes.chemistry,
      icon: 'bubble_chart',
      duration: '5 min',
      chemTabIndex: 0,
    ),
    Experiment(
      id: 'chem_indicator',
      title: 'Acid & Base pH Indicator',
      category: 'Chemistry',
      description: 'Test everyday liquids with universal pH indicator along a live 0–14 colour scale.',
      route: AppRoutes.chemistry,
      icon: 'palette',
      duration: '6 min',
      chemTabIndex: 1,
    ),
    Experiment(
      id: 'chem_dissolve',
      title: 'Dissolving Substances in Water',
      category: 'Chemistry',
      description: 'Compare salt, sugar, sand, and oil in cold vs. warm water to discover solubility.',
      route: AppRoutes.chemistry,
      icon: 'water_drop',
      duration: '5 min',
      chemTabIndex: 2,
    ),
    Experiment(
      id: 'plant',
      title: 'Plant Growth Simulator',
      category: 'Biology',
      description: 'Adjust water and sunlight across 6 growth stages to see how photosynthesis works.',
      route: AppRoutes.plant,
      icon: 'eco',
      duration: '6 min',
    ),
  ];
}
