import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/widgets/custom_button.dart';
import 'package:shtatzania_ime_new/widgets/custom_text_field.dart';
import 'package:shtatzania_ime_new/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _nameController = TextEditingController();
  final _babyNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final AuthService _authService = AuthService();
  bool _isLoading = false;

  String _getAlbanianErrorMessage(String code) {
    switch (code) {
      case 'email-already-in-use': return 'Ky email është tashmë në përdorim.';
      case 'invalid-email': return 'Email-i nuk është i vlefshëm.';
      case 'weak-password': return 'Fjalëkalimi është shumë i dobët.';
      default: return 'Ndodhi një gabim gjatë regjistrimit.';
    }
  }

  void _handleSignup() async {
    final name = _nameController.text.trim();
    final babyName = _babyNameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      _showError('Ju lutem plotësoni të gjitha fushat e detyrueshme');
      return;
    }
    if (password != confirmPassword) {
      _showError('Fjalëkalimet nuk përputhen');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await _authService.signUp(
        email: email, 
        password: password, 
        name: name,
        babyName: babyName.isNotEmpty ? babyName : 'Bebi',
      );
      if (mounted) Navigator.pushNamedAndRemoveUntil(context, '/main', (route) => false);
    } on FirebaseAuthException catch (e) {
      if (mounted) _showError(_getAlbanianErrorMessage(e.code));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _navigateToLogin() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: _navigateToLogin,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Krijo Llogari',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 28),
              ),
              const SizedBox(height: 12),
              Text(
                'Filloni udhëtimin tuaj të mrekullueshëm me ne.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 40),
              CustomTextField(
                controller: _nameController,
                label: 'Emri i plotë (Mami)',
                prefixIcon: Icons.person_outline_rounded,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _babyNameController,
                label: 'Emri i bebit (Fakultative)',
                prefixIcon: Icons.child_care_rounded,

              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _emailController,
                label: 'Email',
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _passwordController,
                label: 'Fjalëkalimi',
                prefixIcon: Icons.lock_outline_rounded,
                obscureText: true,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _confirmPasswordController,
                label: 'Konfirmo fjalëkalimin',
                prefixIcon: Icons.lock_reset_rounded,
                obscureText: true,
              ),
              const SizedBox(height: 40),
              CustomButton(
                text: 'Regjistrohu',
                isLoading: _isLoading,
                onPressed: _handleSignup,
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Keni një llogari?', style: TextStyle(color: AppTheme.textSecondary)),
                  TextButton(
                    onPressed: _navigateToLogin,
                    child: const Text(
                      'Hyr tani',
                      style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
