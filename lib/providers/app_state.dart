import 'package:flutter/material.dart';

class AppState extends ChangeNotifier {
  bool Function()? onBackPressed;
  String? panicMessage;
  String? activeBackupName;
  void setActiveBackupName(String? name) {
    activeBackupName = name;
    notifyListeners();
  }
}
