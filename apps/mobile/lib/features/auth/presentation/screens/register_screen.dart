import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  final _nameController = TextEditingController(text: 'Zain-Ul-Abedin');
  final _emailController = TextEditingController(text: '24-st-038@ptut.edu.pk');
  final _rollNoController = TextEditingController(text: '24-ST-038');
  final _passwordController = TextEditingController();

  String _selectedUniversity = 'Punjab Tianjin University of Technology (PTUT)';
  String _selectedMajor = 'Software Engineering Technology';

  bool _obscurePassword = true;
  PasswordStrengthLevel _passwordStrength = PasswordStrengthLevel.none;

  final List<String> _universities = [
    'Punjab Tianjin University of Technology (PTUT)',
    'National University of Sciences & Technology (NUST)',
    'FAST National University',
    'COMSATS University Islamabad',
    'University of Engineering & Technology (UET)',
    'Other Institution',
  ];

  final List<String> _majors = [
    'Software Engineering Technology',
    'Computer Science',
    'Information Technology',
    'Electrical Engineering Technology',
    'Mechanical Engineering Technology',
    'Other Discipline',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _rollNoController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onPasswordChanged(String value) {
    setState(() {
      _passwordStrength = AuthValidators.evaluatePasswordStrength(value);
    });
  }

  void _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    final email = _emailController.text.trim();
    final name = _nameController.text.trim();

    final success = await ref.read(authControllerProvider.notifier).register(
          name: name,
          email: email,
          rollNo: _rollNoController.text.trim().toUpperCase(),
          university: _selectedUniversity,
          major: _selectedMajor,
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
          'Student Registration',
          style: TextStyle(
            color: textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: isDark ? 'Switch to Light Theme' : 'Switch to Dark Theme',
            onPressed: () {
              ref.read(themeModeProvider.notifier).toggleTheme();
            },
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              color: textPrimary,
              size: 22,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Banner
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? MatchaColors.cardSurface : MatchaColors.lightCardAccent.withAlpha(120),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: borderColor),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: brandGreen.withAlpha(40),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.school_rounded,
                          color: brandGreen,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Verified Student Account',
                              style: TextStyle(
                                color: textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Unlock academic sprints, team syncs, and streak protection.',
                              style: TextStyle(
                                color: textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // 1. Full Name
                AuthTextField(
                  label: 'Full Name',
                  hintText: 'e.g. Zain-Ul-Abedin',
                  controller: _nameController,
                  keyboardType: TextInputType.name,
                  isDark: isDark,
                  prefixIcon: Icon(
                    Icons.person_outline_rounded,
                    color: textSecondary,
                    size: 20,
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Please enter your full name';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 18),

                // 2. Student Roll Number / ID
                AuthTextField(
                  label: 'Student ID / Roll Number',
                  hintText: 'e.g. 24-ST-038',
                  controller: _rollNoController,
                  keyboardType: TextInputType.text,
                  isDark: isDark,
                  prefixIcon: Icon(
                    Icons.badge_outlined,
                    color: textSecondary,
                    size: 20,
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Please enter your student roll number';
                    }
                    if (!AuthValidators.isValidStudentId(val)) {
                      return 'Please enter a valid format (e.g. 24-ST-038)';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 18),

                // 3. Academic Email
                AuthTextField(
                  label: 'Academic Email',
                  hintText: 'e.g. 24-st-038@ptut.edu.pk',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  isDark: isDark,
                  prefixIcon: Icon(
                    Icons.mail_outline_rounded,
                    color: textSecondary,
                    size: 20,
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Please enter your academic email';
                    }
                    if (!AuthValidators.isValidEmail(val)) {
                      return 'Please enter a valid academic email address';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 18),

                // 4. University Selector
                Text(
                  'University / Institution',
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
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
                      style: TextStyle(
                        color: textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                      items: _universities.map((uni) {
                        return DropdownMenuItem(
                          value: uni,
                          child: Text(uni, maxLines: 1, overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedUniversity = val);
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // 5. Department / Major Selector
                Text(
                  'Major / Department',
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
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
                      style: TextStyle(
                        color: textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                      items: _majors.map((m) {
                        return DropdownMenuItem(
                          value: m,
                          child: Text(m, maxLines: 1, overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedMajor = val);
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // 6. Password & Live Strength Meter
                AuthTextField(
                  label: 'Password',
                  hintText: 'Create a strong password',
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  isDark: isDark,
                  onChanged: _onPasswordChanged,
                  prefixIcon: Icon(
                    Icons.lock_outline_rounded,
                    color: textSecondary,
                    size: 20,
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: textSecondary,
                      size: 20,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                  validator: (val) {
                    if (val == null || val.isEmpty) {
                      return 'Please create a password';
                    }
                    if (val.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                ),

                PasswordStrengthBar(strength: _passwordStrength),

                const SizedBox(height: 32),

                // Primary Register Button
                SizedBox(
                  height: 54,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _handleRegister,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: pillBg,
                      foregroundColor: pillFg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                      elevation: 0,
                    ),
                    child: isLoading
                        ? SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor: AlwaysStoppedAnimation<Color>(pillFg),
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Create Student Account',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(Icons.arrow_forward_rounded, size: 20),
                            ],
                          ),
                  ),
                ),

                const SizedBox(height: 20),

                // Already Have an Account Link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Already registered? ',
                      style: TextStyle(
                        color: textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(),
                          ),
                        );
                      },
                      child: Text(
                        'Sign In',
                        style: TextStyle(
                          color: brandGreen,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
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
