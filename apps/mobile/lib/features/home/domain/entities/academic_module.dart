/// Domain Entity: Academic Bento Module
class AcademicModule {
  final String id;
  final String title;
  final String subtitle;
  final String countText;
  final String category;
  final String badgeText;
  final int accentColorHex;
  final String iconKey;

  const AcademicModule({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.countText,
    required this.category,
    required this.badgeText,
    required this.accentColorHex,
    required this.iconKey,
  });
}
