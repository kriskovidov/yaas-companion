class AndroidService {
  AndroidService._();
  static String? activeUsbBridgeAddress;
  static Future<Map<String, dynamic>> connectAdb(String target) async =>
      {'success': false, 'error': 'Web mode'};
  static Future<Map<String, dynamic>> pairAdb(
          String target, String code) async =>
      {'success': false, 'error': 'Web mode'};
  static Future<List<Map<String, dynamic>>> discoverNetworkQuests(
          {int timeoutMs = 2600}) async =>
      const [];
  static Future<List<Map<String, dynamic>>> listUsbAdbDevices() async =>
      const [];
  static void setUsbHotplugListener(
      void Function(List<Map<String, dynamic>>)? listener) {}
  static Future<Map<String, dynamic>> connectUsbAdb(
          [String? deviceName]) async =>
      {'success': false, 'error': 'Web mode'};
}
