import 'package:flutter/material.dart';
import '../../../../core/theme/colors.dart';
import 'otp_verification_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController(text: 'Zain-Ul-Abedin');
  final _emailController = TextEditingController(text: '24-st-038@students.ptut.edu.pk');
  final _rollNoController = TextEditingController(text: '24-ST-038');
  final _universityController = TextEditingController(text: 'Punjab Tianjin University of Technology');
  final _majorController = TextEditingController(text: 'Software Engineering Technology');
  final _passwordController = TextEditingController(text: 'SecurePass123!');
  bool _obscurePassword = true;
  bool _isLoading = false;

  void _handleRegister() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);
      await Future.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      setState(() => _isLoading = false);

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
    return Scaffold(
      backgroundColor: MatchaColors.lightBg,
      appBar: AppBar(
        backgroundColor: MatchaColors.lightBg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: MatchaColors.lightTextPrimary, size: 20),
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
                const Text(
                  'Join Syncra',
                  style: TextStyle(
                    color: MatchaColors.lightTextPrimary,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Enter your authentic university credentials to activate your academic streak profile.',
                  style: TextStyle(
                    color: MatchaColors.lightTextSecondary,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),

                // Full Name
                _buildFieldLabel('FULL NAME'),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Zain-Ul-Abedin',
                    prefixIcon: Icon(Icons.person_outline_rounded, color: MatchaColors.lightTextSecondary),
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
                    prefixIcon: Icon(Icons.email_outlined, color: MatchaColors.lightTextSecondary),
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
                    prefixIcon: Icon(Icons.badge_outlined, color: MatchaColors.lightTextSecondary),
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
                    prefixIcon: Icon(Icons.school_outlined, color: MatchaColors.lightTextSecondary),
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
                    prefixIcon: Icon(Icons.terminal_rounded, color: MatchaColors.lightTextSecondary),
                  ),
                  validator: (val) => val == null || val.trim().isEmpty ? 'Please enter your major' : null,
                ),
                const SizedBox(height: 16),

                // Password
                _buildFieldLabel('PASSWORD'),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    hintText: 'Minimum 6 characters',
                    prefixIcon: const Icon(Icons.lock_outline_rounded, color: MatchaColors.lightTextSecondary),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                        color: MatchaColors.lightTextSecondary,
                      ),
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                  validator: (val) => val == null || val.length < 6 ? 'Password must be at least 6 characters' : null,
                ),
                const SizedBox(height: 28),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleRegister,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MatchaColors.pillDark,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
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
