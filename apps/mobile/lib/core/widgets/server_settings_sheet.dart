import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../network/api_config.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';

class ServerSettingsSheet extends ConsumerStatefulWidget {
  const ServerSettingsSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const ServerSettingsSheet(),
    );
  }

  @override
  ConsumerState<ServerSettingsSheet> createState() => _ServerSettingsSheetState();
}

class _ServerSettingsSheetState extends ConsumerState<ServerSettingsSheet> {
  late TextEditingController _ipController;

  @override
  void initState() {
    super.initState();
    final currentIp = ref.read(apiConfigProvider).customLanIp;
    _ipController = TextEditingController(text: currentIp);
  }

  @override
  void dispose() {
    _ipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final configState = ref.watch(apiConfigProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? MatchaColors.surfaceCharcoal : Colors.white;
    final textPrimary = isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary = isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;

    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(
          color: isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder,
          width: 1.5,
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Handle Bar
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : Colors.black12,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Title & Ping Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Backend Server Hub',
                      style: AppTypography.bubbleHeading(
                        fontSize: 20,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Select API environment or enter PC LAN IP',
                      style: AppTypography.lexendText(
                        fontSize: 12,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: configState.lastPingLatencyMs != null
                        ? MatchaColors.matchaPrimary.withOpacity(0.15)
                        : Colors.red.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: configState.lastPingLatencyMs != null
                          ? MatchaColors.matchaPrimary
                          : Colors.redAccent,
                      width: 1.2,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: configState.lastPingLatencyMs != null
                              ? MatchaColors.matchaPrimary
                              : Colors.redAccent,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        configState.pingStatusMessage ?? 'Unknown',
                        style: GoogleFonts.lexend(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: configState.lastPingLatencyMs != null
                              ? (isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaDeep)
                              : Colors.redAccent,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Mode Options
            _buildModeCard(
              mode: ServerMode.localLan,
              title: 'PC Local Network (LAN)',
              subtitle: 'For physical Android devices via Wi-Fi',
              currentMode: configState.mode,
              isDark: isDark,
            ),
            if (configState.mode == ServerMode.localLan) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1B231D) : const Color(0xFFF6F8F5),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder,
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      'http://',
                      style: GoogleFonts.firaCode(
                        fontSize: 13,
                        color: textSecondary,
                      ),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _ipController,
                        style: GoogleFonts.firaCode(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: textPrimary,
                        ),
                        decoration: const InputDecoration(
                          hintText: '192.168.100.22',
                          border: InputBorder.none,
                          isDense: true,
                        ),
                        onSubmitted: (val) {
                          ref.read(apiConfigProvider.notifier).setCustomLanIp(val);
                        },
                      ),
                    ),
                    Text(
                      ':3000/api',
                      style: GoogleFonts.firaCode(
                        fontSize: 13,
                        color: textSecondary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.check_circle_rounded, color: MatchaColors.matchaPrimary),
                      tooltip: 'Save IP',
                      onPressed: () {
                        ref.read(apiConfigProvider.notifier).setCustomLanIp(_ipController.text);
                      },
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 10),
            _buildModeCard(
              mode: ServerMode.localEmulator,
              title: 'Android Emulator',
              subtitle: 'Routes to http://10.0.2.2:3000/api',
              currentMode: configState.mode,
              isDark: isDark,
            ),

            const SizedBox(height: 10),
            _buildModeCard(
              mode: ServerMode.cloudProduction,
              title: 'Cloud API (Vercel)',
              subtitle: 'https://syncra-api.vercel.app/api',
              currentMode: configState.mode,
              isDark: isDark,
            ),

            const SizedBox(height: 20),

            // Ping Test Button & Close
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: BorderSide(
                        color: isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder,
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    icon: configState.isPinging
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.refresh_rounded, size: 18),
                    label: Text(
                      'Test Ping',
                      style: GoogleFonts.lexend(fontWeight: FontWeight.w600),
                    ),
                    onPressed: configState.isPinging
                        ? null
                        : () => ref.read(apiConfigProvider.notifier).pingServer(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MatchaColors.matchaPrimary,
                      foregroundColor: const Color(0xFF151C16),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      'Done',
                      style: GoogleFonts.lexend(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModeCard({
    required ServerMode mode,
    required String title,
    required String subtitle,
    required ServerMode currentMode,
    required bool isDark,
  }) {
    final isSelected = mode == currentMode;
    return GestureDetector(
      onTap: () {
        ref.read(apiConfigProvider.notifier).setServerMode(mode);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? const Color(0xFF1B231D) : const Color(0xFFE8F2D8))
              : (isDark ? const Color(0xFF151916) : Colors.transparent),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? MatchaColors.matchaPrimary
                : (isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder),
            width: isSelected ? 2.0 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
              color: isSelected ? MatchaColors.matchaPrimary : Colors.grey,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.lexend(
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      color: isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.lexend(
                      fontSize: 11.5,
                      color: isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
