import 'package:package_info_plus/package_info_plus.dart';

class AppInfo {
  AppInfo._();

  static PackageInfo? _info;
  static Future<PackageInfo>? _loading;

  /// concurrent/repeated calls share the same single platform call.
  static Future<PackageInfo> load() {
    return _loading ??= PackageInfo.fromPlatform().then((value) {
      _info = value;
      return value;
    });
  }

  /// Synchronous access after load() has completed.
  static PackageInfo get info {
    final value = _info;
    if (value == null) {
      throw StateError('AppInfo.load() must be awaited before using AppInfo.');
    }
    return value;
  }

  static String get version => info.version;
  static String get buildNumberString => info.buildNumber;

  /// Build number as int (0 if it can't be parsed, e.g. empty on some platforms).
  static int get buildNumber => int.tryParse(info.buildNumber) ?? 0;
}
