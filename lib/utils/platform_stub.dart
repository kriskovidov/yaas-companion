class Platform {
  Platform._();
  static bool get isAndroid => false;
  static bool get isWindows => false;
  static bool get isLinux => false;
  static bool get isMacOS => false;
  static bool get isFuchsia => false;
  static String get operatingSystem => 'web';
}

class File {
  final String path;
  File(this.path);
  bool existsSync() => false;
  Future<bool> exists() async => false;
  Future<String> readAsString() async => '';
}

class Process {
  static Future<dynamic> run(String exe, List<String> args) async => null;
}
