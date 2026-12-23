import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/routes/app_routes.dart';
import '../../models/circuit_simulation.dart';
import '../../state/app_state.dart';
import '../../widgets/circuit_diagram_canvas.dart';
import '../../widgets/responsive_body.dart';

class ElectricalCircuitScreen extends StatefulWidget {
  const ElectricalCircuitScreen({super.key});

  @override
  State<ElectricalCircuitScreen> createState() => _ElectricalCircuitScreenState();
}

class _ElectricalCircuitScreenState extends State<ElectricalCircuitScreen> {
  CircuitSimulation _sim = const CircuitSimulation();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = context.read<AppState>();
      state.markExperimentStarted('circuit');
    });
  }

  Future<void> _updateCircuit(CircuitSimulation next) async {
    setState(() => _sim = next);
    final state = context.read<AppState>();
    await state.setFlag('circuit_complete', next.isCircuitComplete);
    if (next.isCircuitComplete) {
      final newlyCompleted = await state.markExperimentCompleted('circuit');
      if (newlyCompleted && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Awesome! You completed the Electrical Circuit experiment!'),
          ),
        );
      }
    }
  }

  void _reset() {
    setState(() => _sim = const CircuitSimulation());
  }

  void _openNotebook() {
    Navigator.pushNamed(
      context,
      AppRoutes.notebook,
      arguments: 'Electrical Circuit',
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final complete = _sim.isCircuitComplete;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Electrical Circuit'),
        actions: [
          IconButton(
            tooltip: 'Reset circuit',
            onPressed: _reset,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: ResponsiveBody(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 280),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: complete
                    ? Colors.green.withValues(alpha: 0.14)
                    : (_sim.allComponentsConnected
                        ? Colors.orange.withValues(alpha: 0.14)
                        : scheme.surfaceContainerHighest),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: complete
                      ? Colors.green.shade400
                      : (_sim.allComponentsConnected
                          ? Colors.orange.shade400
                          : scheme.outlineVariant),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: complete
                        ? Colors.amber.shade400
                        : scheme.surface,
                    child: Icon(
                      complete ? Icons.lightbulb_rounded : Icons.lightbulb_outline_rounded,
                      color: complete ? Colors.brown.shade900 : scheme.outline,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _sim.statusLabel,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(_sim.statusMessage),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            CircuitDiagramCanvas(
              simulation: _sim,
              onToggleBattery: () => _updateCircuit(
                _sim.copyWith(batteryConnected: !_sim.batteryConnected),
              ),
              onToggleWires: () => _updateCircuit(
                _sim.copyWith(wireConnected: !_sim.wireConnected),
              ),
              onToggleSwitchConnected: () => _updateCircuit(
                _sim.copyWith(
                  switchConnected: !_sim.switchConnected,
                  switchOn: !_sim.switchConnected ? _sim.switchOn : false,
                ),
              ),
              onToggleSwitchPower: () => _updateCircuit(
                _sim.copyWith(
                  switchConnected: true,
                  switchOn: !_sim.switchOn,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Component Controls',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Connect all 3 parts (${_sim.connectedCount}/3 connected), then flip the switch ON.',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            _ComponentSwitchTile(
              title: 'Battery (Power Source)',
              subtitle: 'Provides electrical energy to push current',
              icon: Icons.battery_charging_full_rounded,
              activeColor: Colors.green,
              value: _sim.batteryConnected,
              onChanged: (v) => _updateCircuit(_sim.copyWith(batteryConnected: v)),
            ),
            _ComponentSwitchTile(
              title: 'Connecting Wires & Bulb',
              subtitle: 'Provides a metal path for electricity to travel',
              icon: Icons.cable_rounded,
              activeColor: Colors.teal,
              value: _sim.wireConnected,
              onChanged: (v) => _updateCircuit(_sim.copyWith(wireConnected: v)),
            ),
            _ComponentSwitchTile(
              title: 'Switch Connected',
              subtitle: 'Adds a control gate into the circuit loop',
              icon: Icons.settings_input_component_rounded,
              activeColor: Colors.indigo,
              value: _sim.switchConnected,
              onChanged: (v) => _updateCircuit(
                _sim.copyWith(switchConnected: v, switchOn: v ? _sim.switchOn : false),
              ),
            ),
            Card(
              color: _sim.switchOn && _sim.switchConnected
                  ? Colors.amber.withValues(alpha: 0.14)
                  : null,
              child: SwitchListTile(
                secondary: Icon(
                  Icons.power_settings_new_rounded,
                  color: _sim.switchOn ? Colors.orange.shade800 : scheme.outline,
                ),
                title: const Text(
                  'Circuit Power Switch',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  _sim.switchOn
                      ? 'CLOSED (ON) — electricity can pass through'
                      : 'OPEN (OFF) — circuit path is broken',
                ),
                value: _sim.switchOn,
                onChanged: (v) => _updateCircuit(_sim.copyWith(switchOn: v)),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _openNotebook,
                    icon: const Icon(Icons.edit_note_rounded),
                    label: const Text('Log Observation'),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: _reset,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Reset'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.menu_book_rounded, color: scheme.primary),
                        const SizedBox(width: 8),
                        Text(
                          'Science Concept',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '• A simple circuit needs a power source (battery), conducting wires, a load (bulb), and a switch.',
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      '• Electricity flows only around a complete (closed) loop with no gaps.',
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      '• Turning the switch OFF creates a gap, stopping the current and turning the bulb off.',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _ComponentSwitchTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color activeColor;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ComponentSwitchTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.activeColor,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SwitchListTile(
        secondary: CircleAvatar(
          backgroundColor: (value ? activeColor : Colors.grey).withValues(alpha: 0.14),
          child: Icon(icon, color: value ? activeColor : Colors.grey),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}
