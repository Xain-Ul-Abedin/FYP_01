import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';

class DocsToTodoScreen extends ConsumerStatefulWidget {
  const DocsToTodoScreen({super.key});

  @override
  ConsumerState<DocsToTodoScreen> createState() => _DocsToTodoScreenState();
}

class _DocsToTodoScreenState extends ConsumerState<DocsToTodoScreen> {
  String? _selectedDocName;
  bool _isAnalyzing = false;
  bool _isParsed = false;

  final List<Map<String, dynamic>> _extractedTodos = [
    {
      'title': 'Read Chapter 4: Distributed Consistency Models',
      'priority': 'High',
      'category': 'Reading',
      'duration': '45 mins',
      'selected': true,
    },
    {
      'title': 'Implement Raft Consensus Leader Election in Go',
      'priority': 'High',
      'category': 'Coding Lab',
      'duration': '90 mins',
      'selected': true,
    },
    {
      'title': 'Draft Benchmark Performance Report with Latency Curves',
      'priority': 'Medium',
      'category': 'Documentation',
      'duration': '40 mins',
      'selected': true,
    },
    {
      'title': 'Submit Zip Archive to FAST Slate Portal before Friday 11:59 PM',
      'priority': 'High',
      'category': 'Submission',
      'duration': '15 mins',
      'selected': true,
    },
  ];

  void _startAnalysis(String docName) {
    HapticFeedback.mediumImpact();
    setState(() {
      _selectedDocName = docName;
      _isAnalyzing = true;
      _isParsed = false;
    });

    Future.delayed(const Duration(milliseconds: 2000), () {
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
          _isParsed = true;
        });
        HapticFeedback.heavyImpact();
      }
    });
  }

  void _importTodos() {
    HapticFeedback.lightImpact();
    final count = _extractedTodos.where((t) => t['selected'] == true).length;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$count Actionable Study Tasks added to your sprint backlog!',
          style: GoogleFonts.lexend(),
        ),
        backgroundColor: MatchaColors.matchaDeep,
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.of(context).pop();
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
          'Docs to Task AI',
          style: GoogleFonts.lexend(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: textPrimary,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Info Card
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
                    Icons.checklist_rtl_rounded,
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
                          'Syllabus & Assignment Breakdown',
                          style: GoogleFonts.lexend(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Turn lecture slides, project rubrics, and PDFs into actionable habit tasks and Pomodoro checkpoints.',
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

            // Dropzone Area
            GestureDetector(
              onTap: () {
                _startAnalysis('DS_Assignment_2_Consensus.pdf');
              },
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
                        Icons.description_outlined,
                        size: 32,
                        color: isDark
                            ? MatchaColors.darkMatchaPrimary
                            : MatchaColors.matchaDeep,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      _selectedDocName ?? 'Tap to select Assignment PDF or Rubric',
                      style: GoogleFonts.lexend(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Supports PDF, DOCX, TXT, PPTX, Markdown',
                      style: GoogleFonts.lexend(
                        fontSize: 11,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Sample Documents
            Text(
              'Sample Coursework Files',
              style: GoogleFonts.lexend(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _startAnalysis('CS408_Raft_Lab2_Specs.pdf'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: textPrimary,
                      side: BorderSide(color: borderCol),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      'CS408 Raft Specs',
                      style: GoogleFonts.lexend(fontSize: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _startAnalysis('ASE_Sprint3_Rubric.pdf'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: textPrimary,
                      side: BorderSide(color: borderCol),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      'ASE Sprint Rubric',
                      style: GoogleFonts.lexend(fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),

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
                      'Extracting Deliverables & Deadlines...',
                      style: GoogleFonts.lexend(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Structuring milestones into discrete 25-minute Pomodoro sprints',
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

            // Parsed Todos Result
            if (_isParsed) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Extracted Tasks (${_extractedTodos.length})',
                    style: GoogleFonts.lexend(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: textPrimary,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        final allSelected = _extractedTodos.every((t) => t['selected'] == true);
                        for (var t in _extractedTodos) {
                          t['selected'] = !allSelected;
                        }
                      });
                    },
                    child: Text(
                      'Toggle All',
                      style: GoogleFonts.lexend(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? MatchaColors.darkMatchaAccent
                            : MatchaColors.matchaDeep,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              ..._extractedTodos.map((todo) {
                final isChecked = todo['selected'] as bool;
                final priority = todo['priority'] as String;

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isChecked
                          ? (isDark
                              ? MatchaColors.darkMatchaPrimary.withAlpha(120)
                              : MatchaColors.matchaPrimary.withAlpha(120))
                          : borderCol,
                    ),
                  ),
                  child: Row(
                    children: [
                      Checkbox(
                        value: isChecked,
                        onChanged: (val) {
                          setState(() {
                            todo['selected'] = val ?? false;
                          });
                        },
                        activeColor: isDark
                            ? MatchaColors.darkMatchaPrimary
                            : MatchaColors.matchaDeep,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              todo['title'] as String,
                              style: GoogleFonts.lexend(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: priority == 'High'
                                        ? Colors.orange.withAlpha(30)
                                        : Colors.blue.withAlpha(30),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    priority,
                                    style: GoogleFonts.lexend(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: priority == 'High'
                                          ? Colors.orange
                                          : Colors.blue,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${todo['category']}  •  ${todo['duration']}',
                                  style: GoogleFonts.lexend(
                                    fontSize: 11,
                                    color: textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),

              const SizedBox(height: 16),

              // Action Button to Commit to Backlog
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _importTodos,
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
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.playlist_add_check_rounded, size: 22),
                      const SizedBox(width: 8),
                      Text(
                        'Import Tasks into Sprint Backlog',
                        style: GoogleFonts.lexend(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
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
