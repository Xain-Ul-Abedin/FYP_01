import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syncra_mobile/main.dart';

void main() {
  testWidgets('SyncraApp renders dashboard and brand title', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: SyncraApp(),
      ),
    );

    expect(find.text('Syncra'), findsOneWidget);
    expect(find.text('DAILY VELOCITY'), findsOneWidget);
    expect(find.text('4 of 5 Habits Done'), findsOneWidget);
    expect(find.text('TODAYS FOCUS'), findsOneWidget);
  });
}
