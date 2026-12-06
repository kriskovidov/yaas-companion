import 'package:flutter/material.dart';
import '../src/bindings/bindings.dart';

class SettingsState extends ChangeNotifier {
  Settings _settings = const Settings();
  final Set<String> _favorites = {};

  Settings get settings => _settings;
  bool get isLoading => false;
  String? get error => null;
  bool get isDownloaderAvailable => true;
  bool get isDownloaderInitializing => false;
  bool get isDownloaderInitDownloadActive => false;
  double? get downloaderInitProgress => null;
  String? get downloaderError => null;
  bool get downloaderNeedsSetup => false;
  bool get downloaderSupportsRemoteSelection => false;
  List<String> get rcloneRemotes => const [];
  PopularityRange get popularityRange => _settings.popularityRange;
  Set<String> get favoritePackages => _favorites;
  bool isFavorite(String pkg) => _favorites.contains(pkg);

  void toggleFavorite(String pkg, {bool? value}) {
    final next = value ?? !_favorites.contains(pkg);
    if (next) {
      _favorites.add(pkg);
    } else {
      _favorites.remove(pkg);
    }
    notifyListeners();
  }

  void addFavoritesBulk(Iterable<String> pkgs) {
    _favorites.addAll(pkgs);
    notifyListeners();
  }

  void removeFavoritesBulk(Iterable<String> pkgs) {
    _favorites.removeAll(pkgs);
    notifyListeners();
  }

  void setPopularityRange(PopularityRange range) {
    _settings = Settings(
      localeCode: _settings.localeCode,
      themePreference: _settings.themePreference,
      useSystemColor: _settings.useSystemColor,
      seedColorKey: _settings.seedColorKey,
      navigationRailLabelVisibility: _settings.navigationRailLabelVisibility,
      startupPageKey: _settings.startupPageKey,
      preferredConnectionType: _settings.preferredConnectionType,
      downloadsLocation: _settings.downloadsLocation,
      backupsLocation: _settings.backupsLocation,
      adbPath: _settings.adbPath,
      mdnsAutoConnect: _settings.mdnsAutoConnect,
      autoReinstallOnConflict: _settings.autoReinstallOnConflict,
      autoBackupOnUninstall: _settings.autoBackupOnUninstall,
      popularityRange: range,
      cleanupPolicy: _settings.cleanupPolicy,
      cleanupTiming: _settings.cleanupTiming,
      downloadMode: _settings.downloadMode,
      writeLegacyReleaseJson: _settings.writeLegacyReleaseJson,
      rcloneRemoteName: _settings.rcloneRemoteName,
      bandwidthLimit: _settings.bandwidthLimit,
    );
    notifyListeners();
  }

  void setRcloneRemoteName(String name) {}
}
