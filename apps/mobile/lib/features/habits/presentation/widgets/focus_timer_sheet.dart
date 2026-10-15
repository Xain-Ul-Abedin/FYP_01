import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';

class FocusTimerSheet extends StatefulWidget {
  final Function(int durationMinutes, String sessionType) onSessionCompleted;

  const FocusTimerSheet({
    super.key,
    required this.onSessionCompleted,
  });

  static Future<void> show(
    BuildContext context, {
    required Function(int durationMinutes, String sessionType) onSessionCompleted,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FocusTimerSheet(onSessionCompleted: onSessionCompleted),
    );
  }

  @override
  State<FocusTimerSheet> createState() => _FocusTimerSheetState();
}

class _FocusTimerSheetState extends State<FocusTimerSheet> {
  int _selectedMinutes = 25;
  String _selectedMode = 'Pomodoro Sprint';
  String _selectedAmbient = 'Library Silence';
  late int _remainingSeconds;
  bool _isRunning = false;
  Timer? _timer;

  final List<Map<String, dynamic>> _modes = [
    {'title': 'Pomodoro Sprint', 'minutes': 25, 'type': 'pomodoro'},
    {'title': 'Deep Work', 'minutes': 50, 'type': 'deep_work'},
    {'title': 'Quick Break', 'minutes': 5, 'type': 'quick_break'},
    {'title': 'Long Break', 'minutes': 15, 'type': 'long_break'},
  ];

  final List<String> _ambientSounds = [
    'Library Silence',
    'White Noise',
    'Gentle Rain',
    'Forest Stream',
  ];

  @override
  void initState() {
    super.initState();
    _remainingSeconds = _selectedMinutes * 60;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        _timer?.cancel();
        setState(() => _isRunning = false);
        _handleCompleted();
      }
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _remainingSeconds = _selectedMinutes * 60;
    });
  }

  void _selectMode(Map<String, dynamic> mode) {
    if (_isRunning) return;
    setState(() {
      _selectedMinutes = mode['minutes'] as int;
      _selectedMode = mode['title'] as String;
      _remainingSeconds = _selectedMinutes * 60;
    });
  }

  void _handleCompleted() {
    final sparks = _selectedMinutes >= 50 ? 50 : 25;
    final xp = _selectedMinutes >= 50 ? 100 : 50;

    widget.onSessionCompleted(_selectedMinutes, _selectedMode);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor: isDark ? MatchaColors.surfaceCharcoal : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(
            'Focus Sprint Completed!',
            style: GoogleFonts.lexend(
              fontWeight: FontWeight.w700,
              color: isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: isDark
                      ? MatchaColors.darkMatchaPrimary.withAlpha(40)
                      : MatchaColors.softMint,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.emoji_events_outlined,
                  size: 36,
                  color: isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaDeep,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'You sustained $_selectedMinutes minutes of uninterrupted deep focus.',
                textAlign: TextAlign.center,
                style: GoogleFonts.lexend(
                  fontSize: 13,
                  color: isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: isDark ? MatchaColors.cardSurfaceLight : MatchaColors.lightBgSurface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.bolt_rounded, size: 16, color: Color(0xFFF9A825)),
                        const SizedBox(width: 4),
                        Text(
                          '+$sparks Sparks',
                          style: GoogleFonts.lexend(fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: isDark ? MatchaColors.cardSurfaceLight : MatchaColors.lightBgSurface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.trending_up_rounded,
                          size: 16,
                          color: isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaDeep,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '+$xp XP',
                          style: GoogleFonts.lexend(fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).pop();
              },
              child: const Text('Claim & Continue'),
            ),
          ],
        );
      },
    );
  }

  String _formatTime(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    final minStr = minutes.toString().padLeft(2, '0');
    final secStr = seconds.toString().padLeft(2, '0');
    return '$minStr:$secStr';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final totalSeconds = _selectedMinutes * 60;
    final progress = totalSeconds > 0 ? (totalSeconds - _remainingSeconds) / totalSeconds : 0.0;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? MatchaColors.surfaceCharcoal : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(
          color: isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder,
          width: 1,
        ),
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle Bar
            Container(
              width: 48,
              height: 5,
              decoration: BoxDecoration(
                color: isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(height: 18),

            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Focus Sprint Engine',
                        style: GoogleFonts.lexend(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _selectedMode,
                        style: GoogleFonts.lexend(
                          fontSize: 12.5,
                          color: isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF222B25)
                            : const Color(0xFFF1F5F9),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark
                              ? MatchaColors.darkBorder
                              : MatchaColors.lightBorder,
                        ),
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        color: isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Mode Selector Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _modes.map((mode) {
                  final isSelected = _selectedMode == mode['title'];
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(
                        '${mode['title']} (${mode['minutes']}m)',
                        style: GoogleFonts.lexend(
                          fontSize: 11,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected
                              ? (isDark ? MatchaColors.obsidian : Colors.white)
                              : (isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary),
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.pillDark,
                      backgroundColor: isDark ? MatchaColors.cardSurfaceLight : MatchaColors.lightBgSurface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: isSelected
                              ? Colors.transparent
                              : (isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder),
                        ),
                      ),
                      onSelected: (selected) {
                        if (selected) _selectMode(mode);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 28),

            // Circular Countdown Timer Display
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 200,
                  height: 200,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 10,
                    backgroundColor: isDark
                        ? MatchaColors.cardSurfaceLight
                        : MatchaColors.lightCardAccent.withAlpha(120),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaPrimary,
                    ),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _formatTime(_remainingSeconds),
                      style: GoogleFonts.lexend(
                        fontSize: 40,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.0,
                        color: isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _isRunning ? 'FOCUS ACTIVE' : 'READY TO SPRINT',
                      style: GoogleFonts.lexend(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: _isRunning
                            ? (isDark ? MatchaColors.darkMatchaAccent : MatchaColors.matchaDeep)
                            : (isDark ? MatchaColors.darkTextMuted : MatchaColors.lightTextMuted),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 28),

            // Ambient Sound Selector
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isDark ? MatchaColors.cardSurfaceLight : MatchaColors.lightBgSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.headphones_rounded,
                        size: 20,
                        color: isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaPrimary,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Acoustic Focus Mode',
                        style: GoogleFonts.lexend(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary,
                        ),
                      ),
                    ],
                  ),
                  DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedAmbient,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
                      style: GoogleFonts.lexend(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark ? MatchaColors.darkMatchaAccent : MatchaColors.matchaDeep,
                      ),
                      dropdownColor: isDark ? MatchaColors.surfaceCharcoal : Colors.white,
                      items: _ambientSounds.map((s) {
                        return DropdownMenuItem<String>(
                          value: s,
                          child: Text(s),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedAmbient = val);
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Controls (Play, Pause, Reset)
            Row(
              children: [
                OutlinedButton(
                  onPressed: _resetTimer,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    side: BorderSide(
                      color: isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder,
                    ),
                  ),
                  child: Icon(
                    Icons.replay_rounded,
                    color: isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 54,
                    child: ElevatedButton.icon(
                      onPressed: _isRunning ? _pauseTimer : _startTimer,
                      icon: Icon(_isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 22),
                      label: Text(
                        _isRunning ? 'Pause Sprint' : 'Start Focus Sprint',
                        style: GoogleFonts.lexend(fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.pillDark,
                        foregroundColor: isDark ? MatchaColors.obsidian : Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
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
}
