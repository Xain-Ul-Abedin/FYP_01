import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncra_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:syncra_mobile/features/auth/presentation/screens/login_screen.dart';
import 'package:syncra_mobile/features/auth/presentation/screens/register_screen.dart';
import 'package:syncra_mobile/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:syncra_mobile/features/auth/presentation/screens/otp_verification_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget createTestWidget(Widget child, [SharedPreferences? prefs]) {
    return ProviderScope(
      overrides: [
        if (prefs != null) sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: MaterialApp(
        home: child,
      ),
    );
  }

  group('Auth Screen Widget Tests', () {
    testWidgets('LoginScreen renders fields, quick demo, and action buttons', (WidgetTester tester) async {
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(createTestWidget(const LoginScreen(), prefs));
      await tester.pumpAndSettle();

      expect(find.text('Welcome Back'), findsOneWidget);
      expect(find.text('Student / Academic Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
      expect(find.text('Forgot password?'), findsOneWidget);
      expect(find.text('Continue as Guest'), findsOneWidget);
      expect(find.text('Register Now'), findsOneWidget);
    });

    testWidgets('RegisterScreen renders 3-step wizard and security step fields', (WidgetTester tester) async {
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(createTestWidget(const RegisterScreen(), prefs));
      await tester.pumpAndSettle();

      expect(find.text('Student Registration'), findsOneWidget);
      expect(find.text('1. Security'), findsOneWidget);
      expect(find.text('2. Academic'), findsOneWidget);
      expect(find.text('3. Personal'), findsOneWidget);
      expect(find.text('Create Security Credentials'), findsOneWidget);
      expect(find.text('Academic Email Address *'), findsOneWidget);
      expect(find.text('Master Password *'), findsOneWidget);
      expect(find.text('Confirm Master Password *'), findsOneWidget);
      expect(find.text('Next: Academic Identity'), findsOneWidget);
      expect(find.text('Log in'), findsOneWidget);
    });

    testWidgets('ForgotPasswordScreen renders email recovery flow', (WidgetTester tester) async {
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(createTestWidget(const ForgotPasswordScreen(), prefs));
      await tester.pumpAndSettle();

      expect(find.text('Reset Password'), findsOneWidget);
      expect(find.text('Forgot Your Password?'), findsOneWidget);
      expect(find.text('Academic Email'), findsOneWidget);
      expect(find.text('Send Reset Code'), findsOneWidget);
    });

    testWidgets('OtpVerificationScreen renders 6 pin input boxes and countdown timer', (WidgetTester tester) async {
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        createTestWidget(
          const OtpVerificationScreen(email: '24-st-038@ptut.edu.pk', studentName: 'Zain-Ul-Abedin'),
          prefs,
        ),
      );
      await tester.pump();

      expect(find.text('Email Verification'), findsOneWidget);
      expect(find.text('Enter Verification Code'), findsOneWidget);
      expect(find.textContaining('24-st-038@ptut.edu.pk'), findsOneWidget);
      expect(find.text('Verify & Complete'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(6));
    });
  });
}
