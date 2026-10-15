import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/theme/typography.dart';
import '../../../avatar/presentation/providers/avatar_provider.dart';
import '../../domain/validators/auth_validators.dart';
import '../providers/auth_provider.dart';
import '../providers/auth_state.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/password_strength_bar.dart';
import 'login_screen.dart';
import 'otp_verification_screen.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  final String? initialEmail;
  final String? initialName;
  final bool isGoogleAuth;

  const RegisterScreen({
    super.key,
    this.initialEmail,
    this.initialName,
    this.isGoogleAuth = false,
  });

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKeyStep1 = GlobalKey<FormState>();
  final _formKeyStep2 = GlobalKey<FormState>();
  final _formKeyStep3 = GlobalKey<FormState>();

  int _currentStep = 0; // 0 = Security, 1 = Academic, 2 = Personal & Bio

  String _selectedPfpId = 'pfp_glass_bubble_01';
  String? _customPhotoPath;

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _rollNoController = TextEditingController();
  final _contactController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _specificUniController = TextEditingController();
  final _specificMajorController = TextEditingController();
  final _bioController = TextEditingController();

  String _selectedUniversity = 'Punjab Tianjin University of Technology (PTUT)';
  String _selectedMajor = 'Software Engineering Technology';
  String _selectedSemester = '1st Semester';
  String _selectedGender = 'Male';
  DateTime? _selectedDob;
  int? _computedAge;

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreedToTerms = false;
  bool _isSubmitting = false;
  PasswordStrengthLevel _passwordStrength = PasswordStrengthLevel.none;

  final List<String> _universities = [
    'Punjab Tianjin University of Technology (PTUT)',
    'National University of Sciences & Technology (NUST)',
    'FAST National University',
    'COMSATS University Islamabad',
    'University of Engineering & Technology (UET)',
    'Lahore University of Management Sciences (LUMS)',
    'Other Institution',
  ];

  final List<String> _majors = [
    'Software Engineering Technology',
    'Computer Science',
    'Information Technology',
    'Electrical Engineering Technology',
    'Mechanical Engineering Technology',
    'Data Science & AI',
    'Other Discipline',
  ];

  final List<String> _semesters = [
    '1st Semester',
    '2nd Semester',
    '3rd Semester',
    '4th Semester',
    '5th Semester',
    '6th Semester',
    '7th Semester',
    '8th Semester',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialEmail != null && widget.initialEmail!.isNotEmpty) {
      _emailController.text = widget.initialEmail!;
    }
    if (widget.initialName != null && widget.initialName!.isNotEmpty) {
      _nameController.text = widget.initialName!;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _rollNoController.dispose();
    _contactController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _specificUniController.dispose();
    _specificMajorController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _onPasswordChanged(String value) {
    setState(() {
      _passwordStrength = AuthValidators.evaluatePasswordStrength(value);
    });
  }

  Future<void> _pickDateOfBirth() async {
    final now = DateTime.now();
    final initialDate = _selectedDob ?? DateTime(now.year - 20, 1, 1);
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(now.year - 60),
      lastDate: DateTime(now.year - 14),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: MatchaColors.darkMatchaPrimary,
              onPrimary: Colors.black,
              surface: MatchaColors.surfaceCharcoal,
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final age = now.year -
          picked.year -
          ((now.month < picked.month || (now.month == picked.month && now.day < picked.day)) ? 1 : 0);
      setState(() {
        _selectedDob = picked;
        _computedAge = age;
      });
    }
  }

  void _showTermsDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: MatchaColors.surfaceCharcoal,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          'Terms of Service & Privacy Policy',
          style: GoogleFonts.lexend(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '1. Student Privacy & Data Custody\n'
                'Syncra securely stores your university profile, habit streaks, and timetable schedules. No personal student records are monetized or exfiltrated.\n\n'
                '2. Device Permissions\n'
                '• Notifications: Push alerts for habit reminders, timetable classes, and streak freeze warnings.\n'
                '• Local Storage: Offline habit sync and avatar config caching.\n'
                '• Audio & Haptics: Tactile feedback on habit check and timer completion.\n\n'
                '3. Academic Honor Code\n'
                'You agree to use Syncra for authentic academic productivity and collaborative syllabus accountability.',
                style: GoogleFonts.lexend(fontSize: 12, height: 1.5, color: MatchaColors.darkTextSecondary),
              ),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              setState(() => _agreedToTerms = true);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: MatchaColors.darkMatchaPrimary,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text('I Agree & Accept'),
          ),
        ],
      ),
    );
  }

  void _goToStep2() {
    if (!_formKeyStep1.currentState!.validate()) return;
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Passwords do not match. Please verify your password confirmation.',
            style: GoogleFonts.lexend(),
          ),
          backgroundColor: Colors.redAccent.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    setState(() => _currentStep = 1);
  }

  void _goToStep3() {
    if (!_formKeyStep2.currentState!.validate()) return;
    setState(() => _currentStep = 2);
  }

  void _handleRegister() async {
    if (_isSubmitting) return;

    if (!_formKeyStep3.currentState!.validate()) return;

    if (_selectedDob == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please select your Date of Birth.',
            style: GoogleFonts.lexend(),
          ),
          backgroundColor: Colors.orange.shade800,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (!_agreedToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please review and agree to the Terms & Privacy Policy to register.',
            style: GoogleFonts.lexend(),
          ),
          backgroundColor: Colors.orange.shade800,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    FocusScope.of(context).unfocus();

    try {
      final email = _emailController.text.trim();
      final name = _nameController.text.trim();
      final uni = _selectedUniversity == 'Other Institution'
          ? _specificUniController.text.trim()
          : _selectedUniversity;
      final major = _selectedMajor == 'Other Discipline'
          ? _specificMajorController.text.trim()
          : _selectedMajor;

      final semesterNumber = int.tryParse(_selectedSemester.replaceAll(RegExp(r'[^0-9]'), '')) ?? 1;

      final success = await ref.read(authControllerProvider.notifier).register(
            name: name,
            email: email,
            rollNo: _rollNoController.text.trim().toUpperCase(),
            university: uni,
            major: major,
            password: _passwordController.text,
            semester: semesterNumber,
            bio: _bioController.text.trim(),
            gender: _selectedGender,
            dob: _selectedDob?.toIso8601String(),
            phoneNumber: _contactController.text.trim(),
          );

      if (success && mounted) {
        if (_customPhotoPath != null) {
          await ref.read(avatarControllerProvider.notifier).selectCustomPhoto(_customPhotoPath!);
        } else {
          await ref.read(avatarControllerProvider.notifier).selectPfp(_selectedPfpId);
        }

        final currentAuthState = ref.read(authControllerProvider);
        if (mounted) {
          if (currentAuthState is Authenticated) {
            // Automatically verified: return to root
            Navigator.of(context).popUntil((route) => route.isFirst);
          } else {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => OtpVerificationScreen(
                  email: email,
                  studentName: name,
                ),
              ),
            );
          }
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState is AuthLoading;

    final bgColor = isDark ? MatchaColors.obsidian : MatchaColors.lightBg;
    final textPrimary = isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary = isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;
    final cardBg = isDark ? MatchaColors.surfaceCharcoal : Colors.white;
    final borderColor = isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder;
    final brandGreen = isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaPrimary;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: textPrimary,
            size: 20,
          ),
          onPressed: () {
            if (_currentStep == 2) {
              setState(() => _currentStep = 1);
            } else if (_currentStep == 1) {
              setState(() => _currentStep = 0);
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
        title: Text(
          'Student Registration',
          style: TextStyle(
            color: textPrimary,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. 3-Step Progress Indicator Bar
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        _buildStepPill(0, '1. Security', Icons.lock_outline_rounded, brandGreen, textPrimary, textSecondary, borderColor),
                        const SizedBox(width: 6),
                        _buildStepPill(1, '2. Academic', Icons.school_outlined, brandGreen, textPrimary, textSecondary, borderColor),
                        const SizedBox(width: 6),
                        _buildStepPill(2, '3. Personal', Icons.person_outline_rounded, brandGreen, textPrimary, textSecondary, borderColor),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: (_currentStep + 1) / 3.0,
                        backgroundColor: borderColor,
                        valueColor: AlwaysStoppedAnimation<Color>(brandGreen),
                        minHeight: 4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Step 0: Security & Credentials
              if (_currentStep == 0) ...[
                Form(
                  key: _formKeyStep1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.isGoogleAuth) ...[
                        Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: brandGreen.withAlpha(isDark ? 40 : 25),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: brandGreen, width: 1.2),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: Color(0xFF4285F4),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.check_rounded, color: Colors.white, size: 14),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Google Account Connected',
                                      style: GoogleFonts.lexend(fontSize: 12.5, fontWeight: FontWeight.bold, color: textPrimary),
                                    ),
                                    Text(
                                      '${widget.initialEmail} • Complete all fields to finish registering',
                                      style: GoogleFonts.lexend(fontSize: 11, color: textSecondary),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      Text(
                        'Create Security Credentials',
                        style: AppTypography.bubbleHeading(fontSize: 22, color: textPrimary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Step 1 of 3: Enter your name, academic email, and password.',
                        style: GoogleFonts.lexend(fontSize: 12, color: textSecondary),
                      ),
                      const SizedBox(height: 20),

                      // Full Student Name
                      AuthTextField(
                        label: 'Full Student Name *',
                        hintText: 'e.g. Zain Ul Abedin',
                        controller: _nameController,
                        isDark: isDark,
                        prefixIcon: Icon(Icons.person_outline_rounded, color: textSecondary, size: 20),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return 'Full name is required *';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Academic Email
                      AuthTextField(
                        label: 'Academic Email Address *',
                        hintText: 'e.g. 24-st-038@students.ptut.edu.pk',
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        isDark: isDark,
                        prefixIcon: Icon(Icons.mail_outline_rounded, color: textSecondary, size: 20),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return 'Academic email is required *';
                          if (!AuthValidators.isValidEmail(val)) return 'Please enter a valid email format';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Password
                      AuthTextField(
                        label: 'Master Password *',
                        hintText: 'Minimum 8 characters with numbers & symbols',
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        isDark: isDark,
                        prefixIcon: Icon(Icons.lock_outline_rounded, color: textSecondary, size: 20),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                            color: textSecondary,
                            size: 20,
                          ),
                          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                        ),
                        onChanged: _onPasswordChanged,
                        validator: (val) {
                          if (val == null || val.isEmpty) return 'Password is required *';
                          if (val.length < 6) return 'Password must be at least 6 characters';
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      PasswordStrengthBar(
                        strength: _passwordStrength,
                      ),
                      const SizedBox(height: 16),

                      // Confirm Password
                      AuthTextField(
                        label: 'Confirm Master Password *',
                        hintText: 'Re-enter your master password',
                        controller: _confirmPasswordController,
                        obscureText: _obscureConfirmPassword,
                        isDark: isDark,
                        prefixIcon: Icon(Icons.shield_outlined, color: textSecondary, size: 20),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureConfirmPassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                            color: textSecondary,
                            size: 20,
                          ),
                          onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty) return 'Please confirm your password *';
                          if (val != _passwordController.text) return 'Passwords do not match';
                          return null;
                        },
                      ),
                      const SizedBox(height: 28),

                      // Continue Button
                      ElevatedButton(
                        onPressed: _goToStep2,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: brandGreen,
                          foregroundColor: const Color(0xFF151C16),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          elevation: 0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Next: Academic Identity',
                              style: GoogleFonts.lexend(fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward_rounded, size: 18),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Step 1: Academic Identity
              if (_currentStep == 1) ...[
                Form(
                  key: _formKeyStep2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Academic Identity',
                        style: AppTypography.bubbleHeading(fontSize: 22, color: textPrimary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Step 2 of 3: Provide your authentic campus and semester details.',
                        style: GoogleFonts.lexend(fontSize: 12, color: textSecondary),
                      ),
                      const SizedBox(height: 20),

                      // Full Name
                      AuthTextField(
                        label: 'Full Name *',
                        hintText: 'e.g. Zain Ul Abedin',
                        controller: _nameController,
                        keyboardType: TextInputType.name,
                        isDark: isDark,
                        prefixIcon: Icon(Icons.person_outline_rounded, color: textSecondary, size: 20),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return 'Full name is required *';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Student ID / Roll Number
                      AuthTextField(
                        label: 'Student ID / Roll Number *',
                        hintText: 'e.g. 24-ST-038',
                        controller: _rollNoController,
                        keyboardType: TextInputType.text,
                        isDark: isDark,
                        prefixIcon: Icon(Icons.badge_outlined, color: textSecondary, size: 20),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return 'Student ID is required *';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // University Selector
                      Text('University / Institution *', style: TextStyle(color: textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: borderColor),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedUniversity,
                            isExpanded: true,
                            dropdownColor: cardBg,
                            style: TextStyle(color: textPrimary, fontSize: 13),
                            items: _universities
                                .map((u) => DropdownMenuItem(value: u, child: Text(u, overflow: TextOverflow.ellipsis)))
                                .toList(),
                            onChanged: (val) => setState(() => _selectedUniversity = val!),
                          ),
                        ),
                      ),
                      if (_selectedUniversity == 'Other Institution') ...[
                        const SizedBox(height: 10),
                        AuthTextField(
                          label: 'Specify Institution Name *',
                          hintText: 'e.g. Oxford University',
                          controller: _specificUniController,
                          isDark: isDark,
                          validator: (val) {
                            if (_selectedUniversity == 'Other Institution' && (val == null || val.trim().isEmpty)) {
                              return 'Please specify your institution *';
                            }
                            return null;
                          },
                        ),
                      ],
                      const SizedBox(height: 16),

                      // Major Selector
                      Text('Academic Major / Program *', style: TextStyle(color: textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: borderColor),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedMajor,
                            isExpanded: true,
                            dropdownColor: cardBg,
                            style: TextStyle(color: textPrimary, fontSize: 13),
                            items: _majors
                                .map((m) => DropdownMenuItem(value: m, child: Text(m, overflow: TextOverflow.ellipsis)))
                                .toList(),
                            onChanged: (val) => setState(() => _selectedMajor = val!),
                          ),
                        ),
                      ),
                      if (_selectedMajor == 'Other Discipline') ...[
                        const SizedBox(height: 10),
                        AuthTextField(
                          label: 'Specify Major Name *',
                          hintText: 'e.g. Biomedical Informatics',
                          controller: _specificMajorController,
                          isDark: isDark,
                          validator: (val) {
                            if (_selectedMajor == 'Other Discipline' && (val == null || val.trim().isEmpty)) {
                              return 'Please specify your major *';
                            }
                            return null;
                          },
                        ),
                      ],
                      const SizedBox(height: 16),

                      // Current Semester Dropdown
                      Text('Current Academic Semester *', style: TextStyle(color: textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: borderColor),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedSemester,
                            isExpanded: true,
                            dropdownColor: cardBg,
                            style: TextStyle(color: textPrimary, fontSize: 13),
                            items: _semesters
                                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                                .toList(),
                            onChanged: (val) => setState(() => _selectedSemester = val!),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Buttons Row
                      Row(
                        children: [
                          Expanded(
                            flex: 1,
                            child: OutlinedButton(
                              onPressed: () => setState(() => _currentStep = 0),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: borderColor),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              ),
                              child: Text('Back', style: GoogleFonts.lexend(color: textPrimary)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton(
                              onPressed: _goToStep3,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: brandGreen,
                                foregroundColor: const Color(0xFF151C16),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                elevation: 0,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Next: Personal & Bio',
                                    style: GoogleFonts.lexend(fontSize: 14, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(Icons.arrow_forward_rounded, size: 18),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],

              // Step 2: Personal Profile & Bio
              if (_currentStep == 2) ...[
                Form(
                  key: _formKeyStep3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Personal Details & Bio',
                        style: AppTypography.bubbleHeading(fontSize: 22, color: textPrimary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Step 3 of 3: Set your personal details and academic bio.',
                        style: GoogleFonts.lexend(fontSize: 12, color: textSecondary),
                      ),
                      const SizedBox(height: 20),

                      // Contact Number & Gender
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 3,
                            child: AuthTextField(
                              label: 'Contact Phone *',
                              hintText: '+92 300 1234567',
                              controller: _contactController,
                              keyboardType: TextInputType.phone,
                              isDark: isDark,
                              prefixIcon: Icon(Icons.phone_outlined, color: textSecondary, size: 18),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) return 'Phone required *';
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Gender *', style: TextStyle(color: textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: cardBg,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: borderColor),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: _selectedGender,
                                      isExpanded: true,
                                      dropdownColor: cardBg,
                                      style: TextStyle(color: textPrimary, fontSize: 12, fontWeight: FontWeight.w500),
                                      items: ['Male', 'Female', 'Other']
                                          .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                                          .toList(),
                                      onChanged: (val) => setState(() => _selectedGender = val!),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Date of Birth & Computed Age
                      Text('Date of Birth & Age *', style: TextStyle(color: textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      GestureDetector(
                        onTap: _pickDateOfBirth,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: borderColor),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.calendar_month_rounded, color: brandGreen, size: 18),
                                  const SizedBox(width: 10),
                                  Text(
                                    _selectedDob == null
                                        ? 'Select Date of Birth *'
                                        : '${_selectedDob!.day}/${_selectedDob!.month}/${_selectedDob!.year}',
                                    style: TextStyle(
                                      color: _selectedDob == null ? textSecondary : textPrimary,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                              if (_computedAge != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: brandGreen.withAlpha(40),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '$_computedAge yrs',
                                    style: TextStyle(color: brandGreen, fontSize: 11, fontWeight: FontWeight.w700),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Profile Picture (PFP) Selector
                      Text('Choose Starting Profile Picture (PFP)', style: TextStyle(color: textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: borderColor),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 52,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: brandGreen, width: 2),
                                  ),
                                  child: ClipOval(
                                    child: _customPhotoPath != null
                                        ? Image.file(File(_customPhotoPath!), fit: BoxFit.cover)
                                        : Image.asset('assets/avatars/$_selectedPfpId.png', fit: BoxFit.cover),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _customPhotoPath != null ? 'Custom Photo' : 'Starter Avatar',
                                        style: GoogleFonts.lexend(fontSize: 12.5, fontWeight: FontWeight.bold, color: textPrimary),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Select an avatar or upload photo',
                                        style: GoogleFonts.lexend(fontSize: 11, color: textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () async {
                                    try {
                                      final picker = ImagePicker();
                                      final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
                                      if (picked != null) {
                                        setState(() => _customPhotoPath = picked.path);
                                      }
                                    } catch (_) {}
                                  },
                                  icon: const Icon(Icons.upload_file_rounded, size: 14),
                                  label: Text('Upload', style: GoogleFonts.lexend(fontSize: 11, fontWeight: FontWeight.bold)),
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(color: brandGreen),
                                    foregroundColor: brandGreen,
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              physics: const BouncingScrollPhysics(),
                              child: Row(
                                children: [
                                  'pfp_glass_bubble_01',
                                  'pfp_glass_bubble_02',
                                  'pfp_glass_bubble_03',
                                  'pfp_glass_bubble_04',
                                  'pfp_glass_bubble_05',
                                ].map((pfpId) {
                                  final isSelected = _customPhotoPath == null && _selectedPfpId == pfpId;
                                  return GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _selectedPfpId = pfpId;
                                        _customPhotoPath = null;
                                      });
                                    },
                                    child: Container(
                                      margin: const EdgeInsets.only(right: 10),
                                      padding: const EdgeInsets.all(2.5),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: isSelected ? brandGreen : borderColor,
                                          width: isSelected ? 2.5 : 1.2,
                                        ),
                                      ),
                                      child: ClipOval(
                                        child: Image.asset(
                                          'assets/avatars/$pfpId.png',
                                          width: 44,
                                          height: 44,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Student Bio / Focus Motto
                      AuthTextField(
                        label: 'Student Bio / Focus Motto',
                        hintText: 'e.g. Striving for high academic velocity and mastery.',
                        controller: _bioController,
                        isDark: isDark,
                        prefixIcon: Icon(Icons.edit_note_rounded, color: textSecondary, size: 20),
                      ),
                      const SizedBox(height: 20),

                      // Terms and Privacy Policy Checkbox
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Checkbox(
                            value: _agreedToTerms,
                            activeColor: brandGreen,
                            checkColor: Colors.black,
                            onChanged: (val) => setState(() => _agreedToTerms = val ?? false),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: _showTermsDialog,
                              child: Text.rich(
                                TextSpan(
                                  text: 'I agree to the ',
                                  style: TextStyle(color: textSecondary, fontSize: 12),
                                  children: [
                                    TextSpan(
                                      text: 'Terms of Service & Privacy Policy',
                                      style: TextStyle(
                                        color: brandGreen,
                                        fontWeight: FontWeight.w600,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Action Buttons (Back + Register)
                      Row(
                        children: [
                          Expanded(
                            flex: 1,
                            child: OutlinedButton(
                              onPressed: () => setState(() => _currentStep = 1),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: borderColor),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              ),
                              child: Text('Back', style: GoogleFonts.lexend(color: textPrimary)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton(
                              onPressed: (isLoading || _isSubmitting) ? null : _handleRegister,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: brandGreen,
                                foregroundColor: const Color(0xFF151C16),
                                disabledBackgroundColor: brandGreen.withAlpha(160),
                                disabledForegroundColor: const Color(0xFF151C16).withAlpha(180),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                elevation: 0,
                              ),
                              child: (isLoading || _isSubmitting)
                                  ? Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const SizedBox(
                                          height: 18,
                                          width: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.2,
                                            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF151C16)),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          'Creating Account...',
                                          style: GoogleFonts.lexend(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF151C16),
                                          ),
                                        ),
                                      ],
                                    )
                                  : Text(
                                      'Create Account',
                                      style: GoogleFonts.lexend(fontSize: 14, fontWeight: FontWeight.bold),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // Existing Account Login Navigation
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Already a student scholar? ', style: TextStyle(color: textSecondary, fontSize: 13)),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    ),
                    child: Text(
                      'Log in',
                      style: TextStyle(
                        color: brandGreen,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepPill(
    int stepIndex,
    String title,
    IconData icon,
    Color brandGreen,
    Color textPrimary,
    Color textSecondary,
    Color borderColor,
  ) {
    final isDone = _currentStep > stepIndex;
    final isActive = _currentStep == stepIndex;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? brandGreen.withOpacity(0.18)
              : (isDone ? brandGreen.withOpacity(0.08) : Colors.transparent),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isActive ? brandGreen : (isDone ? brandGreen.withOpacity(0.4) : borderColor),
            width: 1.2,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isDone ? Icons.check_circle_rounded : icon,
              size: 13,
              color: isActive || isDone ? brandGreen : textSecondary,
            ),
            const SizedBox(width: 4),
            Text(
              title,
              style: GoogleFonts.lexend(
                fontSize: 10.5,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                color: isActive ? textPrimary : textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
