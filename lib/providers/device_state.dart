import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../services/companion_api.dart';
import '../src/bindings/bindings.dart';
import '../src/l10n/app_localizations.dart';

class DeviceState extends ChangeNotifier {
  AdbDevice? _device;
  AdbDevice? get device => _device;
  Map<String, InstalledPackage> _installedByPackage = const {};

  bool get isConnected => _device != null;
  String get deviceName => _device?.name ?? 'N/A';
  String get deviceSerial => _device?.serial ?? 'N/A';
  String get deviceTrueSerial => _device?.trueSerial ?? 'N/A';
  bool get isWireless => _device?.isWireless ?? false;
  bool? get wirelessAdbEnabled =>
      _device?.wirelessAdbEnabled ?? (isWireless ? true : null);
  String get productName => _device?.product ?? 'N/A';
  int get batteryLevel => _device?.batteryLevel ?? 0;
  bool? get isCharging => _device?.isCharging;
  ControllerInfo? get leftController => _device?.controllers.left;
  ControllerInfo? get rightController => _device?.controllers.right;
  SpaceInfo? get spaceInfo => _device?.spaceInfo;
  bool? get guardianPaused => _device?.guardianPaused;
  String? get usbSpeed => _device?.usbSpeed;
  bool? get isStorageConnected => _device?.storageConnected;
  bool? get proximityDisabled => _device?.proximityDisabled;

  Map<String, InstalledPackage> get installedByPackage => _installedByPackage;
  InstalledPackage? findInstalled(String packageName) =>
      _installedByPackage[packageName];

  String controllerStatusString(
      BuildContext context, ControllerInfo? controller) {
    final l10n = AppLocalizations.of(context);
    if (controller == null) return l10n.controllerStatusNotConnected;
    return switch (controller.status) {
      ControllerStatusActive() => l10n.controllerStatusActive,
      ControllerStatusDisabled() => l10n.controllerStatusDisabled,
      ControllerStatusSearching() => l10n.controllerStatusSearching,
      ControllerStatusInactive() => l10n.controllerStatusInactive,
      ControllerStatusUnknown(:final value) => value,
    };
  }

  int controllerBatteryLevel(ControllerInfo? controller) =>
      controller?.batteryLevel ?? 0;

  void updateFromApi(
    Map<String, dynamic> status,
    List<dynamic> installedRaw,
  ) {
    final connected = status['device_connected'] == true;
    if (!connected) {
      _device = null;
      _installedByPackage = const {};
      notifyListeners();
      return;
    }

    final packages = installedRaw
        .whereType<Map<String, dynamic>>()
        .map(
          (p) => InstalledPackage(
            packageName: p['package_name']?.toString() ?? '',
            label: p['label']?.toString() ?? '',
            versionName: p['version_name']?.toString() ?? '',
            versionCode: Uint64.fromInt(
                (p['version_code'] as num?)?.toInt() ?? 0),
          ),
        )
        .toList();

    _installedByPackage = {
      for (final pkg in packages) pkg.packageName: pkg,
    };

    final serial = status['device_serial']?.toString() ?? '';
    _device = AdbDevice(
      name: status['device_name']?.toString(),
      serial: serial,
      trueSerial: serial,
      isWireless: status['is_wireless'] == true,
      product: 'eureka',
      batteryLevel: (status['battery_level'] as num?)?.toInt() ?? 0,
      isCharging: status['is_charging'] as bool?,
      installedPackages: packages,
    );
    notifyListeners();
  }

  Future<void> refresh() async {
    try {
      final status = await CompanionApi.instance.getJson('/api/v1/status');
      final ins =
          await CompanionApi.instance.getJson('/api/v1/apps/installed');
      updateFromApi(status, (ins['apps'] as List?) ?? const []);
    } catch (_) {}
  }
}
