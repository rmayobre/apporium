/// The Apporium server.
library;

import 'package:apporium_shared/apporium_shared.dart';

export 'src/backups.dart' show Backups, backupBeforeUpgrade;
export 'src/config.dart';
export 'src/passwords.dart';
export 'src/server.dart';

/// What the server prints when it starts.
String startupMessage() => 'Apporium server $apporiumVersion';
