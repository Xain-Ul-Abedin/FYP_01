import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../domain/validators/auth_validators.dart';
import '../providers/auth_provider.dart';
import '../providers/auth_state.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/password_strength_bar.dart';
import 'login_screen.dart';
import 'otp_verification_screen.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _rollNoController = TextEditingController();
  final _contactController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _specificUniController = TextEditingController();
  final _specificMajorController = TextEditingController();

  String _selectedUniversity = 'Punjab Tianjin University of Technology (PTUT)';
  String _selectedMajor = 'Software Engineering Technology';
  String _selectedGender = 'Male';
  String _selectedBatch = '2024-2028';
  DateTime? _selectedDob;
  int? _computedAge;

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreedToTerms = false;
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

  final List<String> _batches = [
    '2024-2028',
    '2023-2027',
    '2022-2026',
    '2021-2025',
    'Postgraduate / MS',
  ];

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
    super.dispose();
  }

  void _onPasswordChanged(String value) {
    setState(() {
      _passwordStrength = AuthValidators.evaluatePasswordStrength(value);
    });
  }

  Future<void> _pickDateOfBirth() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 19, now.month, now.day),
      firstDate: DateTime(now.year - 50),
      lastDate: DateTime(now.year - 15),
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
      final age = now.year - picked.year - ((now.month < picked.month || (now.month == picked.month && now.day < picked.day)) ? 1 : 0);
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

  void _handleGoogleRegistration() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _GoogleAuthCompletionSheet(
        onComplete: (gName, gEmail, gRoll, gUni, gMajor, gContact) {
          setState(() {
            _nameController.text = gName;
            _emailController.text = gEmail;
            _rollNoController.text = gRoll;
            _contactController.text = gContact;
            if (_universities.contains(gUni)) {
              _selectedUniversity = gUni;
            } else {
              _selectedUniversity = 'Other Institution';
              _specificUniController.text = gUni;
            }
            if (_majors.contains(gMajor)) {
              _selectedMajor = gMajor;
            } else {
              _selectedMajor = 'Other Discipline';
              _specificMajorController.text = gMajor;
            }
          });
        },
      ),
    );
  }

  void _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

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

    FocusScope.of(context).unfocus();
    final email = _emailController.text.trim();
    final name = _nameController.text.trim();
    final uni = _selectedUniversity == 'Other Institution'
        ? _specificUniController.text.trim()
        : _selectedUniversity;
    final major = _selectedMajor == 'Other Discipline'
        ? _specificMajorController.text.trim()
        : _selectedMajor;

    final success = await ref.read(authControllerProvider.notifier).register(
          name: name,
          email: email,
          rollNo: _rollNoController.text.trim().toUpperCase(),
          university: uni,
          major: major,
          password: _passwordController.text,
        );

    if (success && mounted) {
      await ref.read(authControllerProvider.notifier).sendOtp(email);
      if (mounted) {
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
    final pillBg = isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.pillDark;
    final pillFg = isDark ? MatchaColors.obsidian : Colors.white;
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
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Student Scholar Registration',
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
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Quick Google Sign In Option
                OutlinedButton.icon(
                  onPressed: _handleGoogleRegistration,
                  icon: const Icon(Icons.g_mobiledata_rounded, size: 28, color: Colors.blueAccent),
                  label: Text(
                    'Continue with Google Workspace',
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: borderColor, width: 1.2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(child: Divider(color: borderColor)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text('or fill student profile', style: TextStyle(color: textSecondary, fontSize: 11)),
                    ),
                    Expanded(child: Divider(color: borderColor)),
                  ],
                ),

                const SizedBox(height: 16),

                // 1. Full Name
                AuthTextField(
                  label: 'Full Name',
                  hintText: 'e.g. Zain Ul Abedin',
                  controller: _nameController,
                  keyboardType: TextInputType.name,
                  isDark: isDark,
                  prefixIcon: Icon(Icons.person_outline_rounded, color: textSecondary, size: 20),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Full name is required';
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // 2. Student ID / Roll Number
                AuthTextField(
                  label: 'Student ID / Roll Number',
                  hintText: 'e.g. 24-ST-038',
                  controller: _rollNoController,
                  keyboardType: TextInputType.text,
                  isDark: isDark,
                  prefixIcon: Icon(Icons.badge_outlined, color: textSecondary, size: 20),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Student ID is required';
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // 3. Academic Email
                AuthTextField(
                  label: 'Academic Email',
                  hintText: 'e.g. 24-st-038@students.ptut.edu.pk',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  isDark: isDark,
                  prefixIcon: Icon(Icons.mail_outline_rounded, color: textSecondary, size: 20),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Academic email is required';
                    if (!AuthValidators.isValidEmail(val)) return 'Please enter a valid email';
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // 4. Contact Number & Gender (Two Columns)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: AuthTextField(
                        label: 'Contact Number',
                        hintText: '+92 300 1234567',
                        controller: _contactController,
                        keyboardType: TextInputType.phone,
                        isDark: isDark,
                        prefixIcon: Icon(Icons.phone_outlined, color: textSecondary, size: 18),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return 'Phone required';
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
                          Text('Gender', style: TextStyle(color: textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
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
                                items: ['Male', 'Female', 'Other'].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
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

                // 5. Date of Birth & Computed Age
                Text('Date of Birth & Age', style: TextStyle(color: textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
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
                                  ? 'Select Date of Birth'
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

                // 6. University Selector
                Text('University / Campus', style: TextStyle(color: textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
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
                      icon: Icon(Icons.keyboard_arrow_down_rounded, color: textSecondary),
                      style: TextStyle(color: textPrimary, fontSize: 13, fontWeight: FontWeight.w500),
                      items: _universities.map((uni) {
                        return DropdownMenuItem(value: uni, child: Text(uni, maxLines: 1, overflow: TextOverflow.ellipsis));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedUniversity = val);
                      },
                    ),
                  ),
                ),

                // If "Other Institution" selected -> Open Specific University Input
                if (_selectedUniversity == 'Other Institution') ...[
                  const SizedBox(height: 12),
                  AuthTextField(
                    label: 'Specify University / Campus Name',
                    hintText: 'e.g. Information Technology University',
                    controller: _specificUniController,
                    isDark: isDark,
                    validator: (val) {
                      if (_selectedUniversity == 'Other Institution' && (val == null || val.trim().isEmpty)) {
                        return 'Please enter your institution name';
                      }
                      return null;
                    },
                  ),
                ],

                const SizedBox(height: 16),

                // 7. Major / Department Selector
                Text('Major / Degree Program', style: TextStyle(color: textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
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
                      icon: Icon(Icons.keyboard_arrow_down_rounded, color: textSecondary),
                      style: TextStyle(color: textPrimary, fontSize: 13, fontWeight: FontWeight.w500),
                      items: _majors.map((m) {
                        return DropdownMenuItem(value: m, child: Text(m, maxLines: 1, overflow: TextOverflow.ellipsis));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedMajor = val);
                      },
                    ),
                  ),
                ),

                // If "Other Discipline" selected -> Open Specific Major Input
                if (_selectedMajor == 'Other Discipline') ...[
                  const SizedBox(height: 12),
                  AuthTextField(
                    label: 'Specify Major / Discipline Name',
                    hintText: 'e.g. Cyber Security & Forensics',
                    controller: _specificMajorController,
                    isDark: isDark,
                    validator: (val) {
                      if (_selectedMajor == 'Other Discipline' && (val == null || val.trim().isEmpty)) {
                        return 'Please enter your discipline name';
                      }
                      return null;
                    },
                  ),
                ],

                const SizedBox(height: 16),

                // 8. Academic Batch
                Text('Academic Batch / Graduation Year', style: TextStyle(color: textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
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
                      value: _selectedBatch,
                      isExpanded: true,
                      dropdownColor: cardBg,
                      icon: Icon(Icons.keyboard_arrow_down_rounded, color: textSecondary),
                      style: TextStyle(color: textPrimary, fontSize: 13, fontWeight: FontWeight.w500),
                      items: _batches.map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(),
                      onChanged: (val) => setState(() => _selectedBatch = val!),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // 9. Password
                AuthTextField(
                  label: 'Password',
                  hintText: 'Create a strong password',
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  isDark: isDark,
                  onChanged: _onPasswordChanged,
                  prefixIcon: Icon(Icons.lock_outline_rounded, color: textSecondary, size: 20),
                  suffixIcon: IconButton(
                    icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: textSecondary, size: 20),
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  ),
                  validator: (val) {
                    if (val == null || val.isEmpty) return 'Password is required';
                    if (val.length < 6) return 'Password must be at least 6 characters';
                    return null;
                  },
                ),

                PasswordStrengthBar(strength: _passwordStrength),

                const SizedBox(height: 16),

                // 10. Confirm Password
                AuthTextField(
                  label: 'Confirm Password',
                  hintText: 'Re-enter your password',
                  controller: _confirmPasswordController,
                  obscureText: _obscureConfirmPassword,
                  isDark: isDark,
                  prefixIcon: Icon(Icons.lock_reset_rounded, color: textSecondary, size: 20),
                  suffixIcon: IconButton(
                    icon: Icon(_obscureConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: textSecondary, size: 20),
                    onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                  ),
                  validator: (val) {
                    if (val == null || val.isEmpty) return 'Please confirm your password';
                    if (val != _passwordController.text) return 'Passwords do not match';
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // 11. Terms and Privacy Agreement Checkbox
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Checkbox(
                      value: _agreedToTerms,
                      activeColor: brandGreen,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                      onChanged: (val) => setState(() => _agreedToTerms = val ?? false),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: _showTermsDialog,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: RichText(
                            text: TextSpan(
                              text: 'I agree to the ',
                              style: TextStyle(color: textSecondary, fontSize: 12),
                              children: [
                                TextSpan(
                                  text: 'Terms of Service, Privacy Policy & Local Device Permissions',
                                  style: TextStyle(color: brandGreen, fontWeight: FontWeight.bold, decoration: TextDecoration.underline),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Primary Create Account Button
                SizedBox(
                  height: 54,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _handleRegister,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: pillBg,
                      foregroundColor: pillFg,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                      elevation: 0,
                    ),
                    child: isLoading
                        ? SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5, valueColor: AlwaysStoppedAnimation<Color>(pillFg)),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('Create Student Account', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                              SizedBox(width: 8),
                              Icon(Icons.arrow_forward_rounded, size: 20),
                            ],
                          ),
                  ),
                ),

                const SizedBox(height: 20),

                // Already Registered Link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Already registered? ', style: TextStyle(color: textSecondary, fontSize: 13)),
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (_) => const LoginScreen()),
                        );
                      },
                      child: Text('Sign In', style: TextStyle(color: brandGreen, fontSize: 13, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Google Profile Completion Sheet
class _GoogleAuthCompletionSheet extends StatefulWidget {
  final Function(String name, String email, String rollNo, String uni, String major, String contact) onComplete;

  const _GoogleAuthCompletionSheet({required this.onComplete});

  @override
  State<_GoogleAuthCompletionSheet> createState() => _GoogleAuthCompletionSheetState();
}

class _GoogleAuthCompletionSheetState extends State<_GoogleAuthCompletionSheet> {
  final _rollController = TextEditingController();
  final _contactController = TextEditingController();
  final _uniController = TextEditingController(text: 'Punjab Tianjin University of Technology (PTUT)');
  final _majorController = TextEditingController(text: 'Software Engineering Technology');

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF1B231D),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Complete Student Scholar Profile',
            style: GoogleFonts.lexend(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 6),
          Text(
            'Google account authenticated (student@gmail.com). Please provide your institutional identification.',
            style: GoogleFonts.lexend(fontSize: 12, color: MatchaColors.darkTextSecondary),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _rollController,
            style: const TextStyle(color: Colors.white, fontSize: 13),
            decoration: InputDecoration(
              labelText: 'Student Roll No / ID',
              labelStyle: const TextStyle(color: MatchaColors.darkTextSecondary),
              filled: true,
              fillColor: const Color(0xFF131715),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _contactController,
            style: const TextStyle(color: Colors.white, fontSize: 13),
            decoration: InputDecoration(
              labelText: 'Contact Phone Number',
              labelStyle: const TextStyle(color: MatchaColors.darkTextSecondary),
              filled: true,
              fillColor: const Color(0xFF131715),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              if (_rollController.text.isEmpty) return;
              widget.onComplete(
                'Student Scholar',
                'scholar@gmail.com',
                _rollController.text.trim(),
                _uniController.text.trim(),
                _majorController.text.trim(),
                _contactController.text.trim(),
              );
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: MatchaColors.darkMatchaPrimary,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text('Save & Continue Registration'),
          ),
        ],
      ),
    );
  }
}
