import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shtatzania_ime_new/services/locale_provider.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';
import '../l10n/generated/app_localizations.dart';

class LanguageSelectionScreen extends StatelessWidget {
  const LanguageSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.language_rounded,
                size: 80,
                color: AppTheme.primaryColor,
              ),
              const SizedBox(height: 32),
              Text(
                l10n.selectLanguage,
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              _buildLanguageOption(
                context,
                title: 'Shqip',
                locale: const Locale('sq'),
                isSelected: context.watch<LocaleProvider>().locale?.languageCode == 'sq' || 
                           context.watch<LocaleProvider>().locale == null,
              ),
              const SizedBox(height: 16),
              _buildLanguageOption(
                context,
                title: 'English',
                locale: const Locale('en'),
                isSelected: context.watch<LocaleProvider>().locale?.languageCode == 'en',
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    // Default to sq if none selected
                    if (context.read<LocaleProvider>().locale == null) {
                      context.read<LocaleProvider>().setLocale(const Locale('sq'));
                    }
                    Navigator.pushReplacementNamed(context, '/onboarding');
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(l10n.continueBtn),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageOption(
    BuildContext context, {
    required String title,
    required Locale locale,
    required bool isSelected,
  }) {
    return InkWell(
      onTap: () {
        context.read<LocaleProvider>().setLocale(locale);
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor.withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppTheme.primaryColor : Colors.grey.shade300,
            width: 2,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? AppTheme.primaryColor : AppTheme.textPrimary,
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle_rounded,
                color: AppTheme.primaryColor,
              ),
          ],
        ),
      ),
    );
  }
}
