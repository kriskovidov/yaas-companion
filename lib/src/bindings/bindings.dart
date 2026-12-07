import 'dart:async';
import '../../services/companion_api.dart';
import '../../utils/rinf_stub.dart';
import 'signals/signals.dart';
export '../../utils/rinf_stub.dart';
export 'signals/signals.dart';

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
  static Stream<RustSignalPack<AdbCommandCompletedEvent>>
      get rustSignalStream => const Stream.empty();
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
  final Uint64 total;
  final Uint64 available;
  final Uint64 used;
  const SpaceInfo({
    required this.total,
    required this.available,
    required this.used,
  });
  Uint64 get totalBytes => total;
  Uint64 get availableBytes => available;
  Uint64 get usedBytes => used;
}

class AppSize {
  final Uint64 app;
  final Uint64 data;
  final Uint64 cache;
  const AppSize({
    required this.app,
    required this.data,
    required this.cache,
  });
  Uint64 get total => Uint64.fromBigInt(
      app.toBigInt() + data.toBigInt() + cache.toBigInt());
}

class InstalledPackage {
  final String packageName;
  final String label;
  final String versionName;
  final Uint64 versionCode;
  final AppSize size;
  final bool vr;
  final bool system;
  final bool launchable;
  const InstalledPackage({
    required this.packageName,
    required this.label,
    required this.versionName,
    required this.versionCode,
    this.size = const AppSize(
      app: Uint64.zero,
      data: Uint64.zero,
      cache: Uint64.zero,
    ),
    this.vr = true,
    this.system = false,
    this.launchable = true,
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
  final String? trueSerial;
  final String? name;
  final bool isWireless;
  final bool isAuthorized;
  final AdbBriefState state;
  const AdbDeviceBrief({
    required this.serial,
    this.trueSerial,
    this.name,
    required this.isWireless,
    this.isAuthorized = true,
    this.state = AdbBriefState.device,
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

class Popularity {
  final int day1;
  final int day7;
  final int day30;
  const Popularity({this.day1 = 0, this.day7 = 0, this.day30 = 0});
}

class CloudApp {
  final String appName;
  final String fullName;
  final String packageName;
  final String truePackageName;
  final int versionCode;
  final Uint64 size;
  final String lastUpdated;
  final Popularity? popularity;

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

class AppDetailsResponse {
  final String packageName;
  final String appId;
  final String? displayName;
  final String? description;
  final double? ratingAverage;
  final int? ratingCount;
  final bool notFound;
  final String? error;
  const AppDetailsResponse({
    required this.packageName,
    this.appId = '',
    this.displayName,
    this.description,
    this.ratingAverage,
    this.ratingCount,
    this.notFound = true,
    this.error,
  });
  static final StreamController<RustSignalPack<AppDetailsResponse>> _controller =
      StreamController<RustSignalPack<AppDetailsResponse>>.broadcast();
  static Stream<RustSignalPack<AppDetailsResponse>> get rustSignalStream =>
      _controller.stream;

  static void emit(AppDetailsResponse msg) {
    _controller.add(RustSignalPack(msg));
  }
}

class DeveloperResponse {
  final String body;
  final int? date;
  const DeveloperResponse({required this.body, this.date});
}

class AppReview {
  final String? authorDisplayName;
  final String? authorAlias;
  final String? reviewTitle;
  final String? reviewDescription;
  final double? score;
  final String? date;
  final int? reviewHelpfulCount;
  final DeveloperResponse? developerResponse;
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
  static final StreamController<RustSignalPack<AppReviewsResponse>> _controller =
      StreamController<RustSignalPack<AppReviewsResponse>>.broadcast();
  static Stream<RustSignalPack<AppReviewsResponse>> get rustSignalStream =>
      _controller.stream;

  static void emit(AppReviewsResponse msg) {
    _controller.add(RustSignalPack(msg));
  }
}

class GetAppDetailsRequest {
  final String packageName;
  const GetAppDetailsRequest({required this.packageName});
  void sendSignalToRust() {
    unawaited(_fetch());
  }

  Future<void> _fetch() async {
    try {
      final encoded = Uri.encodeQueryComponent(packageName);
      final data =
          await CompanionApi.instance.getJson('/api/v1/apps/details?package_name=$encoded');
      AppDetailsResponse.emit(AppDetailsResponse(
        packageName: data['package_name']?.toString() ?? packageName,
        appId: data['app_id']?.toString() ?? '',
        displayName: data['display_name']?.toString(),
        description: data['description']?.toString(),
        ratingAverage: (data['rating_average'] as num?)?.toDouble(),
        ratingCount: (data['rating_count'] as num?)?.toInt(),
        notFound: data['not_found'] == true,
        error: data['error']?.toString(),
      ));
    } catch (e) {
      AppDetailsResponse.emit(AppDetailsResponse(
        packageName: packageName,
        notFound: true,
        error: e.toString(),
      ));
    }
  }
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
  void sendSignalToRust() {
    unawaited(_fetch());
  }

  Future<void> _fetch() async {
    try {
      final encodedId = Uri.encodeQueryComponent(appId);
      final encodedSort = Uri.encodeQueryComponent(sortBy);
      final data = await CompanionApi.instance.getJson(
          '/api/v1/apps/reviews?app_id=$encodedId&limit=$limit&offset=$offset&sort_by=$encodedSort');
      final rawReviews = (data['reviews'] as List?) ?? const [];
      final reviews = rawReviews.whereType<Map<String, dynamic>>().map((r) {
        final devMap = r['developer_response'] as Map<String, dynamic>?;
        return AppReview(
          authorDisplayName: r['author_display_name']?.toString(),
          authorAlias: r['author_alias']?.toString(),
          reviewTitle: r['review_title']?.toString(),
          reviewDescription: r['review_description']?.toString(),
          score: (r['score'] as num?)?.toDouble(),
          date: r['date']?.toString(),
          reviewHelpfulCount: (r['review_helpful_count'] as num?)?.toInt(),
          developerResponse: devMap == null
              ? null
              : DeveloperResponse(
                  body: devMap['body']?.toString() ?? '',
                  date: (devMap['date'] as num?)?.toInt(),
                ),
        );
      }).toList();
      AppReviewsResponse.emit(AppReviewsResponse(
        appId: data['app_id']?.toString() ?? appId,
        total: (data['total'] as num?)?.toInt(),
        reviews: reviews,
        error: data['error']?.toString(),
      ));
    } catch (e) {
      AppReviewsResponse.emit(AppReviewsResponse(
        appId: appId,
        error: e.toString(),
      ));
    }
  }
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

class TaskInstallLocalApp extends TaskVariant {
  final String value;
  const TaskInstallLocalApp({required this.value});
}

class TaskInstallApk extends TaskVariant {
  final String value;
  const TaskInstallApk({required this.value});
}

class TaskRestoreBackup extends TaskVariant {
  final String value;
  const TaskRestoreBackup({required this.value});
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
      default:
        break;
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
