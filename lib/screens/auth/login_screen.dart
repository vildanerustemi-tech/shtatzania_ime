import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shtatzania_ime_new/widgets/custom_button.dart';
import 'package:shtatzania_ime_new/widgets/custom_text_field.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;

  String _getAlbanianErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Nuk u gjet asnjë llogari me këtë email.';
      case 'wrong-password':
        return 'Fjalëkalimi është i pasaktë.';
      case 'invalid-email':
        return 'Email-i nuk është i vlefshëm.';
      case 'user-disabled':
        return 'Kjo llogari është çaktivizuar.';
      case 'invalid-credential':
        return 'Email ose fjalëkalim i gabuar.';
      case 'operation-not-allowed':
        return 'Login me email/password nuk është aktivizuar në Firebase.';
      case 'network-request-failed':
        return 'Kontrollo internetin.';
      case 'too-many-requests':
        return 'Shumë tentativa. Provo më vonë.';
      default:
        return 'Gabim login: $code';
    }
  }

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ju lutem plotësoni të gjitha fushat')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (!mounted) return;

      Navigator.pushNamedAndRemoveUntil(
        context,
        '/main',
            (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      debugPrint('LOGIN AUTH ERROR CODE: ${e.code}');
      debugPrint('LOGIN AUTH ERROR MESSAGE: ${e.message}');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_getAlbanianErrorMessage(e.code)),
        ),
      );
    } catch (e, stack) {
      debugPrint('LOGIN UNKNOWN ERROR: $e');
      debugPrint(stack.toString());

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gabim i papritur: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Premium Signup Section at the TOP
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/signup'),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                  decoration: AppTheme.soft3DCardDecoration.copyWith(
                    color: AppTheme.primaryColor.withOpacity(0.08),
                    border: Border.all(
                      color: AppTheme.primaryColor.withOpacity(0.2),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Nuk ke llogari?',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppTheme.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Regjistrohu tani',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 48),
              Text(
                'Mirësevini!',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Hyni në llogarinë tuaj për të vazhduar.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withOpacity(0.6),
                ),
              ),
              const SizedBox(height: 48),
              CustomTextField(
                controller: _emailController,
                label: 'Email',
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 20),
              CustomTextField(
                controller: _passwordController,
                label: 'Fjalëkalimi',
                prefixIcon: Icons.lock_outline,
                obscureText: true,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, '/forgot-password'),
                  child: const Text('Keni harruar fjalëkalimin?'),
                ),
              ),
              const SizedBox(height: 32),
              CustomButton(
                text: 'Hyr',
                isLoading: _isLoading,
                onPressed: _handleLogin,
              ),
              const SizedBox(height: 40),
              // Optional bottom version for UX consistency
              Center(
                child: Text(
                  'Ke llogari? Kyçu',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary.withOpacity(0.7),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
