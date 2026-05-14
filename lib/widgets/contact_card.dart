import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';

class ContactCard extends StatelessWidget {
  const ContactCard({super.key});

  final String _email = 'vildanerustemi@gmail.com';
  final String _whatsAppNumber = '38970220794';

  Future<void> _launchEmail(BuildContext context) async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: _email,
      query: Uri.encodeFull(
        'subject=Kërkesë nga aplikacioni Shtatzania Ime',
      ),
    );

    await _safeLaunch(context, emailUri, 'Nuk mund të hapet email aplikacioni');
  }

  Future<void> _launchWhatsApp(BuildContext context) async {
    // Direct app intent + fallback web
    final Uri whatsappAppUri = Uri.parse('whatsapp://send?phone=$_whatsAppNumber');
    final Uri whatsappWebUri = Uri.parse('https://wa.me/$_whatsAppNumber');

    if (await canLaunchUrl(whatsappAppUri)) {
      await launchUrl(
        whatsappAppUri,
        mode: LaunchMode.externalApplication,
      );
    } else {
      await _safeLaunch(context, whatsappWebUri, 'Nuk mund të hapet WhatsApp');
    }
  }

  Future<void> _safeLaunch(BuildContext context, Uri uri, String error) async {
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        throw error;
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: AppTheme.softCardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Na kontaktoni',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Për çdo pyetje ose sugjerim jemi gjithmonë këtu për ju.',
            style: TextStyle(
              fontSize: 13,
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 22),

          // EMAIL
          _ContactOptionTile(
            icon: Icons.email_rounded,
            label: 'Email Support',
            value: _email,
            color: AppTheme.primaryColor,
            onTap: () => _launchEmail(context),
          ),

          const SizedBox(height: 12),

          // WHATSAPP
          _ContactOptionTile(
            icon: Icons.chat_rounded,
            label: 'WhatsApp',
            value: '+389 70 220 794',
            color: const Color(0xFF25D366),
            onTap: () => _launchWhatsApp(context),
          ),
        ],
      ),
    );
  }
}

class _ContactOptionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final VoidCallback onTap;

  const _ContactOptionTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: color.withOpacity(0.15)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 12,
                offset: const Offset(0, 6),
              )
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 22),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: AppTheme.textTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}