import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';

class AvatarPickerSheet extends StatefulWidget {
  final String currentPresetId;
  final String currentAvatarUrl;
  final String studentName;
  final Function(String presetId) onSelectPreset;
  final Function(String imageUrl) onCustomImageSelected;
  final VoidCallback onResetAvatar;

  const AvatarPickerSheet({
    super.key,
    required this.currentPresetId,
    required this.currentAvatarUrl,
    required this.studentName,
    required this.onSelectPreset,
    required this.onCustomImageSelected,
    required this.onResetAvatar,
  });

  static Future<void> show(
    BuildContext context, {
    required String currentPresetId,
    required String currentAvatarUrl,
    required String studentName,
    required Function(String presetId) onSelectPreset,
    required Function(String imageUrl) onCustomImageSelected,
    required VoidCallback onResetAvatar,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AvatarPickerSheet(
        currentPresetId: currentPresetId,
        currentAvatarUrl: currentAvatarUrl,
        studentName: studentName,
        onSelectPreset: onSelectPreset,
        onCustomImageSelected: onCustomImageSelected,
        onResetAvatar: onResetAvatar,
      ),
    );
  }

  @override
  State<AvatarPickerSheet> createState() => _AvatarPickerSheetState();
}

class _AvatarPickerSheetState extends State<AvatarPickerSheet> {
  late String _selectedPreset;

  final List<Map<String, dynamic>> _presets = [
    {
      'id': 'preset_botanical',
      'title': 'Botanical Scholar',
      'icon': Icons.eco_rounded,
      'color': const Color(0xFF8EB665),
      'bgColor': const Color(0xFF232D25),
    },
    {
      'id': 'preset_terminal',
      'title': 'Code Architect',
      'icon': Icons.terminal_rounded,
      'color': const Color(0xFFF59E0B),
      'bgColor': const Color(0xFF2C2417),
    },
    {
      'id': 'preset_math',
      'title': 'Logic & Systems',
      'icon': Icons.calculate_rounded,
      'color': const Color(0xFF60A5FA),
      'bgColor': const Color(0xFF192534),
    },
    {
      'id': 'preset_design',
      'title': 'Creative Design',
      'icon': Icons.palette_rounded,
      'color': const Color(0xFFA78BFA),
      'bgColor': const Color(0xFF261D36),
    },
    {
      'id': 'preset_research',
      'title': 'Lab Researcher',
      'icon': Icons.biotech_rounded,
      'color': const Color(0xFF34D399),
      'bgColor': const Color(0xFF142C23),
    },
    {
      'id': 'preset_nomad',
      'title': 'Campus Nomad',
      'icon': Icons.explore_rounded,
      'color': const Color(0xFFFB923C),
      'bgColor': const Color(0xFF2E1F16),
    },
  ];

  @override
  void initState() {
    super.initState();
    _selectedPreset = widget.currentPresetId;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceBg = isDark ? MatchaColors.surfaceCharcoal : Colors.white;
    final textPrimary =
        isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary =
        isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      decoration: BoxDecoration(
        color: surfaceBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(60),
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Drag Handle
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: isDark
                        ? MatchaColors.darkBorder
                        : MatchaColors.lightBorder,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),

              // Sheet Title
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Customize Avatar',
                        style: GoogleFonts.lexend(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: textPrimary,
                        ),
                      ),
                      Text(
                        'Select an authentic student persona badge',
                        style: GoogleFonts.lexend(
                          fontSize: 12,
                          color: textSecondary,
                        ),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: () {
                      widget.onResetAvatar();
                      Navigator.of(context).pop();
                    },
                    child: Text(
                      'Reset',
                      style: GoogleFonts.lexend(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: MatchaColors.alertDanger,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Preset Grid with GridView.count
              GridView.count(
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.95,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: _presets.map((preset) {
                  final isSelected = _selectedPreset == preset['id'];
                  final iconCol = preset['color'] as Color;
                  final bgCol = isDark
                      ? (preset['bgColor'] as Color)
                      : iconCol.withAlpha(25);

                  return InkWell(
                    onTap: () {
                      setState(() => _selectedPreset = preset['id'] as String);
                      widget.onSelectPreset(preset['id'] as String);
                      Navigator.of(context).pop();
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: bgCol,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? (isDark
                                  ? MatchaColors.darkMatchaPrimary
                                  : MatchaColors.matchaDeep)
                              : (isDark
                                  ? MatchaColors.darkBorder
                                  : MatchaColors.lightBorder),
                          width: isSelected ? 2.2 : 1.0,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: iconCol.withAlpha(40),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              preset['icon'] as IconData,
                              color: iconCol,
                              size: 24,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            preset['title'] as String,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.lexend(
                              fontSize: 11,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected ? textPrimary : textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Custom Photo Upload Simulator Button
              OutlinedButton.icon(
                onPressed: () {
                  widget.onCustomImageSelected('assets/images/user_custom_avatar.png');
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Custom photo uploaded and applied',
                        style: GoogleFonts.lexend(),
                      ),
                      backgroundColor: isDark
                          ? MatchaColors.darkMatchaPrimary
                          : MatchaColors.matchaDeep,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                icon: const Icon(Icons.add_photo_alternate_rounded, size: 20),
                label: const Text('Upload from Device Gallery'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: isDark
                      ? MatchaColors.darkMatchaPrimary
                      : MatchaColors.matchaDeep,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  side: BorderSide(
                    color: isDark
                        ? MatchaColors.darkMatchaPrimary
                        : MatchaColors.matchaDeep,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
