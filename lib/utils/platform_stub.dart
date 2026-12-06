class Platform {
  Platform._();
  static bool get isAndroid => false;
  static bool get isWindows => false;
  static bool get isLinux => false;
  static bool get isMacOS => false;
  static bool get isFuchsia => false;
  static String get operatingSystem => 'web';
  static String get pathSeparator => '/';
  static Map<String, String> get environment => const {};
}

class File {
  final String path;
  File(this.path);
  bool existsSync() => false;
  Future<bool> exists() async => false;
  Future<String> readAsString() async => '';
  Future<List<String>> readAsLines() async => const [];
  int lengthSync() => 0;
}

class Directory {
  final String path;
  Directory(this.path);
  bool existsSync() => false;
  void createSync({bool recursive = false}) {}
  List<dynamic> listSync({bool recursive = false}) => const [];
}

class Process {
  static Future<dynamic> run(String exe, List<String> args) async => null;
}
