import 'package:apporium_shared/apporium_shared.dart';
import 'package:flutter/foundation.dart';

/// The kind of device the client runs on.
enum Device {
  android,
  ios,
  other;

  /// In a browser, the platform is that of the device the browser runs on.
  static Device get current => switch (defaultTargetPlatform) {
    TargetPlatform.android => android,
    TargetPlatform.iOS => ios,
    _ => other,
  };

  /// Web apps work everywhere. Android files work on Android.
  bool runs(CatalogApp app) =>
      app.webUrl != null || (this == android && app.appId != null);
}
