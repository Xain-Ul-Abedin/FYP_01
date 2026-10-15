import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncra_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:syncra_mobile/features/profile/presentation/providers/profile_provider.dart';
import 'package:syncra_mobile/features/profile/presentation/screens/profile_screen.dart';
import 'package:syncra_mobile/features/profile/presentation/widgets/avatar_picker_sheet.dart';
import 'package:syncra_mobile/features/profile/presentation/widgets/change_password_sheet.dart';
import 'package:syncra_mobile/features/profile/presentation/widgets/delete_account_dialog.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Profile Module Widget Tests', () {
    testWidgets('ProfileScreen renders student identity and credentials',
        (WidgetTester tester) async {
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            profileControllerProvider.overrideWith((ref) {
              final controller = ProfileController(
                getProfileUseCase: ref.watch(getProfileUseCaseProvider),
                updateProfileUseCase: ref.watch(updateProfileUseCaseProvider),
                updateAvatarUseCase: ref.watch(updateAvatarUseCaseProvider),
                changePasswordUseCase: ref.watch(changePasswordUseCaseProvider),
                updatePreferencesUseCase: ref.watch(updatePreferencesUseCaseProvider),
                deleteAccountUseCase: ref.watch(deleteAccountUseCaseProvider),
              );
              controller.loadProfile(userId: 'usr_ptut_042');
              return controller;
            }),
          ],
          child: const MaterialApp(
            home: ProfileScreen(),
          ),
        ),
      );

      // Wait for initial load
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(find.text('Student Profile'), findsOneWidget);
      expect(find.text('Academic credentials and preferences'), findsOneWidget);
      expect(find.text('Zain Ul Abedin'), findsOneWidget);
      expect(find.text('f21-bse-042@ptut.edu.pk'), findsOneWidget);
      expect(find.text('Verified Student Profile'), findsOneWidget);
      expect(find.text('Focus Hours'), findsOneWidget);
      expect(find.text('Sparks'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);
      expect(find.text('Account Security'), findsOneWidget);
      expect(find.text('Change Password'), findsOneWidget);
      expect(find.text('Preferences & Feedback'), findsOneWidget);
      expect(find.text('Sound Effects'), findsOneWidget);
      expect(find.text('Haptic Vibration'), findsOneWidget);
      expect(find.text('Sign Out'), findsOneWidget);
      expect(find.text('Delete Student Account'), findsOneWidget);
    });

    testWidgets('AvatarPickerSheet renders preset badges and upload action',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AvatarPickerSheet(
              currentPresetId: 'preset_botanical',
              currentAvatarUrl: '',
              studentName: 'Zain Ul Abedin',
              onSelectPreset: (_) {},
              onCustomImageSelected: (_) {},
              onResetAvatar: () {},
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Customize Avatar'), findsOneWidget);
      expect(find.text('Botanical Scholar'), findsOneWidget);
      expect(find.text('Code Architect'), findsOneWidget);
      expect(find.text('Logic & Systems'), findsOneWidget);
      expect(find.text('Creative Design'), findsOneWidget);
      expect(find.text('Upload from Device Gallery'), findsOneWidget);
    });

    testWidgets('ChangePasswordSheet renders password input fields',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ChangePasswordSheet(
              onChangePassword: ({
                required currentPassword,
                required newPassword,
              }) async =>
                  true,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Change Account Password'), findsOneWidget);
      expect(find.text('Current Password'), findsOneWidget);
      expect(find.text('New Password'), findsOneWidget);
      expect(find.text('Confirm New Password'), findsOneWidget);
      expect(find.text('Update Password'), findsOneWidget);
    });

    testWidgets('DeleteAccountDialog displays warning modal',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DeleteAccountDialog(
              studentEmail: 'f21-bse-042@ptut.edu.pk',
              onDeleteConfirmed: (_) async => true,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Delete Student Account?'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Delete Forever'), findsOneWidget);
    });
  });
}
