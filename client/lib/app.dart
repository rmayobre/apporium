import 'package:material_ui/material_ui.dart';

/// The root of the Apporium client.
class ApporiumApp extends StatelessWidget {
  const ApporiumApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Apporium',
      home: Scaffold(appBar: AppBar(title: const Text('Discover'))),
    );
  }
}
