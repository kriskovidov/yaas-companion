import 'package:flutter/foundation.dart';
import '../services/companion_api.dart';
import '../src/bindings/bindings.dart';

class CloudAppsState extends ChangeNotifier {
  List<CloudApp> _apps = const [];
  bool _isLoading = false;
  String? _error;

  List<CloudApp> get apps => _apps;
  bool get isLoading => _isLoading;
  bool get isLoadingSlow => false;
  String? get error => _error;
  String? get mediaCacheDir => null;

  List<CloudApp> matchingAppsForPackage(String packageName) =>
      _apps.where((a) => a.truePackageName == packageName).toList();

  CloudApp? newestAppForPackage(String packageName) {
    final matches = matchingAppsForPackage(packageName);
    if (matches.isEmpty) return null;
    matches.sort((a, b) => b.versionCode.compareTo(a.versionCode));
    return matches.first;
  }

  String thumbnailUrlFor(String packageName) {
    return 'https://webdav.5698452.xyz/media/thumbnails/$packageName.jpg';
  }

  String trailerUrlFor(String packageName) {
    return 'https://webdav.5698452.xyz/media/videos/$packageName.mp4';
  }

  void updateFromApi(Map<String, dynamic> data) {
    _isLoading = data['is_loading'] == true;
    _error = data['error']?.toString();
    final raw = (data['apps'] as List?) ?? const [];
    _apps = raw.whereType<Map<String, dynamic>>().map((a) {
      return CloudApp(
        appName: a['app_name']?.toString() ?? '',
        fullName: a['full_name']?.toString() ?? '',
        packageName: a['package_name']?.toString() ?? '',
        truePackageName: a['true_package_name']?.toString() ?? '',
        versionCode: (a['version_code'] as num?)?.toInt() ?? 0,
        size: Uint64.fromInt((a['size'] as num?)?.toInt() ?? 0),
        lastUpdated: a['last_updated']?.toString() ?? '',
      );
    }).toList();
    notifyListeners();
  }

  Future<void> refresh() async {
    _isLoading = true;
    notifyListeners();
    try {
      await CompanionApi.instance.postJson('/api/v1/apps/cloud/refresh');
      await Future.delayed(const Duration(seconds: 1));
      final res = await CompanionApi.instance.getJson('/api/v1/apps/cloud');
      updateFromApi(res);
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
    }
  }
}
