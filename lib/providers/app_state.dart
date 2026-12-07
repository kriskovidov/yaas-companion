import 'package:flutter/material.dart';

class AppState extends ChangeNotifier {
  bool Function()? onBackPressed;
  String? panicMessage;
  String? activeBackupName;

  String downloadSearchQuery = '';
  String downloadSortKey = 'name';
  bool downloadSortAscending = true;
  String downloadSearchSortKey = 'relevance';
  bool downloadSearchSortAscending = true;
  bool downloadShowCheckboxes = false;
  bool downloadShowOnlySelected = false;
  final Set<String> downloadSelectedFullNames = {};
  double downloadScrollOffset = 0;

  int manageAppsCategoryIndex = 0;
  String manageAppsSortKey = 'name';
  bool manageAppsSortAscending = true;
  bool manageAppsUpdatesFirst = false;
  final Map<int, double> _manageScrollOffsets = {};

  void setActiveBackupName(String? name) {
    activeBackupName = name;
    notifyListeners();
  }

  void setDownloadSearchQuery(String v) => downloadSearchQuery = v;
  void setDownloadSort(String key, bool asc) {
    downloadSortKey = key;
    downloadSortAscending = asc;
  }

  void setDownloadSearchSort(String key, bool asc) {
    downloadSearchSortKey = key;
    downloadSearchSortAscending = asc;
  }

  void setDownloadShowCheckboxes(bool v) => downloadShowCheckboxes = v;
  void setDownloadShowOnlySelected(bool v) => downloadShowOnlySelected = v;
  void setDownloadSelectedFullNames(Set<String> v) {
    downloadSelectedFullNames
      ..clear()
      ..addAll(v);
  }

  void setDownloadScrollOffset(double v) => downloadScrollOffset = v;

  void setManageAppsCategoryIndex(int v) => manageAppsCategoryIndex = v;
  void setManageAppsSort(String key, bool asc) {
    manageAppsSortKey = key;
    manageAppsSortAscending = asc;
  }

  void setManageAppsUpdatesFirst(bool v) => manageAppsUpdatesFirst = v;
  double getManageScrollOffset(int idx) => _manageScrollOffsets[idx] ?? 0;
  void setManageScrollOffset(int idx, double v) =>
      _manageScrollOffsets[idx] = v;
}
