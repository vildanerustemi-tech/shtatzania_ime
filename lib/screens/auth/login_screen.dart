import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:moja_bremenost/widgets/custom_button.dart';
import 'package:moja_bremenost/widgets/custom_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;

  String _getMacedonianErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Не е пронајдена сметка со овој емаил.';
      case 'wrong-password':
        return 'Лозинката е неточна.';
      case 'invalid-email':
        return 'Емаил адресата не е валидна.';
      case 'user-disabled':
        return 'Оваа сметка е оневозможена.';
      case 'invalid-credential':
        return 'Погрешен емаил или лозинка.';
      case 'operation-not-allowed':
        return 'Најавување со емаил/лозинка не е овозможено.';
      case 'network-request-failed':
        return 'Проверете ја интернет конекцијата.';
      case 'too-many-requests':
        return 'Премногу обиди. Обидете се подоцна.';
      default:
        return 'Грешка при најава: $code';
    }
  }

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ве молиме пополнете ги сите полиња')),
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
          content: Text('Грешка при најава: ${e.code} - ${e.message}'),
        ),
      );
    } catch (e, stack) {
      debugPrint('LOGIN UNKNOWN ERROR: $e');
      debugPrint(stack.toString());

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Неочекувана грешка: $e')),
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
              const SizedBox(height: 60),
              Text(
                'Добредојдовте!',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Најавете се на вашата сметка за да продолжите.',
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
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, '/forgot-password'),
                  child: const Text('Ја заборавивте лозинката?'),
                ),
              ),
              const SizedBox(height: 32),
              CustomButton(
                text: 'Најава',
                isLoading: _isLoading,
                onPressed: _handleLogin,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Немате сметка?'),
                  TextButton(
                    onPressed: () => Navigator.pushNamed(context, '/signup'),
                    child: const Text('Регистрирај се'),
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
