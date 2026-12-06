import '../../services/companion_api.dart';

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
  final String packageName;
  const AdbCommandLaunchApp({required this.packageName});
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

class AdbCommandWirelessAdbEnable extends AdbCommand {
  const AdbCommandWirelessAdbEnable();
}

class AdbCommandWirelessAdbDisable extends AdbCommand {
  const AdbCommandWirelessAdbDisable();
}

class AdbCommandGuardianPause extends AdbCommand {
  const AdbCommandGuardianPause();
}

class AdbCommandGuardianResume extends AdbCommand {
  const AdbCommandGuardianResume();
}

class AdbCommandProximityEnable extends AdbCommand {
  const AdbCommandProximityEnable();
}

class AdbCommandProximityDisable extends AdbCommand {
  final int? durationMinutes;
  const AdbCommandProximityDisable({this.durationMinutes});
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
      default:
        break;
    }
  }
}
