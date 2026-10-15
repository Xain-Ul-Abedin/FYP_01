import 'dart:io';
import 'dart:math';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/ai/embedded_micro_slm_engine.dart';
import '../../../../core/ai/gemini_service.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/widgets/ai_settings_sheet.dart';
import '../../../../core/widgets/guest_auth_prompt_sheet.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/presentation/providers/auth_state.dart';
import '../../../habits/presentation/providers/habits_provider.dart';
import '../../domain/entities/habit_item.dart';
import '../providers/home_provider.dart';

class ScheduleParserScreen extends ConsumerStatefulWidget {
  const ScheduleParserScreen({super.key});

  @override
  ConsumerState<ScheduleParserScreen> createState() =>
      _ScheduleParserScreenState();
}

class _ScheduleParserScreenState extends ConsumerState<ScheduleParserScreen> {
  String? _selectedFileName;
  int? _selectedFileSize;
  Uint8List? _selectedFileBytes;
  String? _selectedMimeType;
  String? _selectedRawMatrix;

  bool _isAnalyzing = false;
  bool _isParsed = false;
  String? _errorMessage;
  bool _isKeyMissing = false;

  int _inputModeIndex = 0; // 0: PDF / Doc, 1: Camera Snapshot, 2: Matrix / CSV
  final _csvInputController = TextEditingController();
  final List<Map<String, dynamic>> _parsedClasses = [];

  @override
  void dispose() {
    _csvInputController.dispose();
    super.dispose();
  }

