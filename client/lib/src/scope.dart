import 'package:flutter/widgets.dart';

import 'catalog.dart';
import 'device.dart';
import 'servers.dart';

/// Shares the client's state down the widget tree (spec 002).
class Scope extends InheritedWidget {
  const Scope({
    super.key,
    required this.servers,
    required this.catalog,
    required this.device,
    required this.openLink,
    required super.child,
  });

  final Servers servers;
  final Catalog catalog;
  final Device device;
  final Future<void> Function(Uri) openLink;

  static Scope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Scope>()!;

  @override
  bool updateShouldNotify(Scope oldWidget) => false;
}
