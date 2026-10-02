import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syncra_mobile/features/auth/presentation/screens/login_screen.dart';
import 'package:syncra_mobile/features/auth/presentation/screens/register_screen.dart';
import 'package:syncra_mobile/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:syncra_mobile/features/auth/presentation/screens/otp_verification_screen.dart';

void main() {
  group('Auth Screen Widget Tests', () {
    testWidgets('LoginScreen renders fields and action buttons', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: LoginScreen(),
          ),
        ),
      );

      expect(find.text('Welcome Back'), findsOneWidget);
      expect(find.text('STUDENT EMAIL'), findsOneWidget);
      expect(find.text('PASSWORD'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
      expect(find.text('Sign In with 6-Digit Email Code'), findsOneWidget);
      expect(find.text('Continue as Guest'), findsOneWidget);
      expect(find.text('Sign Up'), findsOneWidget);
    });

    testWidgets('RegisterScreen renders all profile and credential fields', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: RegisterScreen(),
          ),
        ),
      );

      expect(find.text('Join Syncra'), findsOneWidget);
      expect(find.text('FULL NAME'), findsOneWidget);
      expect(find.text('OFFICIAL STUDENT EMAIL'), findsOneWidget);
      expect(find.text('ROLL NUMBER / STUDENT ID'), findsOneWidget);
      expect(find.text('UNIVERSITY / INSTITUTION'), findsOneWidget);
      expect(find.text('ACADEMIC MAJOR'), findsOneWidget);
      expect(find.text('PASSWORD'), findsOneWidget);
      expect(find.text('Create Account & Verify'), findsOneWidget);
    });

    testWidgets('ForgotPasswordScreen renders reset steps', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ForgotPasswordScreen(),
          ),
        ),
      );

      expect(find.text('Reset Password'), findsOneWidget);
      expect(find.text('OFFICIAL STUDENT EMAIL'), findsOneWidget);
      expect(find.text('6-DIGIT RESET CODE'), findsOneWidget);
      expect(find.text('NEW PASSWORD'), findsOneWidget);
      expect(find.text('Update Password & Sign In'), findsOneWidget);
    });

    testWidgets('OtpVerificationScreen renders 6 pin boxes and resend button', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: OtpVerificationScreen(email: '24-st-038@students.ptut.edu.pk'),
          ),
        ),
      );

      expect(find.text('Enter 6-Digit Code'), findsOneWidget);
      expect(find.textContaining('24-st-038@students.ptut.edu.pk'), findsOneWidget);
      expect(find.text('Resend Code'), findsOneWidget);
      expect(find.text('Verify and Continue'), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(6));
    });
  });
}
