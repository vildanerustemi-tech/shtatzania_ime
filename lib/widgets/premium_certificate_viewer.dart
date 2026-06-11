import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';

class PremiumCertificateViewer extends StatelessWidget {
  final String babyName;
  final Map<String, String> cert;
  final String birthDate;
  final String birthTime;
  final String weight;
  final String height;
  final String gender;
  final String toothDate;
  final String toothAge;
  final String toothMessage;

  const PremiumCertificateViewer({
    super.key,
    required this.babyName,
    required this.cert,
    required this.birthDate,
    required this.birthTime,
    required this.weight,
    required this.height,
    required this.gender,
    required this.toothDate,
    required this.toothAge,
    required this.toothMessage,
  });

  @override
  Widget build(BuildContext context) {
    // Design for 1080x1920 canvas to match Story Studio and Basic Certificate export scale
    return AspectRatio(
      aspectRatio: 9 / 16,
      child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(
          width: 1080,
          height: 1920,
          child: Container(
            color: Colors.white,
            child: Stack(
              children: [
                // Background Aesthetic Patterns
                Positioned(
                  top: -150, left: -150,
                  child: CircleAvatar(
                    radius: 350, 
                    backgroundColor: BabyTheme.primary.withOpacity(0.04)
                  ),
                ),
                Positioned(
                  bottom: 100, right: -100,
                  child: Icon(
                    Icons.favorite_rounded, 
                    size: 400, 
                    color: BabyTheme.primary.withOpacity(0.03)
                  ),
                ),
                
                // Main Certificate Card
                Center(
                  child: Container(
                    width: 920,
                    padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 80),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(70),
                      border: Border.all(color: BabyTheme.primary.withOpacity(0.3), width: 16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08), 
                          blurRadius: 80, 
                          offset: const Offset(0, 30)
                        )
                      ],
                    ),
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: SizedBox(
                        width: 400,
                        child: _buildCertificateContent(),
                      ),
                    ),
                  ),
                ),
                
                // App Branding Footer
                Positioned(
                  bottom: 100, left: 0, right: 0,
                  child: Column(
                    children: [
                      const Icon(Icons.auto_awesome_rounded, color: BabyTheme.primary, size: 50),
                      const SizedBox(height: 20),
                      Text(
                        'SHTATZANIA IME',
                        style: TextStyle(
                          color: BabyTheme.textPrimary.withOpacity(0.5),
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCertificateContent() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.auto_awesome_rounded, color: BabyTheme.warning, size: 40),
        const SizedBox(height: 20),
        const FittedBox(
          fit: BoxFit.scaleDown,
          child: Text('CERTIFIKATË ARRITJEJE', style: TextStyle(letterSpacing: 4, fontWeight: FontWeight.w900, color: BabyTheme.textSecondary, fontSize: 12)),
        ),
        const SizedBox(height: 24),
        const Text('Kjo certifikatë i jepet me dashuri:', style: TextStyle(fontStyle: FontStyle.italic, fontSize: 13)),
        const SizedBox(height: 12),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(babyName, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: BabyTheme.primary, letterSpacing: -1)),
        ),
        const SizedBox(height: 20),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text('Për mbushjen e ${cert['title']}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: BabyTheme.textPrimary)),
        ),
        const SizedBox(height: 12),
        Text(cert['desc']!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: BabyTheme.textSecondary, height: 1.4)),
        
        // Custom Fields Display
        if (cert['type'] == 'birth') ...[
          const SizedBox(height: 24),
          _buildDetailRow('DATA E LINDJES', birthDate),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _buildDetailRow('ORA', birthTime)),
              Expanded(child: _buildDetailRow('PESHA', weight)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _buildDetailRow('GJATËSIA', height)),
              if (gender.isNotEmpty) Expanded(child: _buildDetailRow('GJINIA', gender)),
            ],
          ),
        ] else if (cert['type'] == 'tooth') ...[
          const SizedBox(height: 24),
          _buildDetailRow('DATA', toothDate),
          if (toothAge.isNotEmpty) ...[
            const SizedBox(height: 8),
            _buildDetailRow('MOSHA', toothAge),
          ],
          const SizedBox(height: 12),
          Text('"$toothMessage"', textAlign: TextAlign.center, style: const TextStyle(fontStyle: FontStyle.italic, color: BabyTheme.textSecondary, fontSize: 14)),
        ],

        const SizedBox(height: 32),
        const Divider(height: 1, color: BabyTheme.background),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(fit: BoxFit.scaleDown, child: Text(DateFormat('dd/MM/yyyy').format(DateTime.now()), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13))),
                  const Text('DATA E LËSHIMIT', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: BabyTheme.textSecondary)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  FittedBox(fit: BoxFit.scaleDown, child: Text('Shtatzania Ime', style: TextStyle(fontWeight: FontWeight.w900, color: BabyTheme.primary, fontSize: 13))),
                  Text('MOM & BABY', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: BabyTheme.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Column(
      children: [
        Text(value.isEmpty ? '---' : value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: BabyTheme.primary)),
        Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: BabyTheme.textSecondary)),
      ],
    );
  }
}
