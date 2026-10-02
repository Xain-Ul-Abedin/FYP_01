import 'package:flutter_test/flutter_test.dart';
import 'package:syncra_mobile/features/profile/domain/entities/student_profile.dart';
import 'package:syncra_mobile/features/profile/domain/validators/profile_validators.dart';

void main() {
  group('Profile Domain & Validators Test Matrix', () {
    test('StudentProfile initial state contains verified PTUT identity', () {
      final profile = StudentProfile.initial();

      expect(profile.name, 'Zain Ul Abedin');
      expect(profile.email, 'f21-bse-042@ptut.edu.pk');
      expect(profile.university, 'Punjab Tianjin University of Technology');
      expect(profile.major, 'BS Software Engineering Technology');
      expect(profile.isVerified, isTrue);
      expect(profile.soundEffectsEnabled, isTrue);
      expect(profile.hapticFeedbackEnabled, isTrue);
    });

    test('ProfileValidators validate full name correctly', () {
      expect(ProfileValidators.validateName(''), isNotNull);
      expect(ProfileValidators.validateName('A'), isNotNull);
      expect(ProfileValidators.validateName('Zain Ul Abedin'), isNull);
      expect(ProfileValidators.validateName('John Doe-Smith'), isNull);
    });

    test('ProfileValidators validate password strength and confirmation', () {
      expect(ProfileValidators.validateCurrentPassword(''), isNotNull);
      expect(ProfileValidators.validateCurrentPassword('12345'), isNotNull);
      expect(ProfileValidators.validateCurrentPassword('validPass123'), isNull);

      // New password requires uppercase and digit
      expect(ProfileValidators.validateNewPassword('alllowercase'), isNotNull);
      expect(ProfileValidators.validateNewPassword('ALLUPPERCASE'), isNotNull);
      expect(ProfileValidators.validateNewPassword('ValidPass123'), isNull);

      // Confirm password matching
      expect(
        ProfileValidators.validateConfirmPassword('Pass123', 'Pass456'),
        isNotNull,
      );
      expect(
        ProfileValidators.validateConfirmPassword('Match123', 'Match123'),
        isNull,
      );
    });

    test('ProfileValidators validate account deletion confirmation phrase', () {
      const email = 'f21-bse-042@ptut.edu.pk';
      expect(
        ProfileValidators.validateAccountDeletionConfirmation('', email),
        isNotNull,
      );
      expect(
        ProfileValidators.validateAccountDeletionConfirmation('wrong', email),
        isNotNull,
      );
      expect(
        ProfileValidators.validateAccountDeletionConfirmation('DELETE', email),
        isNull,
      );
      expect(
        ProfileValidators.validateAccountDeletionConfirmation(
            'f21-bse-042@ptut.edu.pk', email),
        isNull,
      );
    });
  });
}
