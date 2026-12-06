class RustSignalPack<T> {
  final T message;
  const RustSignalPack(this.message);
}

class Uint64 {
  final BigInt? _value;
  const Uint64._(this._value);
  static const Uint64 zero = Uint64._(null);
  factory Uint64.fromBigInt(BigInt v) => Uint64._(v);
  factory Uint64.fromInt(int v) => Uint64._(BigInt.from(v));
  BigInt get value => _value ?? BigInt.zero;
  int toInt() => value.toInt();
  BigInt toBigInt() => value;
  @override
  bool operator ==(Object other) => other is Uint64 && other.value == value;
  @override
  int get hashCode => value.hashCode;
}
