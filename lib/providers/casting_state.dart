import 'package:flutter/material.dart';
import '../src/bindings/bindings.dart';

class CastingState extends ChangeNotifier {
  NativeCastingState get state => NativeCastingState.idle;
  String? get url => null;
  String? get error => null;
  NativeCastingStats? get stats => null;
  bool get isActive => false;
  void startCasting() {}
  void stopCasting() {}
}
