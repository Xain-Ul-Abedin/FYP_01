import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syncra_mobile/main.dart';

void main() {
  testWidgets('SyncraApp renders WelcomeScreen with Start CTA and Brand Title', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: SyncraApp(),
      ),
    );

    expect(find.text('Syncra'), findsOneWidget);
    expect(find.text("Let's Start"), findsOneWidget);
    expect(find.text('Continue as Guest'), findsOneWidget);
  });
}
