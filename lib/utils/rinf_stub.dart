class RustSignalPack<T> {
  final T message;
  const RustSignalPack(this.message);
}

class Uint64 {
  final BigInt value;
  const Uint64._(this.value);
  factory Uint64.fromBigInt(BigInt v) => Uint64._(v);
  int toInt() => value.toInt();
  BigInt toBigInt() => value;
}
