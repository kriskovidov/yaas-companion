import 'package:flutter/material.dart';
import '../src/bindings/bindings.dart';

class SettingsState extends ChangeNotifier {
  final Settings _settings = const Settings();
  final Set<String> _favorites = {};

  Settings get settings => _settings;
  bool get isLoading => false;
  String? get error => null;
  bool get isDownloaderAvailable => true;
  bool get isDownloaderInitializing => false;
  bool get isDownloaderInitDownloadActive => false;
  double? get downloaderInitProgress => null;
  String? get downloaderError => null;
  PopularityRange get popularityRange => _settings.popularityRange;
  Set<String> get favoritePackages => _favorites;
  bool isFavorite(String pkg) => _favorites.contains(pkg);

  void toggleFavorite(String pkg) {
    if (!_favorites.add(pkg)) {
      _favorites.remove(pkg);
    }
    notifyListeners();
  }
}
