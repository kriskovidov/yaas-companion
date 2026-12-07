import 'dart:async';
import '../../../services/companion_api.dart';
import '../../../utils/rinf_stub.dart';

enum RebootMode { normal, bootloader, recovery, fastboot, powerOff }

enum AdbBriefState {
  device,
  offline,
  unauthorized,
  bootloader,
  recovery,
  noPermissions,
  sideload,
  authorizing,
  unknown,
}

enum AdbCommandKind {
  connectTo,
  disconnect,
  launchApp,
  forceStopApp,
  uninstallPackage,
  wirelessAdbEnable,
  wirelessAdbDisable,
  guardianPause,
  guardianResume,
  proximityEnable,
  proximityDisable,
  refreshDevice,
  refreshPackages,
  storageConnectionSet,
}

class BatteryDumpResponse {
  final String commandKey;
  final String dump;
  const BatteryDumpResponse({this.commandKey = '', this.dump = ''});
  static Stream<RustSignalPack<BatteryDumpResponse>> get rustSignalStream =>
      const Stream.empty();
}

sealed class AdbCommand {
  const AdbCommand();
}

class AdbCommandConnectTo extends AdbCommand {
  final String value;
  const AdbCommandConnectTo({required this.value});
}

class AdbCommandDisconnect extends AdbCommand {
  const AdbCommandDisconnect();
}

class AdbCommandLaunchApp extends AdbCommand {
  final String value;
  const AdbCommandLaunchApp({required this.value});
}

class AdbCommandForceStopApp extends AdbCommand {
  final String value;
  const AdbCommandForceStopApp({required this.value});
}

class AdbCommandUninstallPackage extends AdbCommand {
  final String packageName;
  final bool skipBackup;
  const AdbCommandUninstallPackage({
    required this.packageName,
    this.skipBackup = false,
  });
}

class AdbCommandRefreshDevice extends AdbCommand {
  const AdbCommandRefreshDevice();
}

class AdbCommandRefreshPackages extends AdbCommand {
  const AdbCommandRefreshPackages();
}

class AdbCommandGetBatteryDump extends AdbCommand {
  const AdbCommandGetBatteryDump();
}

class AdbCommandReboot extends AdbCommand {
  final RebootMode value;
  const AdbCommandReboot({required this.value});
}

class AdbCommandEnableWirelessAdb extends AdbCommand {
  const AdbCommandEnableWirelessAdb();
}

class AdbCommandDisableWirelessAdb extends AdbCommand {
  const AdbCommandDisableWirelessAdb();
}

class AdbCommandSetStorageConnection extends AdbCommand {
  final bool value;
  const AdbCommandSetStorageConnection({required this.value});
}

class AdbCommandSetGuardianPaused extends AdbCommand {
  final bool value;
  const AdbCommandSetGuardianPaused({required this.value});
}

class AdbCommandSetProximitySensor extends AdbCommand {
  final bool enabled;
  final Uint64? durationMs;
  const AdbCommandSetProximitySensor({required this.enabled, this.durationMs});
}

class AdbRequest {
  final AdbCommand command;
  final String commandKey;
  const AdbRequest({required this.command, required this.commandKey});

  void sendSignalToRust() {
    switch (command) {
      case AdbCommandUninstallPackage(:final packageName, :final skipBackup):
        CompanionApi.instance.postJson('/api/v1/apps/uninstall', {
          'package_name': packageName,
          'skip_backup': skipBackup,
        });
      case AdbCommandLaunchApp(:final value):
        CompanionApi.instance.postJson('/api/v1/device/command', {
          'command': 'launch_app',
          'package_name': value,
          'command_key': commandKey,
        });
      case AdbCommandForceStopApp(:final value):
        CompanionApi.instance.postJson('/api/v1/device/command', {
          'command': 'force_stop_app',
          'package_name': value,
          'command_key': commandKey,
        });
      case AdbCommandSetGuardianPaused(:final value):
        CompanionApi.instance.postJson('/api/v1/device/command', {
          'command': value ? 'guardian_pause' : 'guardian_resume',
          'command_key': commandKey,
        });
      case AdbCommandSetProximitySensor(:final enabled, :final durationMs):
        CompanionApi.instance.postJson('/api/v1/device/command', {
          'command': enabled ? 'proximity_enable' : 'proximity_disable',
          if (durationMs != null) 'duration_ms': durationMs.toInt(),
          'command_key': commandKey,
        });
      case AdbCommandRefreshPackages():
        CompanionApi.instance.postJson('/api/v1/device/command', {
          'command': 'refresh_packages',
          'command_key': commandKey,
        });
      default:
        break;
    }
  }
}
