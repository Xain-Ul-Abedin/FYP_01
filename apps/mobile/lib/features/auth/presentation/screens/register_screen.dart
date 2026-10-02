import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/colors.dart';
import '../providers/auth_provider.dart';
import 'otp_verification_screen.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController(text: 'Zain-Ul-Abedin');
  final _emailController = TextEditingController(text: '24-st-038@students.ptut.edu.pk');
  final _rollNoController = TextEditingController(text: '24-ST-038');
  final _universityController = TextEditingController(text: 'Punjab Tianjin University of Technology');
  final _majorController = TextEditingController(text: 'Software Engineering Technology');
  final _passwordController = TextEditingController(text: 'SecurePass123!');
  bool _obscurePassword = true;
  bool _isLoading = false;

  double get _passwordStrength {
    final p = _passwordController.text;
    if (p.isEmpty) return 0.0;
    double s = 0.2;
    if (p.length >= 8) s += 0.3;
    if (RegExp(r'[A-Z]').hasMatch(p)) s += 0.2;
    if (RegExp(r'[0-9]').hasMatch(p)) s += 0.15;
    if (RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(p)) s += 0.15;
    return s.clamp(0.0, 1.0);
  }

  void _handleRegister() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);
      final success = await ref.read(authControllerProvider.notifier).register(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        rollNo: _rollNoController.text.trim(),
        university: _universityController.text.trim(),
        major: _majorController.text.trim(),
        password: _passwordController.text,
      );
      setState(() => _isLoading = false);

      if (success && mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => OtpVerificationScreen(
              email: _emailController.text.trim(),
              isNewRegistration: true,
            ),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _rollNoController.dispose();
    _universityController.dispose();
    _majorController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strength = _passwordStrength;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Create Student Account'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Join Syncra',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(height: 6),
                Text(
                  'Enter your authentic university credentials to activate your academic streak profile.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),

                // Full Name
                _buildFieldLabel('FULL NAME'),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Zain-Ul-Abedin',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                  validator: (val) => val == null || val.trim().isEmpty ? 'Please enter your name' : null,
                ),
                const SizedBox(height: 16),

                // Student Email
                _buildFieldLabel('OFFICIAL STUDENT EMAIL'),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    hintText: 'e.g. 24-st-038@students.ptut.edu.pk',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Please enter your student email';
                    if (!val.contains('@')) return 'Please enter a valid email address';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Roll Number / Student ID
                _buildFieldLabel('ROLL NUMBER / STUDENT ID'),
                TextFormField(
                  controller: _rollNoController,
                  decoration: const InputDecoration(
                    hintText: 'e.g. 24-ST-038',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                  validator: (val) => val == null || val.trim().isEmpty ? 'Please enter your roll number' : null,
                ),
                const SizedBox(height: 16),

                // University Name
                _buildFieldLabel('UNIVERSITY / INSTITUTION'),
                TextFormField(
                  controller: _universityController,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Punjab Tianjin University of Technology',
                    prefixIcon: Icon(Icons.school_outlined),
                  ),
                  validator: (val) => val == null || val.trim().isEmpty ? 'Please enter your university' : null,
                ),
                const SizedBox(height: 16),

                // Academic Major
                _buildFieldLabel('ACADEMIC MAJOR'),
                TextFormField(
                  controller: _majorController,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Software Engineering Technology',
                    prefixIcon: Icon(Icons.terminal_rounded),
                  ),
                  validator: (val) => val == null || val.trim().isEmpty ? 'Please enter your major' : null,
                ),
                const SizedBox(height: 16),

                // Password
                _buildFieldLabel('PASSWORD'),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Minimum 6 characters',
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      ),
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                  validator: (val) => val == null || val.length < 6 ? 'Password must be at least 6 characters' : null,
                ),
                const SizedBox(height: 8),

                // Password Strength Indicator
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: strength,
                    minHeight: 4,
                    backgroundColor: MatchaColors.lightBorder,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      strength > 0.7
                          ? MatchaColors.matchaDeep
                          : (strength > 0.4 ? MatchaColors.alertWarning : MatchaColors.alertDanger),
                    ),
                  ),
                ),
                const SizedBox(height: 28),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleRegister,
                    child: _isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                          )
                        : const Text(
                            'Create Account & Verify',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Text(
        text,
        style: const TextStyle(
          color: MatchaColors.lightTextSecondary,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.0,
        ),
      ),
    );
  }
}
