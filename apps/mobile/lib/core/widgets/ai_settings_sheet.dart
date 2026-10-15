import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../ai/gemini_service.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';

/// In-App AI Settings Modal Sheet
/// Enables students to configure their Google AI Studio API key for authentic
/// multimodal Gemini 2.0 Flash ingestion with live key verification and zero dummy data.
class AiSettingsSheet extends StatefulWidget {
  const AiSettingsSheet({super.key});

  static Future<bool?> show(BuildContext context) {
    HapticFeedback.mediumImpact();
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AiSettingsSheet(),
    );
  }

  @override
  State<AiSettingsSheet> createState() => _AiSettingsSheetState();
}

class _AiSettingsSheetState extends State<AiSettingsSheet> {
  final TextEditingController _keyController = TextEditingController();
  bool _obscureKey = true;
  bool _isLoading = true;
  bool _isTesting = false;
  String? _statusMessage;
  bool _statusSuccess = false;
  String? _currentKey;

  @override
  void initState() {
    super.initState();
    _loadCurrentKey();
  }

  @override
  void dispose() {
    _keyController.dispose();
    super.dispose();
  }

  Future<void> _loadCurrentKey() async {
    final key = await GeminiService.getApiKey();
    if (mounted) {
      setState(() {
        _currentKey = key;
        if (key != null && key.isNotEmpty) {
          _keyController.text = key;
        }
        _isLoading = false;
      });
    }
  }

  Future<void> _testAndSaveKey() async {
    final rawKey = _keyController.text.trim();
    if (rawKey.isEmpty) {
      setState(() {
        _statusMessage = '[INFO] Please enter a valid Gemini API key.';
        _statusSuccess = false;
      });
      return;
    }

    setState(() {
      _isTesting = true;
      _statusMessage = null;
    });

    HapticFeedback.lightImpact();
    final isValid = await GeminiService.testApiKey(rawKey);

    if (!mounted) return;

    if (isValid) {
      await GeminiService.saveApiKey(rawKey);
      setState(() {
        _currentKey = rawKey;
        _isTesting = false;
        _statusMessage = '[PASS] Gemini 2.0 Flash connected successfully!';
        _statusSuccess = true;
      });
      HapticFeedback.heavyImpact();
      Future.delayed(const Duration(milliseconds: 850), () {
        if (mounted) {
          Navigator.of(context).pop(true);
        }
      });
    } else {
      setState(() {
        _isTesting = false;
        _statusMessage = '[FAIL] Verification failed. Please verify your Google AI Studio key.';
        _statusSuccess = false;
      });
      HapticFeedback.mediumImpact();
    }
  }

  Future<void> _clearKey() async {
    HapticFeedback.mediumImpact();
    await GeminiService.saveApiKey('');
    setState(() {
      _currentKey = null;
      _keyController.clear();
      _statusMessage = '[INFO] API key removed. AI features will require a key to function.';
      _statusSuccess = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? MatchaColors.surfaceCharcoal : Colors.white;
    final textPrimary = isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary = isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;
    final brandGreen = isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaDeep;
    final borderCol = isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          border: Border.all(color: borderCol, width: 1.5),
        ),
        child: SafeArea(
          top: false,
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
              const SizedBox(height: 18),

              // Header Icon
              Center(
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: brandGreen.withAlpha(isDark ? 40 : 30),
                    border: Border.all(color: brandGreen.withAlpha(120), width: 1.5),
                  ),
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    color: brandGreen,
                    size: 30,
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Header Title
              Text(
                'AI Engine Settings',
                textAlign: TextAlign.center,
                style: AppTypography.bubbleHeading(
                  fontSize: 20,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 6),

              // Subtitle
              Text(
                'Syncra utilizes Google Gemini 2.0 Flash directly on your device for authentic academic document breakdown and timetable parsing with zero fake data.',
                textAlign: TextAlign.center,
                style: GoogleFonts.lexend(
                  fontSize: 12,
                  color: textSecondary,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 20),

              if (_isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(),
                  ),
                )
              else ...[
                // Active Engine Status Pill
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: isDark
                        ? MatchaColors.obsidian.withAlpha(180)
                        : MatchaColors.softMint.withAlpha(80),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderCol),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _currentKey != null ? Icons.check_circle_rounded : Icons.info_outline_rounded,
                        color: _currentKey != null
                            ? (isDark ? MatchaColors.darkMatchaAccent : MatchaColors.matchaDeep)
                            : (isDark ? MatchaColors.alertWarning : Colors.orange),
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _currentKey != null ? 'Active Engine: Gemini 2.0 Flash' : 'No API Key Configured',
                              style: GoogleFonts.lexend(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: textPrimary,
                              ),
                            ),
                            Text(
                              _currentKey != null
                                  ? 'Multimodal ingestion active'
                                  : 'Configure your free Google AI Studio key below',
                              style: GoogleFonts.lexend(
                                fontSize: 10.5,
                                color: textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_currentKey != null)
                        TextButton(
                          onPressed: _clearKey,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            'Clear',
                            style: GoogleFonts.lexend(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: MatchaColors.alertDanger,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // API Key Text Field
                TextField(
                  controller: _keyController,
                  obscureText: _obscureKey,
                  style: GoogleFonts.lexend(fontSize: 13, color: textPrimary),
                  decoration: InputDecoration(
                    labelText: 'Google Gemini API Key',
                    labelStyle: GoogleFonts.lexend(fontSize: 12, color: textSecondary),
                    hintText: 'AIzaSy...',
                    hintStyle: GoogleFonts.lexend(fontSize: 12, color: textSecondary.withAlpha(120)),
                    filled: true,
                    fillColor: isDark ? MatchaColors.obsidian : MatchaColors.lightBgSurface,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: borderCol),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: borderCol),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: brandGreen, width: 1.5),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureKey ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        size: 20,
                        color: textSecondary,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscureKey = !_obscureKey;
                        });
                      },
                    ),
                  ),
                ),

                if (_statusMessage != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: _statusSuccess
                          ? (isDark ? MatchaColors.darkMatchaPrimary.withAlpha(30) : MatchaColors.softMint)
                          : (isDark ? MatchaColors.alertDanger.withAlpha(30) : Colors.red.shade50),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _statusMessage!,
                      style: GoogleFonts.lexend(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: _statusSuccess
                            ? (isDark ? MatchaColors.darkMatchaAccent : MatchaColors.matchaDeep)
                            : MatchaColors.alertDanger,
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 14),

                // How to get free key instruction card
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? MatchaColors.obsidian.withAlpha(120) : MatchaColors.lightBgSurface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: borderCol),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.lightbulb_outline_rounded, size: 18, color: brandGreen),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Get your free Gemini API key at aistudio.google.com. No credit card required.',
                          style: GoogleFonts.lexend(
                            fontSize: 11,
                            color: textSecondary,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Save & Test Button (Celestial Material You 50% Radius Pill)
                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _isTesting ? null : _testAndSaveKey,
                    icon: _isTesting
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: isDark ? MatchaColors.obsidian : Colors.white,
                            ),
                          )
                        : const Icon(Icons.check_rounded, size: 20),
                    label: Text(
                      _isTesting ? 'Validating Key...' : 'Save & Verify Key',
                      style: GoogleFonts.lexend(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: brandGreen,
                      foregroundColor: isDark ? MatchaColors.obsidian : Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(26),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // Dismiss Button
                SizedBox(
                  height: 44,
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(_statusSuccess),
                    style: TextButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                    ),
                    child: Text(
                      'Close',
                      style: GoogleFonts.lexend(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: textSecondary,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
