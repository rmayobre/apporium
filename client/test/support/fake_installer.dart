import 'package:apporium_client/src/install/installer.dart';

/// Stands in for Android.
class FakeInstaller implements Installer {
  var info = const DeviceInfo(sdk: 34, abis: ['arm64-v8a'], cache: '/tmp');
  final packages = <String, InstalledPackage>{};
  bool allowed = true;

  /// What the next install answers.
  InstallResult result = const InstallResult.success();

  /// What an app becomes once installed.
  InstalledPackage Function(String appId)? becomes;

  final calls = <String>[];

  @override
  Future<DeviceInfo> device() async => info;

  @override
  Future<InstalledPackage?> installed(String appId) async => packages[appId];

  @override
  Future<bool> canInstall() async => allowed;

  @override
  Future<void> openInstallSettings() async => calls.add('settings');

  @override
  Future<InstallResult> install(String path, String appId) async {
    calls.add('install $appId');
    if (result.ok) packages[appId] = becomes!(appId);
    return result;
  }

  @override
  Future<void> launch(String appId) async => calls.add('launch $appId');

  @override
  Future<void> uninstall(String appId) async {
    calls.add('uninstall $appId');
    packages.remove(appId);
  }
}

InstalledPackage package({
  int version = 1,
  String certificate = '',
  List<String> permissions = const [],
}) => InstalledPackage(
  versionCode: version,
  versionName: '$version',
  permissions: permissions,
  certificates: [certificate.isEmpty ? 'cd' * 32 : certificate],
);
