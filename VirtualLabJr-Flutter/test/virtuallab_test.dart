import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:virtuallab_jr/app.dart';
import 'package:virtuallab_jr/data/chemistry_data.dart';
import 'package:virtuallab_jr/data/quiz_data.dart';
import 'package:virtuallab_jr/models/circuit_simulation.dart';
import 'package:virtuallab_jr/models/experiment.dart';
import 'package:virtuallab_jr/models/notebook_entry.dart';
import 'package:virtuallab_jr/models/plant_simulation.dart';
import 'package:virtuallab_jr/models/quiz_result.dart';
import 'package:virtuallab_jr/services/storage_service.dart';
import 'package:virtuallab_jr/state/app_state.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('CircuitSimulation', () {
    test('reports incomplete when any component is disconnected', () {
      const sim = CircuitSimulation(batteryConnected: true, wireConnected: false, switchConnected: true, switchOn: true);
      expect(sim.isCircuitComplete, isFalse);
      expect(sim.connectedCount, 2);
      expect(sim.statusLabel, 'Incomplete Circuit');
      expect(sim.statusMessage, contains('wires'));
    });

    test('reports ready when connected but switch is off', () {
      const sim = CircuitSimulation(batteryConnected: true, wireConnected: true, switchConnected: true, switchOn: false);
      expect(sim.allComponentsConnected, isTrue);
      expect(sim.isCircuitComplete, isFalse);
      expect(sim.statusLabel, 'Ready (Switch OFF)');
    });

    test('completes circuit when all components connected and switch on', () {
      const sim = CircuitSimulation(batteryConnected: true, wireConnected: true, switchConnected: true, switchOn: true);
      expect(sim.isCircuitComplete, isTrue);
      expect(sim.statusLabel, 'Complete Circuit!');
    });
  });

  group('ChemistryData', () {
    test('finds reaction regardless of material order', () {
      final r1 = ChemistryData.findReaction('Vinegar', 'Baking Soda');
      final r2 = ChemistryData.findReaction('Baking Soda', 'Vinegar');
      expect(r1, isNotNull);
      expect(r2, isNotNull);
      expect(r1!.id, r2!.id);
    });

    test('returns null for identical materials or unmapped pair', () {
      expect(ChemistryData.findReaction('Oil', 'Oil'), isNull);
      expect(ChemistryData.findReaction('Salt', 'Oil'), isNull);
    });
  });

  group('PlantSimulation', () {
    test('progresses through growth stages under ideal conditions', () {
      expect(const PlantSimulation(water: 60, sunlight: 70, day: 1).stage, PlantStage.seed);
      expect(const PlantSimulation(water: 60, sunlight: 70, day: 6).stage, PlantStage.sprout);
      expect(const PlantSimulation(water: 60, sunlight: 70, day: 12).stage, PlantStage.youngPlant);
      const bloom = PlantSimulation(water: 60, sunlight: 70, day: 20);
      expect(bloom.stage, PlantStage.healthyPlant);
      expect(bloom.isCompletedCondition, isTrue);
    });

    test('marks plant struggling when starved of water and light', () {
      const dry = PlantSimulation(water: 5, sunlight: 5, day: 15);
      expect(dry.stage, PlantStage.struggling);
      expect(dry.isCompletedCondition, isFalse);
    });
  });

  group('AppState & StorageService persistence', () {
    test('saves and reloads experiments, notebook entries, and quiz results', () async {
      final storage = StorageService();
      final state1 = AppState(storage);
      await state1.load();

      expect(state1.completedExperimentsCount, 0);
      await state1.markExperimentCompleted('circuit');
      await state1.addNotebookEntry(
        NotebookEntry(
          id: 'n1',
          experimentName: 'Electrical Circuit',
          observation: 'Bulb turned on when switch closed.',
          conclusion: 'Closed loop allows current flow.',
          createdAt: DateTime(2026, 12, 23, 10, 0),
          updatedAt: DateTime(2026, 12, 23, 10, 0),
        ),
      );
      await state1.addQuizResult(
        QuizResult(
          id: 'qres1',
          topic: 'VirtualLab Science Quiz',
          score: 8,
          total: QuizData.questions.length,
          takenAt: DateTime(2026, 12, 23, 10, 5),
        ),
      );

      final state2 = AppState(storage);
      await state2.load();
      expect(state2.completedExperimentsCount, 1);
      expect(
        state2.experiments.firstWhere((e) => e.id == 'circuit').status,
        ExperimentStatus.completed,
      );
      expect(state2.notebookEntries.length, 1);
      expect(state2.notebookEntries.first.experimentName, 'Electrical Circuit');
      expect(state2.bestQuizResult?.score, 8);
    });
  });

  group('Widget smoke test', () {
    testWidgets('boots VirtualLabApp and transitions to Home Dashboard', (tester) async {
      final state = AppState(StorageService());
      await state.load();

      await tester.pumpWidget(
        ChangeNotifierProvider<AppState>.value(
          value: state,
          child: const VirtualLabApp(),
        ),
      );

      expect(find.text('VirtualLab Jr.'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 2100));
      await tester.pumpAndSettle();

      expect(find.text('Welcome, Young Scientist!'), findsOneWidget);
      expect(find.text('Available Experiments'), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
    });
  });
}
