class CircuitSimulation {
  final bool batteryConnected;
  final bool wireConnected;
  final bool switchConnected;
  final bool switchOn;

  const CircuitSimulation({
    this.batteryConnected = false,
    this.wireConnected = false,
    this.switchConnected = false,
    this.switchOn = false,
  });

  bool get allComponentsConnected => batteryConnected && wireConnected && switchConnected;
  bool get isCircuitComplete => allComponentsConnected && switchOn;

  int get connectedCount =>
      (batteryConnected ? 1 : 0) + (wireConnected ? 1 : 0) + (switchConnected ? 1 : 0);

  String get statusLabel {
    if (!allComponentsConnected) return 'Incomplete Circuit';
    if (!switchOn) return 'Ready (Switch OFF)';
    return 'Complete Circuit!';
  }

  String get statusMessage {
    final missing = <String>[];
    if (!batteryConnected) missing.add('battery');
    if (!wireConnected) missing.add('wires');
    if (!switchConnected) missing.add('switch');

    if (missing.isNotEmpty) {
      return 'Circuit is incomplete. Still need to connect: ${missing.join(', ')}.';
    }
    if (!switchOn) {
      return 'All components are connected, but the switch is OPEN (OFF). Turn it ON to let current flow!';
    }
    return 'Circuit is closed and complete! Electric current flows from the battery through the wires and switch, lighting up the bulb.';
  }

  CircuitSimulation copyWith({
    bool? batteryConnected,
    bool? wireConnected,
    bool? switchConnected,
    bool? switchOn,
  }) {
    return CircuitSimulation(
      batteryConnected: batteryConnected ?? this.batteryConnected,
      wireConnected: wireConnected ?? this.wireConnected,
      switchConnected: switchConnected ?? this.switchConnected,
      switchOn: switchOn ?? this.switchOn,
    );
  }
}
