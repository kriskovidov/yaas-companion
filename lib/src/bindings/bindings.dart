import 'dart:async';
import '../../services/companion_api.dart';
export 'signals/signals.dart';

class Uint64 {
  final BigInt _v;
  const Uint64._(this._v);
  factory Uint64.fromBigInt(BigInt v) => Uint64._(v);
  factory Uint64.fromInt(int v) => Uint64._(BigInt.from(v));
  int toInt() => _v.toInt();
  BigInt toBigInt() => _v;
  @override
  bool operator ==(Object other) => other is Uint64 && other._v == _v;
  @override
  int get hashCode => _v.hashCode;
}

enum ThemePreference { auto, light, dark }

enum NavigationRailLabelVisibility { selected, all }

enum ConnectionKind { usb, wireless }

enum PopularityRange { day1, day7, day30 }

enum DownloadCleanupPolicy {
  deleteAfterInstall,
  keepOneVersion,
  keepTwoVersions,
  keepAllVersions,
}

enum DownloadCleanupTiming { afterInstall, afterDownload }

enum DownloadMode { streamed, staged }

enum UpdateChannel { stable, nightly }

enum TaskKind {
  download,
  downloadInstall,
  installApk,
  installLocalApp,
  uninstall,
  backupApp,
  restoreBackup,
  donateApp,
}

enum TaskStatus {
  waiting,
  running,
  completed,
  failed,
  cancelled,
}

enum AdbCommandKind {
  connectTo,
  disconnect,
  launchApp,
  uninstallPackage,
  wirelessAdbEnable,
  wirelessAdbDisable,
  guardianPause,
  guardianResume,
  proximityEnable,
  proximityDisable,
  refreshDevice,
}

class AdbCommandCompletedEvent {
  final String commandKey;
  final AdbCommandKind commandType;
  final bool success;
  final String? error;
  const AdbCommandCompletedEvent({
    required this.commandKey,
    required this.commandType,
    required this.success,
    this.error,
  });
  static Stream<dynamic> get rustSignalStream => const Stream.empty();
}

sealed class ControllerStatus {
  const ControllerStatus();
}

class ControllerStatusActive extends ControllerStatus {
  const ControllerStatusActive();
}

class ControllerStatusDisabled extends ControllerStatus {
  const ControllerStatusDisabled();
}

class ControllerStatusSearching extends ControllerStatus {
  const ControllerStatusSearching();
}

class ControllerStatusInactive extends ControllerStatus {
  const ControllerStatusInactive();
}

class ControllerStatusUnknown extends ControllerStatus {
  final String value;
  const ControllerStatusUnknown(this.value);
}

class ControllerInfo {
  final ControllerStatus status;
  final int batteryLevel;
  const ControllerInfo({required this.status, required this.batteryLevel});
}

class ControllersInfo {
  final ControllerInfo? left;
  final ControllerInfo? right;
  const ControllersInfo({this.left, this.right});
}

class SpaceInfo {
  final Uint64 totalBytes;
  final Uint64 availableBytes;
  final Uint64 usedBytes;
  const SpaceInfo({
    required this.totalBytes,
    required this.availableBytes,
    required this.usedBytes,
  });
}

class InstalledPackage {
  final String packageName;
  final String label;
  final String versionName;
  final Uint64 versionCode;
  const InstalledPackage({
    required this.packageName,
    required this.label,
    required this.versionName,
    required this.versionCode,
  });
}

class AdbDevice {
  final String? name;
  final String serial;
  final String trueSerial;
  final bool isWireless;
  final bool? wirelessAdbEnabled;
  final String product;
  final int batteryLevel;
  final bool? isCharging;
  final ControllersInfo controllers;
  final SpaceInfo? spaceInfo;
  final bool? guardianPaused;
  final String? usbSpeed;
  final bool? storageConnected;
  final bool? proximityDisabled;
  final List<InstalledPackage> installedPackages;

