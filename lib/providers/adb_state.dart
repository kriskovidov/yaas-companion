import 'package:flutter/material.dart';
import '../src/bindings/bindings.dart';
import '../src/l10n/app_localizations.dart';

class AdbStateProvider extends ChangeNotifier {
  AdbState _state = const AdbStateNoDevices();
  AdbState get state => _state;
  final List<AdbDeviceBrief> _devicesList = const [];
  int get devicesCount => _devicesList.length;

  bool get isConnected => _state is AdbStateDeviceConnected;
  List<AdbDeviceBrief> get availableDevices => _devicesList;

  Color get connectionColor {
    if (_state is AdbStateServerNotRunning ||
        _state is AdbStateServerStartFailed ||
        _state is AdbStateNoDevices) {
      return Colors.red;
    } else if (_state is AdbStateDeviceConnected) {
      return Colors.green;
    }
    return Colors.yellow;
  }

  String statusDescription(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (_state) {
      AdbStateServerNotRunning() => l10n.statusAdbServerNotRunning,
      AdbStateServerStarting() => l10n.statusAdbServerStarting,
      AdbStateServerStartFailed() => l10n.statusAdbServerStartFailed,
      AdbStateNoDevices() => l10n.statusAdbNoDevices,
      AdbStateDevicesAvailable(:final value) =>
        l10n.statusAdbDevicesAvailable(value.length),
      AdbStateDeviceUnauthorized() => l10n.statusAdbDeviceUnauthorized,
      AdbStateDeviceConnected() => l10n.statusAdbConnected,
    };
  }

  void updateFromStatus(Map<String, dynamic> status) {
    final next = switch (status['adb_state']?.toString()) {
      'serverNotRunning' => const AdbStateServerNotRunning(),
      'serverStarting' => const AdbStateServerStarting(),
      'serverStartFailed' => const AdbStateServerStartFailed(),
      'noDevices' => const AdbStateNoDevices(),
      'deviceUnauthorized' => const AdbStateDeviceUnauthorized(),
      'deviceConnected' => const AdbStateDeviceConnected(),
      _ => status['device_connected'] == true
          ? const AdbStateDeviceConnected()
          : const AdbStateNoDevices(),
    };
    _state = next;
    notifyListeners();
  }
}
