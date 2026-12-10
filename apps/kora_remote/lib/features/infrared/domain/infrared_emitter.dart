final class CarrierRange {
  const new({required this.minHz, required this.maxHz});

  final int minHz;
  final int maxHz;
}

abstract interface class InfraredEmitter {
  Future<List<CarrierRange>?> ranges();

  Future<bool> transmit(int carrierHz, List<int> pattern);
}
