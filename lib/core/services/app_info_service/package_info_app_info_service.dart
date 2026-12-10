import 'package:package_info_plus/package_info_plus.dart';

import 'base_app_info_service.dart';

/// [BaseAppInfoService] backed by `package_info_plus`. Reads the platform
/// info once in [init]; the values never change while the app runs.
class PackageInfoAppInfoService implements BaseAppInfoService {
  late final String _version;
  late final String _packageName;

  @override
  String get version => _version;

  @override
  String get packageName => _packageName;

  Future<PackageInfoAppInfoService> init() async {
    final info = await PackageInfo.fromPlatform();
    _version = info.version;
    _packageName = info.packageName;
    return this;
  }
}
