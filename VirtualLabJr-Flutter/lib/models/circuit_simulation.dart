class CircuitSimulation {
  final bool batteryConnected;
  final bool wireAConnected;
  final bool wireBConnected;
  final bool bulbConnected;
  final bool switchConnected;
  final bool switchOn;

  const CircuitSimulation({
    this.batteryConnected = true,
    this.wireAConnected = false,
    this.wireBConnected = false,
    this.bulbConnected = true,
    this.switchConnected = true,
    this.switchOn = false,
  });

  bool get allComponentsConnected =>
      batteryConnected &&
      wireAConnected &&
      wireBConnected &&
      bulbConnected &&
      switchConnected;

  bool get isCircuitComplete => allComponentsConnected && switchOn;

  int get connectedCount =>
      (batteryConnected ? 1 : 0) +
      (wireAConnected ? 1 : 0) +
      (wireBConnected ? 1 : 0) +
      (bulbConnected ? 1 : 0) +
      (switchConnected ? 1 : 0);

  String get voltageReading => batteryConnected ? '9.0 V' : '0.0 V';
  String get currentReading => isCircuitComplete ? '0.45 A' : '0.00 A';

  String get statusLabel {
    if (!allComponentsConnected) return 'Incomplete Circuit';
    if (!switchOn) return 'Ready (Switch OFF)';
    return 'Complete Circuit!';
  }

  String get statusMessage {
    final missing = <String>[];
    if (!batteryConnected) missing.add('battery');
    if (!wireAConnected) missing.add('Wire A (top)');
    if (!wireBConnected) missing.add('Wire B (bottom)');
    if (!bulbConnected) missing.add('bulb');
    if (!switchConnected) missing.add('switch');

    if (missing.isNotEmpty) {
      return 'Disconnected: ${missing.join(', ')}. Tap the glowing slots or buttons below to connect every part.';
    }
    if (!switchOn) {
      return 'All 5 components are connected, but the switch is OPEN (OFF). Turn it ON to close the loop!';
    }
    return 'Electric current flows continuously from the 9V battery through the closed switch and bulb filament, lighting it up!';
  }

  CircuitSimulation copyWith({
    bool? batteryConnected,
    bool? wireAConnected,
    bool? wireBConnected,
    bool? bulbConnected,
    bool? switchConnected,
    bool? switchOn,
  }) {
    return CircuitSimulation(
      batteryConnected: batteryConnected ?? this.batteryConnected,
      wireAConnected: wireAConnected ?? this.wireAConnected,
      wireBConnected: wireBConnected ?? this.wireBConnected,
      bulbConnected: bulbConnected ?? this.bulbConnected,
      switchConnected: switchConnected ?? this.switchConnected,
      switchOn: switchOn ?? this.switchOn,
    );
  }
}
