import 'package:flutter/material.dart';
import 'package:moja_bremenost/widgets/custom_button.dart';
import 'package:moja_bremenost/widgets/custom_text_field.dart';
import 'package:moja_bremenost/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final AuthService _authService = AuthService();
  bool _isLoading = false;

  String _getAlbanianErrorMessage(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Овој емаил веќе се користи.';
      case 'invalid-email':
        return 'Емаил адресата не е валидна.';
      case 'operation-not-allowed':
        return 'Регистрацијата со емаил/лозинка не е овозможена.';
      case 'weak-password':
        return 'Лозинката е премногу слаба.';
      default:
        return 'Се појави грешка при регистрација. Обидете се повторно.';
    }
  }

  void _handleSignup() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      _showError('Ве молиме пополнете ги сите полиња');
      return;
    }

    if (password != confirmPassword) {
      _showError('Лозинките не се совпаѓаат');
      return;
    }

    if (password.length < 6) {
      _showError('Лозинката мора да има најмалку 6 карактери');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await _authService.signUp(
        email: email,
        password: password,
        name: name,
      );
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/main', (route) => false);
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        _showError(_getAlbanianErrorMessage(e.code));
      }
    } catch (e) {
      if (mounted) {
        _showError('Се појави неочекувана грешка.');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: Theme.of(context).colorScheme.primary),
      ),
      extendBodyBehindAppBar: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Регистрирај се',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Креирајте сметка за да го започнете вашето патување.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                    ),
              ),
              const SizedBox(height: 40),
              CustomTextField(
                controller: _nameController,
                label: 'Име и презиме',
                prefixIcon: Icons.person_outline,
              ),
              const SizedBox(height: 20),
              CustomTextField(
                controller: _emailController,
                label: 'Емаил',
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 20),
              CustomTextField(
                controller: _passwordController,
                label: 'Лозинка',
                prefixIcon: Icons.lock_outline,
                obscureText: true,
              ),
              const SizedBox(height: 20),
              CustomTextField(
                controller: _confirmPasswordController,
                label: 'Потврди лозинка',
                prefixIcon: Icons.lock_reset_outlined,
                obscureText: true,
              ),
              const SizedBox(height: 40),
              CustomButton(
                text: 'Регистрирај се',
                isLoading: _isLoading,
                onPressed: _handleSignup,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Веќе имате сметка?'),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Најава'),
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