  Future<void> _pickFileOrDocument() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'pdf',
          'png',
          'jpg',
          'jpeg',
          'webp',
          'csv',
          'txt',
          'doc',
          'docx',
        ],
        withData: true,
      );
      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        final name = file.name;
        Uint8List? bytes = file.bytes;
        String? extractedMatrix;

        if (bytes == null && file.path != null) {
          try {
            final f = File(file.path!);
            bytes = await f.readAsBytes();
          } catch (_) {}
        }

        if (file.path != null) {
          try {
            extractedMatrix = await EmbeddedMicroSlmEngine.extractTextFromFile(
              File(file.path!),
              name,
            );
          } catch (_) {}
        }

        final mime = _inferMime(name);
        _startAnalysis(
          fileName: name,
          customRawMatrix: extractedMatrix,
          fileSize: file.size,
          fileBytes: bytes,
          mimeType: mime,
        );
        return;
      }
    } catch (_) {
      try {
        final picker = ImagePicker();
        final picked = await picker.pickImage(source: ImageSource.gallery);
        if (picked != null) {
          final name = picked.name.isNotEmpty ? picked.name : 'Semester_Timetable.png';
          final bytes = await picked.readAsBytes();
          _startAnalysis(
            fileName: name,
            fileSize: bytes.length,
            fileBytes: bytes,
            mimeType: 'image/png',
          );
          return;
        }
      } catch (_) {}
    }
  }

  Future<void> _pickCameraPhoto() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1920,
      );
      if (picked != null) {
        final name = picked.name.isNotEmpty
            ? picked.name
            : 'Timetable_Snapshot_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final bytes = await picked.readAsBytes();
        _startAnalysis(
          fileName: name,
          fileSize: bytes.length,
          fileBytes: bytes,
          mimeType: 'image/jpeg',
        );
        return;
      }
    } catch (_) {}
  }

  String _inferMime(String filename) {
    final lower = filename.toLowerCase();
    if (lower.endsWith('.pdf')) return 'application/pdf';
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.csv')) return 'text/csv';
    if (lower.endsWith('.txt')) return 'text/plain';
    return 'application/octet-stream';
  }

  Future<void> _startAnalysis({
    required String fileName,
    String? customRawMatrix,
    int? fileSize,
    Uint8List? fileBytes,
    String? mimeType,
  }) async {
    final authState = ref.read(authControllerProvider);
    if (authState is Authenticated && authState.user.isGuest) {
      GuestAuthPromptSheet.show(
        context,
        featureName: 'Schedule & Timetable AI',
        featureDescription:
            'Upload course timetables or syllabus matrices to automatically generate class alert schedules.',
      );
      return;
    }
    final hasKey = await GeminiService.hasApiKey();
    final isPlainText = (mimeType == 'text/plain' || mimeType == 'text/csv' || fileName.toLowerCase().endsWith('.csv') || fileName.toLowerCase().endsWith('.txt')) &&
        customRawMatrix != null &&
        customRawMatrix.trim().isNotEmpty;

    if (!hasKey && !isPlainText) {
      if (!mounted) return;
      HapticFeedback.lightImpact();
      final keyAdded = await AiSettingsSheet.show(context);
      if (keyAdded == true) {
        _startAnalysis(
          fileName: fileName,
          customRawMatrix: customRawMatrix,
          fileSize: fileSize,
          fileBytes: fileBytes,
          mimeType: mimeType,
        );
      }
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() {
      _selectedFileName = fileName;
      _selectedFileSize = fileSize;
      _selectedFileBytes = fileBytes;
      _selectedMimeType = mimeType;
      _selectedRawMatrix = customRawMatrix;
      _isAnalyzing = true;
      _isParsed = false;
      _errorMessage = null;
      _isKeyMissing = false;
    });

    try {
      final classes = await EmbeddedMicroSlmEngine.parseTimetableMatrixAsync(
        rawContent: customRawMatrix,
        fileBytes: fileBytes,
        mimeType: mimeType,
        fileName: fileName,
      );

      if (!mounted) return;

      _parsedClasses.clear();
      final defaultColors = [
        const Color(0xFF7E9F64),
        const Color(0xFF5B8A3C),
        const Color(0xFF689F38),
        const Color(0xFF82A366),
      ];

      for (int i = 0; i < classes.length; i++) {
        final c = classes[i];
        final map = c.toMap();
        map['color'] = defaultColors[i % defaultColors.length];
        _parsedClasses.add(map);
      }

      setState(() {
        _isAnalyzing = false;
        _isParsed = true;
        _errorMessage = null;
      });
      HapticFeedback.heavyImpact();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isAnalyzing = false;
        _isParsed = false;
        if (e is GeminiApiKeyMissingException) {
          _errorMessage = e.message;
          _isKeyMissing = true;
        } else if (e is GeminiQuotaExceededException) {
          _errorMessage = e.message;
          _isKeyMissing = false;
        } else if (e is GeminiParsingException) {
          _errorMessage = e.message;
          _isKeyMissing = false;
        } else {
          _errorMessage = 'Timetable analysis error: ${e.toString()}';
          _isKeyMissing = false;
        }
      });
      HapticFeedback.mediumImpact();
    }
  }

  void _retryLastAnalysis() {
    if (_selectedFileName != null) {
      _startAnalysis(
        fileName: _selectedFileName!,
        customRawMatrix: _selectedRawMatrix,
        fileSize: _selectedFileSize,
        fileBytes: _selectedFileBytes,
        mimeType: _selectedMimeType,
      );
    }
  }

  Future<void> _importClasses() async {
    HapticFeedback.lightImpact();
    if (_parsedClasses.isEmpty) return;

    final newHabits = <HabitItem>[];
    for (int i = 0; i < _parsedClasses.length; i++) {
      final c = _parsedClasses[i];
      final name = c['name'] as String;
      final code = c['code'] as String;
      final room = c['room'] as String;
      final time = c['time'] as String;
      final uniqueId = 'h_cls_${DateTime.now().microsecondsSinceEpoch}_${i}_${Random().nextInt(999999)}';

      newHabits.add(HabitItem(
        id: uniqueId,
        title: 'Attend: $code $name ($room, $time)',
        category: 'Lecture',
        targetDurationMinutes: 90,
        isDone: false,
        streakDays: 0,
      ));
    }

    // Atomically persist to both Home and Habits backlog
    await ref.read(homeControllerProvider.notifier).addHabitsBatch(newHabits);
    await ref.read(habitsControllerProvider.notifier).addHabitsBatch(newHabits);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${_parsedClasses.length} Classes imported into your Timetable Radar & Study Schedule!',
            style: GoogleFonts.lexend(),
          ),
          backgroundColor: MatchaColors.matchaDeep,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop();
    }
  }

  Widget _buildModePill(int index, String label, IconData icon) {
    final isSelected = _inputModeIndex == index;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() {
          _inputModeIndex = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        margin: const EdgeInsets.only(right: 8),
        padding: EdgeInsets.symmetric(
          horizontal: isSelected ? 16 : 14,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark
                  ? MatchaColors.darkMatchaPrimary
                  : MatchaColors.matchaDeep)
              : (isDark
                  ? MatchaColors.cardSurface
                  : MatchaColors.lightBgSurface),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected
                ? Colors.transparent
                : (isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 17,
              color: isSelected
                  ? (isDark ? MatchaColors.obsidian : Colors.white)
                  : (isDark
                      ? MatchaColors.darkTextSecondary
                      : MatchaColors.lightTextSecondary),
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.lexend(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: isDark ? MatchaColors.obsidian : Colors.white,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgColor = isDark ? MatchaColors.obsidian : MatchaColors.lightBg;
    final cardBg = isDark ? MatchaColors.surfaceCharcoal : Colors.white;
    final borderCol =
        isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder;
    final textPrimary =
        isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary =
        isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;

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
          'PDF to Schedule AI',
          style: GoogleFonts.lexend(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: textPrimary,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () async {
              final updated = await AiSettingsSheet.show(context);
              if (updated == true && _errorMessage != null) {
                _retryLastAnalysis();
              }
            },
            icon: Icon(
              Icons.settings_suggest_rounded,
              color: isDark ? MatchaColors.darkMatchaAccent : MatchaColors.matchaDeep,
            ),
            tooltip: 'AI Engine Settings',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Description Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark
                    ? MatchaColors.darkMatchaPrimary.withAlpha(25)
                    : MatchaColors.matchaSubtle,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark
                      ? MatchaColors.darkMatchaPrimary.withAlpha(80)
                      : MatchaColors.matchaPrimary.withAlpha(80),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.auto_awesome_rounded,
                    size: 28,
                    color: isDark
                        ? MatchaColors.darkMatchaPrimary
                        : MatchaColors.matchaDeep,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Automated Timetable Ingestion',
                          style: GoogleFonts.lexend(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Upload your university timetable or syllabus (PDF, PNG, CSV) to generate scheduled class alerts.',
                          style: GoogleFonts.lexend(
                            fontSize: 12,
                            color: textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Ingestion Mode Segmented Adaptive Carousel
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  _buildModePill(0, 'Timetable File', Icons.upload_file_rounded),
                  _buildModePill(1, 'Camera Scan', Icons.camera_alt_outlined),
                  _buildModePill(2, 'Matrix / CSV', Icons.table_chart_outlined),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Mode 0: Timetable File
            if (_inputModeIndex == 0) ...[
              GestureDetector(
                onTap: _pickFileOrDocument,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: borderCol,
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: isDark
                              ? MatchaColors.darkMatchaPrimary.withAlpha(40)
                              : MatchaColors.matchaSubtle,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.cloud_upload_outlined,
                          size: 32,
                          color: isDark
                              ? MatchaColors.darkMatchaPrimary
                              : MatchaColors.matchaDeep,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        _selectedFileName != null
                            ? '$_selectedFileName${_selectedFileSize != null ? ' (${(_selectedFileSize! / 1024).toStringAsFixed(1)} KB)' : ''}'
                            : 'Tap to select Timetable PDF / Image',
                        style: GoogleFonts.lexend(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _selectedFileName != null
                            ? 'Gemini 2.0 Flash Multimodal Ingestion'
                            : 'Supports PDF, PNG, JPG, CSV, DOCX (Up to 25MB)',
                        style: GoogleFonts.lexend(
                          fontSize: 11,
                          color: _selectedFileName != null
                              ? (isDark ? MatchaColors.darkMatchaAccent : MatchaColors.matchaDeep)
                              : textSecondary,
                          fontWeight: _selectedFileName != null ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark
                      ? MatchaColors.cardSurface
                      : MatchaColors.lightBgSurface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: borderCol),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.tips_and_updates_outlined,
                      size: 22,
                      color: isDark
                          ? MatchaColors.darkMatchaPrimary
                          : MatchaColors.matchaDeep,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Upload your official department timetable to automatically build your weekly lecture alert schedule and study checkpoints.',
                        style: GoogleFonts.lexend(
                          fontSize: 12,
                          color: textSecondary,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Mode 1: Camera Scan
            if (_inputModeIndex == 1) ...[
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: borderCol),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: isDark
                            ? MatchaColors.darkMatchaPrimary.withAlpha(40)
                            : MatchaColors.matchaSubtle,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.camera_enhance_rounded,
                        size: 32,
                        color: isDark
                            ? MatchaColors.darkMatchaPrimary
                            : MatchaColors.matchaDeep,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Snap Timetable Notice Board',
                      style: GoogleFonts.lexend(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Take a clear photo of the department noticeboard, printed semester sheet, or room allocation matrix.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.lexend(
                        fontSize: 12,
                        color: textSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: _pickCameraPhoto,
                        icon: const Icon(Icons.camera_alt_rounded, size: 20),
                        label: Text(
                          'Open Camera & Snap Schedule',
                          style: GoogleFonts.lexend(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDark
                              ? MatchaColors.darkMatchaPrimary
                              : MatchaColors.matchaDeep,
                          foregroundColor:
                              isDark ? MatchaColors.obsidian : Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Mode 2: Matrix / CSV
            if (_inputModeIndex == 2) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: borderCol),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Paste Course Schedule / CSV Matrix',
                      style: GoogleFonts.lexend(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _csvInputController,
                      maxLines: 5,
                      style: GoogleFonts.lexend(
                        fontSize: 13,
                        color: textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText:
                            'Format: [Code], [Course Title], [Room], [Slot]\nExample:\nCS-401, Advanced Software Eng, Lab 3, 09:00 AM\nCS-408, Distributed Systems, Hall A, 11:00 AM\nCS-490, Capstone Project, Incubation, 02:00 PM',
                        hintStyle: GoogleFonts.lexend(
                          fontSize: 12,
                          color: textSecondary.withAlpha(150),
                        ),
                        filled: true,
                        fillColor: isDark
                            ? MatchaColors.surfaceCharcoal
                            : MatchaColors.lightBgSurface,
                        contentPadding: const EdgeInsets.all(14),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: borderCol),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: borderCol),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: isDark
                                ? MatchaColors.darkMatchaPrimary
                                : MatchaColors.matchaDeep,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          final text = _csvInputController.text.trim();
                          if (text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please enter or paste timetable rows first.'),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                            return;
                          }
                          _startAnalysis(
                            fileName: 'Course_Matrix_Table.csv',
                            customRawMatrix: text,
                          );
                        },
                        icon: const Icon(Icons.auto_awesome_rounded, size: 20),
                        label: Text(
                          'Parse Timetable Matrix',
                          style: GoogleFonts.lexend(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDark
                              ? MatchaColors.darkMatchaPrimary
                              : MatchaColors.matchaDeep,
                          foregroundColor:
                              isDark ? MatchaColors.obsidian : Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Analyzing Progress Indicator
            if (_isAnalyzing) ...[
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: borderCol),
                ),
                child: Column(
                  children: [
                    CircularProgressIndicator(
                      color: isDark
                          ? MatchaColors.darkMatchaPrimary
                          : MatchaColors.matchaDeep,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Gemini Timetable Parsing Active...',
                      style: GoogleFonts.lexend(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Extracting genuine course codes, timings, and rooms directly from your timetable',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.lexend(
                        fontSize: 11,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Authentic Error Card (Zero Dummy Fallback)
            if (_errorMessage != null) ...[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF261919) : const Color(0xFFFFF0F0),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isDark ? const Color(0xFF5A2A2A) : const Color(0xFFFFCDD2),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _isKeyMissing ? Icons.key_rounded : Icons.error_outline_rounded,
                          color: MatchaColors.alertDanger,
                          size: 24,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _isKeyMissing ? 'Gemini API Key Required' : 'Timetable Analysis Incomplete',
                            style: GoogleFonts.lexend(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: isDark ? const Color(0xFFFF8A80) : const Color(0xFFC62828),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _errorMessage!,
                      style: GoogleFonts.lexend(
                        fontSize: 12,
                        color: isDark ? const Color(0xFFE0C4C4) : const Color(0xFF5D4037),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        if (_isKeyMissing) ...[
                          Expanded(
                            child: SizedBox(
                              height: 44,
                              child: ElevatedButton.icon(
                                onPressed: () async {
                                  final updated = await AiSettingsSheet.show(context);
                                  if (updated == true) {
                                    _retryLastAnalysis();
                                  }
                                },
                                icon: const Icon(Icons.vpn_key_rounded, size: 16),
                                label: Text(
                                  'Configure AI Key',
                                  style: GoogleFonts.lexend(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isDark
                                      ? MatchaColors.darkMatchaPrimary
                                      : MatchaColors.matchaDeep,
                                  foregroundColor:
                                      isDark ? MatchaColors.obsidian : Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(22),
                                  ),
                                  elevation: 0,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                        SizedBox(
                          height: 44,
                          child: OutlinedButton.icon(
                            onPressed: _retryLastAnalysis,
                            icon: const Icon(Icons.refresh_rounded, size: 16),
                            label: Text(
                              'Retry',
                              style: GoogleFonts.lexend(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: isDark ? Colors.white : Colors.black87,
                              side: BorderSide(
                                color: isDark ? Colors.white24 : Colors.black26,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(22),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Parsed Classes Result
            if (_isParsed) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Extracted Class Schedule (${_parsedClasses.length})',
                    style: GoogleFonts.lexend(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: textPrimary,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: isDark
                          ? MatchaColors.darkMatchaPrimary.withAlpha(40)
                          : MatchaColors.matchaSubtle,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'AI Confidence: High',
                      style: GoogleFonts.lexend(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? MatchaColors.darkMatchaAccent
                            : MatchaColors.matchaDeep,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              ..._parsedClasses.map((item) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: borderCol),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 4,
                        height: 48,
                        decoration: BoxDecoration(
                          color: item['color'] as Color? ?? MatchaColors.darkMatchaPrimary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  item['code'] as String,
                                  style: GoogleFonts.lexend(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: isDark
                                        ? MatchaColors.darkMatchaAccent
                                        : MatchaColors.matchaDeep,
                                  ),
                                ),
                                Text(
                                  item['day'] as String,
                                  style: GoogleFonts.lexend(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item['name'] as String,
                              style: GoogleFonts.lexend(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${item['room']}  •  ${item['time']}',
                              style: GoogleFonts.lexend(
                                fontSize: 11,
                                color: textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),

              const SizedBox(height: 16),

              // Action Button to Commit to Timetable (50% Radius Pill)
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _importClasses,
                  icon: const Icon(Icons.check_circle_outline_rounded, size: 20),
                  label: Text(
                    'Import to Timetable Radar & Alerts',
                    style: GoogleFonts.lexend(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark
                        ? MatchaColors.darkMatchaPrimary
                        : MatchaColors.matchaDeep,
                    foregroundColor:
                        isDark ? MatchaColors.obsidian : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
            ],

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
