class RustSignalPack<T> {
  final T message;
  const RustSignalPack(this.message);
}

class Uint64 {
  final BigInt value;
  const Uint64._(this.value);
  static const Uint64 zero = Uint64._fromInt(0);
  const Uint64._fromInt(int v) : value = BigInt.zero;
  factory Uint64.fromBigInt(BigInt v) => Uint64._(v);
  factory Uint64.fromInt(int v) => Uint64._(BigInt.from(v));
  int toInt() => value.toInt();
  BigInt toBigInt() => value;
  @override
  bool operator ==(Object other) => other is Uint64 && other.value == value;
  @override
  int get hashCode => value.hashCode;
}