  const AdbDevice({
    this.name,
    required this.serial,
    required this.trueSerial,
    required this.isWireless,
    this.wirelessAdbEnabled,
    required this.product,
    required this.batteryLevel,
    this.isCharging,
    this.controllers = const ControllersInfo(),
    this.spaceInfo,
    this.guardianPaused,
    this.usbSpeed,
    this.storageConnected,
    this.proximityDisabled,
    this.installedPackages = const [],
  });
}

class AdbDeviceBrief {
  final String serial;
  final String? name;
  final bool isWireless;
  final bool isAuthorized;
  const AdbDeviceBrief({
    required this.serial,
    this.name,
    required this.isWireless,
    this.isAuthorized = true,
  });
}

sealed class AdbState {
  const AdbState();
}

class AdbStateServerNotRunning extends AdbState {
  const AdbStateServerNotRunning();
}

class AdbStateServerStarting extends AdbState {
  const AdbStateServerStarting();
}

class AdbStateServerStartFailed extends AdbState {
  const AdbStateServerStartFailed();
}

class AdbStateNoDevices extends AdbState {
  const AdbStateNoDevices();
}

class AdbStateDevicesAvailable extends AdbState {
  final List<AdbDeviceBrief> value;
  const AdbStateDevicesAvailable(this.value);
}

class AdbStateDeviceUnauthorized extends AdbState {
  const AdbStateDeviceUnauthorized();
}

class AdbStateDeviceConnected extends AdbState {
  const AdbStateDeviceConnected();
}

class CloudAppPopularity {
  final int day1;
  final int day7;
  final int day30;
  const CloudAppPopularity({this.day1 = 0, this.day7 = 0, this.day30 = 0});
}

class CloudApp {
  final String appName;
  final String fullName;
  final String packageName;
  final String truePackageName;
  final int versionCode;
  final Uint64 size;
  final String lastUpdated;
  final CloudAppPopularity? popularity;

  const CloudApp({
    required this.appName,
    required this.fullName,
    required this.packageName,
    required this.truePackageName,
    required this.versionCode,
    required this.size,
    required this.lastUpdated,
    this.popularity,
  });
}

class AppDetails {
  final String? displayName;
  final String? description;
  final double? rating;
  final int? ratingCount;
  final String? oculusId;
  const AppDetails({
    this.displayName,
    this.description,
    this.rating,
    this.ratingCount,
    this.oculusId,
  });
}

class AppReview {
  final String? authorDisplayName;
  final String? authorAlias;
  final String? reviewTitle;
  final String? reviewDescription;
  final double? score;
  final String? date;
  final int? reviewHelpfulCount;
  final String? developerResponse;
  const AppReview({
    this.authorDisplayName,
    this.authorAlias,
    this.reviewTitle,
    this.reviewDescription,
    this.score,
    this.date,
    this.reviewHelpfulCount,
    this.developerResponse,
  });
}

class AppDetailsResponse {
  final String packageName;
  final AppDetails? details;
  final String? error;
  const AppDetailsResponse({required this.packageName, this.details, this.error});
  static Stream<dynamic> get rustSignalStream => const Stream.empty();
}

class AppReviewsResponse {
  final String appId;
  final int? total;
  final List<AppReview> reviews;
  final String? error;
  const AppReviewsResponse({
    required this.appId,
    this.total,
    this.reviews = const [],
    this.error,
  });
  static Stream<dynamic> get rustSignalStream => const Stream.empty();
}

class GetAppDetailsRequest {
  final String packageName;
  const GetAppDetailsRequest({required this.packageName});
  void sendSignalToRust() {}
}

class GetAppReviewsRequest {
  final String appId;
  final int limit;
  final int offset;
  final String sortBy;
  const GetAppReviewsRequest({
    required this.appId,
    required this.limit,
    required this.offset,
    required this.sortBy,
  });
  void sendSignalToRust() {}
}

class Settings {
  final String localeCode;
  final ThemePreference themePreference;
  final bool useSystemColor;
  final String seedColorKey;
  final NavigationRailLabelVisibility navigationRailLabelVisibility;
  final String startupPageKey;
  final ConnectionKind preferredConnectionType;
  final String downloadsLocation;
  final String backupsLocation;
  final String adbPath;
  final bool mdnsAutoConnect;
  final bool autoReinstallOnConflict;
  final bool autoBackupOnUninstall;
  final PopularityRange popularityRange;
  final DownloadCleanupPolicy cleanupPolicy;
  final DownloadCleanupTiming cleanupTiming;
  final DownloadMode downloadMode;
  final bool writeLegacyReleaseJson;
  final String rcloneRemoteName;
  final String bandwidthLimit;

