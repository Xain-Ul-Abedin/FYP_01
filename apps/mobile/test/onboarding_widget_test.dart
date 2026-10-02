import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syncra_mobile/features/onboarding/presentation/screens/onboarding_carousel_screen.dart';
import 'package:syncra_mobile/features/onboarding/presentation/screens/welcome_screen.dart';

void main() {
  group('Onboarding Presentation Tests', () {
    testWidgets('WelcomeScreen renders hero botanical art, brand title, and action CTAs', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: WelcomeScreen(),
          ),
        ),
      );

      expect(find.text('Syncra'), findsOneWidget);
      expect(find.text("Let's Start"), findsOneWidget);
      expect(find.text('Continue as Guest'), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets('OnboardingCarouselScreen renders slides, progress indicators, and theme toggle', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: OnboardingCarouselScreen(),
          ),
        ),
      );

      // Slide 1
      expect(find.text('DAILY VELOCITY'), findsOneWidget);
      expect(find.text('Build Lasting Study Habits'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);

      // Verify theme toggle button
      final themeToggleFinder = find.byType(IconButton).at(1);
      expect(themeToggleFinder, findsOneWidget);

      // Navigate to Slide 2
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(find.text('TIMETABLE RADAR'), findsOneWidget);
      expect(find.text('Defend Your 75% Attendance'), findsOneWidget);

      // Navigate to Slide 3
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(find.text('TEAM CONTRACTS'), findsOneWidget);
      expect(find.text('Sync with Your Study Squad'), findsOneWidget);
      expect(find.text('Get Started'), findsOneWidget);
    });
  });
}
