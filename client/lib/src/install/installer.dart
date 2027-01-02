import 'package:flutter/services.dart';

/// What the phone can run.
class DeviceInfo {
  const DeviceInfo({
    required this.sdk,
    required this.abis,
    required this.cache,
  });

  /// The Android API level.
  final int sdk;

  /// Processor types, the preferred one first.
  final List<String> abis;

  /// A folder for downloads.
  final String cache;
}

class InstalledPackage {
  const InstalledPackage({
    required this.versionCode,
    required this.versionName,
    required this.permissions,
    required this.certificates,
  });

  final int versionCode;
  final String versionName;
  final List<String> permissions;

  /// SHA-256 digests of the signing certificates.
  final List<String> certificates;
}

class InstallResult {
  const InstallResult.success() : problem = null;
  const InstallResult.failed(String this.problem);

  /// What to tell the person. Empty if they cancelled.
  final String? problem;
  bool get ok => problem == null;
}

/// What only Android can do (spec 008).
abstract class Installer {
  Future<DeviceInfo> device();
  Future<InstalledPackage?> installed(String appId);

  /// Whether the person has allowed Apporium to install apps.
  Future<bool> canInstall();
  Future<void> openInstallSettings();

  /// Installs the file at [path], which must be the package [appId].
  Future<InstallResult> install(String path, String appId);
  Future<void> launch(String appId);

  /// Asks Android to remove the app. Returns once the person has answered.
  Future<void> uninstall(String appId);
}

class AndroidInstaller implements Installer {
  static const _channel = MethodChannel('apporium/installer');

  Future<Map<String, Object?>?> _map(String method, [Object? arguments]) =>
      _channel.invokeMapMethod<String, Object?>(method, arguments);

  static List<String> _strings(Object? value) =>
      (value! as List<Object?>).cast<String>();

  @override
  Future<DeviceInfo> device() async {
    final map = (await _map('device'))!;
    return DeviceInfo(
      sdk: map['sdk']! as int,
      abis: _strings(map['abis']),
      cache: map['cache']! as String,
    );
  }

  @override
  Future<InstalledPackage?> installed(String appId) async {
    final map = await _map('installed', appId);
    return map == null
        ? null
        : InstalledPackage(
            versionCode: map['versionCode']! as int,
            versionName: map['versionName']! as String,
            permissions: _strings(map['permissions']),
            certificates: _strings(map['certificates']),
          );
  }

  @override
  Future<bool> canInstall() async =>
      await _channel.invokeMethod<bool>('canInstall') ?? false;

  @override
  Future<void> openInstallSettings() =>
      _channel.invokeMethod('openInstallSettings');

  @override
  Future<InstallResult> install(String path, String appId) async {
    final problem = await _channel.invokeMethod<String>('install', {
      'path': path,
      'appId': appId,
    });
    return problem == null
        ? const InstallResult.success()
        : InstallResult.failed(problem);
  }

  @override
  Future<void> launch(String appId) => _channel.invokeMethod('launch', appId);

  @override
  Future<void> uninstall(String appId) =>
      _channel.invokeMethod('uninstall', appId);
}