  const Settings({
    this.localeCode = 'system',
    this.themePreference = ThemePreference.dark,
    this.useSystemColor = false,
    this.seedColorKey = 'deep_purple',
    this.navigationRailLabelVisibility = NavigationRailLabelVisibility.all,
    this.startupPageKey = 'home',
    this.preferredConnectionType = ConnectionKind.wireless,
    this.downloadsLocation = '',
    this.backupsLocation = '',
    this.adbPath = 'adb',
    this.mdnsAutoConnect = true,
    this.autoReinstallOnConflict = true,
    this.autoBackupOnUninstall = true,
    this.popularityRange = PopularityRange.day7,
    this.cleanupPolicy = DownloadCleanupPolicy.deleteAfterInstall,
    this.cleanupTiming = DownloadCleanupTiming.afterInstall,
    this.downloadMode = DownloadMode.staged,
    this.writeLegacyReleaseJson = false,
    this.rcloneRemoteName = '',
    this.bandwidthLimit = '',
  });
}

class TaskCancelRequest {
  final Uint64 taskId;
  const TaskCancelRequest({required this.taskId});
  void sendSignalToRust() {
    CompanionApi.instance.postJson('/api/v1/tasks/cancel', {
      'task_id': taskId.toInt(),
    });
  }
}

sealed class TaskVariant {
  const TaskVariant();
}

class TaskDownload extends TaskVariant {
  final String field0;
  final String field1;
  const TaskDownload({required this.field0, required this.field1});
}

class TaskDownloadInstall extends TaskVariant {
  final String fullName;
  final String truePackageName;
  final bool clearData;
  const TaskDownloadInstall({
    required this.fullName,
    required this.truePackageName,
    this.clearData = false,
  });
}

class TaskBackupApp extends TaskVariant {
  final String packageName;
  final String displayName;
  final bool backupApk;
  final bool backupData;
  final bool backupObb;
  final String? backupNameAppend;
  const TaskBackupApp({
    required this.packageName,
    required this.displayName,
    this.backupApk = true,
    this.backupData = true,
    this.backupObb = true,
    this.backupNameAppend,
  });
}

class TaskRequest {
  final TaskVariant task;
  const TaskRequest({required this.task});
  void sendSignalToRust() {
    switch (task) {
      case TaskDownload(:final field0, :final field1):
        CompanionApi.instance.postJson('/api/v1/apps/download', {
          'full_name': field0,
          'true_package_name': field1,
        });
      case TaskDownloadInstall(
          :final fullName,
          :final truePackageName,
          :final clearData
        ):
        CompanionApi.instance.postJson('/api/v1/apps/install', {
          'full_name': fullName,
          'true_package_name': truePackageName,
          'clear_data': clearData,
        });
      case TaskBackupApp(
          :final packageName,
          :final displayName,
          :final backupApk,
          :final backupData,
          :final backupObb,
          :final backupNameAppend
        ):
        CompanionApi.instance.postJson('/api/v1/backups/create', {
          'package_name': packageName,
          'display_name': displayName,
          'backup_apk': backupApk,
          'backup_data': backupData,
          'backup_obb': backupObb,
          if (backupNameAppend != null) 'suffix': backupNameAppend,
        });
    }
  }
}

class NativeCastingStats {
  final double fps;
  final int bufferedFrames;
  final int bufferAgeMs;
  final int latencyMs;
  const NativeCastingStats({
    this.fps = 0,
    this.bufferedFrames = 0,
    this.bufferAgeMs = 0,
    this.latencyMs = 0,
  });
}

enum NativeCastingState { idle, starting, streaming, reconnecting }

class RetryDownloaderInitRequest {
  const RetryDownloaderInitRequest();
  void sendSignalToRust() {}
}
