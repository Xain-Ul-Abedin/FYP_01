import '../../domain/entities/academic_module.dart';

class AcademicModuleModel extends AcademicModule {
  const AcademicModuleModel({
    required super.id,
    required super.title,
    required super.subtitle,
    required super.countText,
    required super.category,
    required super.badgeText,
    required super.accentColorHex,
    required super.iconKey,
  });

  factory AcademicModuleModel.fromJson(Map<String, dynamic> json) {
    return AcademicModuleModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      subtitle: json['subtitle'] ?? '',
      countText: json['countText'] ?? '',
      category: json['category'] ?? '',
      badgeText: json['badgeText'] ?? '',
      accentColorHex: json['accentColorHex'] ?? 0xFF8EB665,
      iconKey: json['iconKey'] ?? 'book',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'countText': countText,
      'category': category,
      'badgeText': badgeText,
      'accentColorHex': accentColorHex,
      'iconKey': iconKey,
    };
  }
}
