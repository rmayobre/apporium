/// The Apporium server.
library;

import 'package:apporium_shared/apporium_shared.dart';

export 'src/accounts.dart' show Refused;
export 'src/backups.dart' show Backups, backupBeforeUpgrade;
export 'src/catalog/catalog.dart';
export 'src/config.dart';
export 'src/database.dart'
    show Listing, Provider, Release, ReleaseFile, Repository, Suggestion;
export 'src/passwords.dart';
export 'src/providers/provider.dart';
export 'src/server.dart';

/// What the server prints when it starts.
String startupMessage() => 'Apporium server $apporiumVersion';
