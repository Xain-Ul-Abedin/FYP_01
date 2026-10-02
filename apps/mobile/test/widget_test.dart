import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncra_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:syncra_mobile/main.dart';

void main() {
  testWidgets('SyncraApp renders WelcomeScreen with Start CTA and Brand Title', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const SyncraApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Syncra'), findsOneWidget);
    expect(find.text("Let's Start"), findsOneWidget);
    expect(find.text('Continue as Guest'), findsOneWidget);
  });
}
