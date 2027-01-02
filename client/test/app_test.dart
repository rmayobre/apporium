import 'package:apporium_client/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('opens on Discover', (tester) async {
    await tester.pumpWidget(const ApporiumApp());
    expect(find.text('Discover'), findsOneWidget);
  });
}
