import 'package:flutter_test/flutter_test.dart';
import 'package:syncra_mobile/features/auth/domain/entities/student_user.dart';
import 'package:syncra_mobile/features/auth/data/models/student_user_model.dart';

void main() {
  group('StudentUser & StudentUserModel Tests', () {
    const testJson = {
      'id': 'user-101',
      'name': 'Zain-Ul-Abedin',
      'email': '24-st-038@students.ptut.edu.pk',
      'rollNo': '24-ST-038',
      'university': 'Punjab Tianjin University of Technology',
      'major': 'Software Engineering Technology',
      'role': 'student',
      'isVerified': true,
      'sparksBalance': 150,
      'currentStreak': 5,
    };

    test('should parse valid JSON into StudentUserModel', () {
      final model = StudentUserModel.fromJson(testJson);

      expect(model.id, equals('user-101'));
      expect(model.name, equals('Zain-Ul-Abedin'));
      expect(model.email, equals('24-st-038@students.ptut.edu.pk'));
      expect(model.rollNo, equals('24-ST-038'));
      expect(model.university, equals('Punjab Tianjin University of Technology'));
      expect(model.major, equals('Software Engineering Technology'));
      expect(model.role, equals('student'));
      expect(model.isVerified, isTrue);
      expect(model.sparksBalance, equals(150));
      expect(model.currentStreak, equals(5));
    });

    test('should serialize StudentUserModel to JSON map correctly', () {
      const model = StudentUserModel(
        id: 'user-101',
        name: 'Zain-Ul-Abedin',
        email: '24-st-038@students.ptut.edu.pk',
        rollNo: '24-ST-038',
        university: 'Punjab Tianjin University of Technology',
        major: 'Software Engineering Technology',
        role: 'student',
        isVerified: true,
        sparksBalance: 150,
        currentStreak: 5,
      );

      final json = model.toJson();

      expect(json['id'], equals('user-101'));
      expect(json['name'], equals('Zain-Ul-Abedin'));
      expect(json['email'], equals('24-st-038@students.ptut.edu.pk'));
      expect(json['rollNo'], equals('24-ST-038'));
      expect(json['isVerified'], isTrue);
      expect(json['sparksBalance'], equals(150));
    });

    test('should support copyWith modifications on immutable StudentUser', () {
      const user = StudentUser(
        id: 'u-1',
        name: 'Zain',
        email: 'zain@ptut.edu.pk',
        rollNo: '24-ST-038',
        university: 'PTUT',
        major: 'SE',
        role: 'student',
        isVerified: false,
        sparksBalance: 100,
        currentStreak: 1,
      );

      final updated = user.copyWith(isVerified: true, currentStreak: 2);

      expect(updated.isVerified, isTrue);
      expect(updated.currentStreak, equals(2));
      expect(updated.name, equals('Zain'));
    });
  });
}
