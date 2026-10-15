import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../../../home/presentation/providers/home_provider.dart';
import '../../../store/presentation/providers/store_provider.dart';

class FocusTimerScreen extends ConsumerStatefulWidget {
  final int initialMinutes;
  final String? habitTitle;

  const FocusTimerScreen({
    super.key,
    this.initialMinutes = 25,
    this.habitTitle,
  });

  @override
  ConsumerState<FocusTimerScreen> createState() => _FocusTimerScreenState();
}

class _FocusTimerScreenState extends ConsumerState<FocusTimerScreen>
    with SingleTickerProviderStateMixin {
  late int _selectedMinutes;
  late int _remainingSeconds;
  bool _isRunning = false;
  Timer? _timer;
  late AnimationController _pulseController;

  // Soundscapes
  String _selectedSoundscape = 'Matcha Lofi Beats';
  bool _soundscapePlaying = true;

  final List<Map<String, dynamic>> _focusModes = [
    {'title': 'Standard Sprint', 'minutes': 25, 'tag': 'Pomodoro', 'sparks': 25},
    {'title': 'Deep Flow', 'minutes': 50, 'tag': 'Hyperfocus', 'sparks': 50},
    {'title': 'Quick Recharge', 'minutes': 5, 'tag': 'Short Break', 'sparks': 5},
    {'title': 'Mindful Rest', 'minutes': 15, 'tag': 'Long Break', 'sparks': 15},
  ];

  final List<Map<String, dynamic>> _soundscapes = [
    {
      'name': 'Matcha Lofi Beats',
      'category': 'Lofi Chill',
      'icon': Icons.headphones_outlined,
      'isPro': false,
    },
    {
      'name': 'Rain on Window',
      'category': 'Nature ASMR',
      'icon': Icons.water_drop_outlined,
      'isPro': false,
    },
    {
      'name': 'Forest Sanctuary',
      'category': 'Ambient',
      'icon': Icons.park_outlined,
      'isPro': false,
    },
    {
      'name': 'Deep Alpha Waves',
      'category': 'Binaural Beat',
      'icon': Icons.graphic_eq_rounded,
      'isPro': true,
    },
    {
      'name': 'Oxford Library Hall',
      'category': 'Acoustic Room',
      'icon': Icons.local_library_outlined,
      'isPro': true,
    },
  ];

  @override
  void initState() {
    super.initState();
    _selectedMinutes = widget.initialMinutes;
    _remainingSeconds = _selectedMinutes * 60;
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  void _startTimer() {
    HapticFeedback.mediumImpact();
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
    HapticFeedback.lightImpact();
    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  void _resetTimer() {
    HapticFeedback.lightImpact();
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _remainingSeconds = _selectedMinutes * 60;
    });
  }

  void _selectMode(Map<String, dynamic> mode) {
    if (_isRunning) return;
    HapticFeedback.selectionClick();
    setState(() {
      _selectedMinutes = mode['minutes'] as int;
      _remainingSeconds = _selectedMinutes * 60;
    });
  }

  void _handleCompleted() {
    HapticFeedback.heavyImpact();
    final earnedSparks = _selectedMinutes >= 50 ? 50 : 25;

    // Credit sparks
    ref.read(storeControllerProvider.notifier).creditSparks(earnedSparks);

    // Update study analytics, daily hours, and streak
    ref.read(homeControllerProvider.notifier).logFocusSession(
      _selectedMinutes,
      widget.habitTitle ?? 'Deep Focus Session',
    );

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor:
              isDark ? MatchaColors.surfaceCharcoal : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          contentPadding: const EdgeInsets.all(24),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: isDark
                      ? MatchaColors.darkMatchaPrimary.withAlpha(50)
                      : MatchaColors.matchaSubtle,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    Icons.bolt_rounded,
                    size: 40,
                    color: isDark
                        ? MatchaColors.darkMatchaPrimary
                        : MatchaColors.matchaDeep,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Focus Sprint Complete!',
                style: GoogleFonts.lexend(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? MatchaColors.darkTextPrimary
                      : MatchaColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'You locked in for $_selectedMinutes minutes. +$earnedSparks Syncra Sparks added to your vault.',
                textAlign: TextAlign.center,
                style: GoogleFonts.lexend(
                  fontSize: 13,
                  color: isDark
                      ? MatchaColors.darkTextSecondary
                      : MatchaColors.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    _resetTimer();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark
                        ? MatchaColors.darkMatchaPrimary
                        : MatchaColors.matchaPrimary,
                    foregroundColor:
                        isDark ? MatchaColors.obsidian : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    'Claim & Continue',
                    style: GoogleFonts.lexend(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatTime(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final storeState = ref.watch(storeControllerProvider);
    final isPro = storeState.isVipUnlocked;

    final bgColor = isDark ? MatchaColors.obsidian : MatchaColors.lightBg;
    final cardBg =
        isDark ? MatchaColors.surfaceCharcoal : Colors.white;
    final borderCol =
        isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder;
    final textPrimary =
        isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary =
        isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;

    final progress = (_selectedMinutes * 60 - _remainingSeconds) /
        (_selectedMinutes * 60);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: textPrimary,
            size: 20,
          ),
        ),
        title: Text(
          widget.habitTitle ?? 'Focus Studio',
          style: GoogleFonts.lexend(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: textPrimary,
          ),
        ),
        centerTitle: true,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isDark
                  ? MatchaColors.darkMatchaPrimary.withAlpha(40)
                  : MatchaColors.matchaSubtle,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark
                    ? MatchaColors.darkMatchaPrimary.withAlpha(120)
                    : MatchaColors.matchaPrimary.withAlpha(120),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.bolt_rounded,
                  size: 16,
                  color: isDark
                      ? MatchaColors.darkMatchaPrimary
                      : MatchaColors.matchaDeep,
                ),
                const SizedBox(width: 4),
                Text(
                  '${storeState.sparksVault}',
                  style: GoogleFonts.lexend(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: isDark
                        ? MatchaColors.darkMatchaPrimary
                        : MatchaColors.matchaDeep,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          children: [
            // 1. Focus Mode Selection Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: _focusModes.map((mode) {
                  final isSelected =
                      _selectedMinutes == (mode['minutes'] as int);
                  return GestureDetector(
                    onTap: () => _selectMode(mode),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? (isDark
                                ? MatchaColors.darkMatchaPrimary
                                : MatchaColors.matchaDeep)
                            : cardBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? Colors.transparent
                              : borderCol,
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(
                            mode['title'] as String,
                            style: GoogleFonts.lexend(
                              fontSize: 12,
                              fontWeight:
                                  isSelected ? FontWeight.w700 : FontWeight.w500,
                              color: isSelected
                                  ? (isDark
                                      ? MatchaColors.obsidian
                                      : Colors.white)
                                  : textSecondary,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? (isDark
                                      ? MatchaColors.obsidian.withAlpha(60)
                                      : Colors.white.withAlpha(60))
                                  : (isDark
                                      ? MatchaColors.obsidian
                                      : MatchaColors.lightBg),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${mode['minutes']}m',
                              style: GoogleFonts.lexend(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? (isDark
                                        ? MatchaColors.obsidian
                                        : Colors.white)
                                    : textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 28),

            // 2. Circular Progress Timer Dial (Fixed 260x260 container, zero jumping)
            Center(
              child: SizedBox(
                width: 260,
                height: 260,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Outer Subtle Glow Ring when running (Static fixed dimension)
                    if (_isRunning)
                      Container(
                        width: 260,
                        height: 260,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: (isDark
                                  ? MatchaColors.darkMatchaPrimary
                                  : MatchaColors.matchaPrimary)
                              .withAlpha(25),
                        ),
                      ),

                    // Progress Dial Container
                    Container(
                      width: 246,
                      height: 246,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: cardBg,
                        border: Border.all(
                          color: borderCol,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(isDark ? 50 : 12),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 10,
                          backgroundColor: isDark
                              ? MatchaColors.obsidian
                              : MatchaColors.lightBg,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isDark
                                ? MatchaColors.darkMatchaPrimary
                                : MatchaColors.matchaPrimary,
                          ),
                        ),
                      ),
                    ),

                    // Central Countdown Text & State
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: isDark
                                ? MatchaColors.obsidian
                                : MatchaColors.lightBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _isRunning ? 'FLOW STATE ACTIVE' : 'READY TO FOCUS',
                            style: GoogleFonts.lexend(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                              color: isDark
                                  ? MatchaColors.darkMatchaAccent
                                  : MatchaColors.matchaDeep,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _formatTime(_remainingSeconds),
                          style: GoogleFonts.lexend(
                            fontSize: 46,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1.5,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Target: $_selectedMinutes min sprint',
                          style: GoogleFonts.lexend(
                            fontSize: 12,
                            color: textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // 3. Main Controls (Play/Pause, Reset, Skip)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Reset Button
                IconButton.filledTonal(
                  onPressed: _resetTimer,
                  style: IconButton.styleFrom(
                    backgroundColor: cardBg,
                    foregroundColor: textSecondary,
                    padding: const EdgeInsets.all(14),
                  ),
                  icon: const Icon(Icons.refresh_rounded, size: 24),
                ),

                const SizedBox(width: 16),

                // Primary Start / Pause Capsule (Centered, Spacious 180px)
                SizedBox(
                  width: 180,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _isRunning ? _pauseTimer : _startTimer,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDark
                          ? MatchaColors.darkMatchaPrimary
                          : MatchaColors.matchaDeep,
                      foregroundColor:
                          isDark ? MatchaColors.obsidian : Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      elevation: 0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _isRunning
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          size: 24,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _isRunning ? 'Pause' : 'Start Focus',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.lexend(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 16),

                // Fast Forward / Skip Button
                IconButton.filledTonal(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    _handleCompleted();
                  },
                  style: IconButton.styleFrom(
                    backgroundColor: cardBg,
                    foregroundColor: textSecondary,
                    padding: const EdgeInsets.all(14),
                  ),
                  icon: const Icon(Icons.skip_next_rounded, size: 24),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // 4. Ambient Soundscapes Studio Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: borderCol),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.graphic_eq_rounded,
                            size: 20,
                            color: isDark
                                ? MatchaColors.darkMatchaPrimary
                                : MatchaColors.matchaDeep,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Study Soundscapes',
                            style: GoogleFonts.lexend(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: textPrimary,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _soundscapePlaying = !_soundscapePlaying;
                              });
                            },
                            icon: Icon(
                              _soundscapePlaying
                                  ? Icons.volume_up_rounded
                                  : Icons.volume_off_rounded,
                              size: 20,
                              color: textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Soundscape List
                  ..._soundscapes.map((sound) {
                    final isSelected =
                        _selectedSoundscape == (sound['name'] as String);
                    final isLocked = (sound['isPro'] as bool) && !isPro;

                    return GestureDetector(
                      onTap: () {
                        if (isLocked) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Exclusive Soundscape: Upgrade to Syncra Pro VIP in the Store to unlock!',
                                style: GoogleFonts.lexend(),
                              ),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                          return;
                        }
                        setState(() {
                          _selectedSoundscape = sound['name'] as String;
                          _soundscapePlaying = true;
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? (isDark
                                  ? MatchaColors.darkMatchaPrimary.withAlpha(30)
                                  : MatchaColors.matchaSubtle)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected
                                ? (isDark
                                    ? MatchaColors.darkMatchaPrimary.withAlpha(120)
                                    : MatchaColors.matchaPrimary.withAlpha(120))
                                : Colors.transparent,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              sound['icon'] as IconData,
                              size: 18,
                              color: isSelected
                                  ? (isDark
                                      ? MatchaColors.darkMatchaPrimary
                                      : MatchaColors.matchaDeep)
                                  : textSecondary,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    sound['name'] as String,
                                    style: GoogleFonts.lexend(
                                      fontSize: 13,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: textPrimary,
                                    ),
                                  ),
                                  Text(
                                    sound['category'] as String,
                                    style: GoogleFonts.lexend(
                                      fontSize: 11,
                                      color: textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isLocked)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.amber.withAlpha(30),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.lock_rounded,
                                      size: 12,
                                      color: Colors.amber,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'PRO',
                                      style: GoogleFonts.lexend(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.amber,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            else if (isSelected && _soundscapePlaying)
                              Icon(
                                Icons.graphic_eq_rounded,
                                size: 18,
                                color: isDark
                                    ? MatchaColors.darkMatchaPrimary
                                    : MatchaColors.matchaDeep,
                              ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // 5. Spotify & Local Device Audio Link (VIP Pro Feature)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF1DB954).withAlpha(20)
                    : const Color(0xFF1DB954).withAlpha(15),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: const Color(0xFF1DB954).withAlpha(100),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: Color(0xFF1DB954),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.music_note_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Spotify & Device Music App',
                          style: GoogleFonts.lexend(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                        Text(
                          isPro
                              ? 'Connected to local media session'
                              : 'Sync your study playlists with Spotify',
                          style: GoogleFonts.lexend(
                            fontSize: 11,
                            color: textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isPro
                                ? 'Spotify session synced. Audio routed.'
                                : 'Connect Spotify requires Syncra Pro VIP subscription.',
                            style: GoogleFonts.lexend(),
                          ),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF1DB954),
                      side: const BorderSide(color: Color(0xFF1DB954)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                    ),
                    child: Text(
                      isPro ? 'Sync' : 'Connect',
                      style: GoogleFonts.lexend(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
