import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';

class PremiumCertificateViewer extends StatelessWidget {
  final String languageCode;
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
    required this.languageCode,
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

  // Premium Luxury Design System
  static const kPrimary = Color(0xFFFF5F9E);
  static const kGold = Color(0xFFD4AF37);
  static const kGoldLight = Color(0xFFF1E5AC);
  static const kCream = Color(0xFFFFFDF7);
  static const kTextDark = Color(0xFF2D3142);
  static const kTextGrey = Color(0xFF6B7280);

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 9 / 16,
      child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(
          width: 1080,
          height: 1920,
          child: Container(
            color: kCream,
            child: Stack(
              children: [
                // 1. Luxury Background Texture
                Positioned.fill(
                  child: Opacity(
                    opacity: 0.05,
                    child: CustomPaint(painter: LuxuryPatternPainter()),
                  ),
                ),

                // 2. Elegant Gradients
                Positioned(
                  top: -300,
                  left: -300,
                  child: Container(
                    width: 900,
                    height: 900,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [kGold.withOpacity(0.15), Colors.transparent],
                      ),
                    ),
                  ),
                ),

                // 3. Ornate Frame
                Padding(
                  padding: const EdgeInsets.all(50.0),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: kGold.withOpacity(0.3), width: 3),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: kGold.withOpacity(0.7), width: 10),
                        ),
                        child: _buildCertificatePaper(),
                      ),
                    ),
                  ),
                ),

                // 4. Corner Ornaments
                const Positioned(top: 30, left: 30, child: CornerOrnament(rotation: 0)),
                const Positioned(top: 30, right: 30, child: CornerOrnament(rotation: 1.5708)),
                const Positioned(bottom: 30, left: 30, child: CornerOrnament(rotation: 4.7124)),
                const Positioned(bottom: 30, right: 30, child: CornerOrnament(rotation: 3.1416)),

                // 5. Luxury Footer
                Positioned(
                  bottom: 110,
                  left: 0,
                  right: 0,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: kGold.withOpacity(0.4), width: 2),
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(color: kGold.withOpacity(0.2), blurRadius: 20),
                          ],
                        ),
                        child: const Icon(Icons.auto_awesome_rounded, color: kGold, size: 44),
                      ),
                      const SizedBox(height: 24),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 40),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'SHTATZANIA IME • KEEPSAKE PREMIUM',
                            style: GoogleFonts.montserrat(
                              color: kTextGrey.withOpacity(0.5),
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 10,
                            ),
                          ),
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

  Widget _buildCertificatePaper() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 90, vertical: 110),
      child: Column(
        children: [
          // Header Accent
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(width: 120, height: 2, color: kGold.withOpacity(0.4)),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Icon(Icons.stars_rounded, color: kGold, size: 40),
              ),
              Container(width: 120, height: 2, color: kGold.withOpacity(0.4)),
            ],
          ),
          const SizedBox(height: 70),

          // Title: Large Premium Serif
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              (languageCode == 'en' ? 'CERTIFICATE OF ACHIEVEMENT' : 'CERTIFIKATË ARRITJEJE'),
              textAlign: TextAlign.center,
              style: GoogleFonts.playfairDisplay(
                fontSize: 58,
                fontWeight: FontWeight.w900,
                color: kGold,
                letterSpacing: 8,
              ),
            ),
          ),
          const SizedBox(height: 45),

          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              (languageCode == 'en' ? 'This certificate is lovingly awarded to:' : 'Kjo certifikatë i jepet me shumë dashuri:'),
              textAlign: TextAlign.center,
              style: GoogleFonts.playfairDisplay(
                fontSize: 36,
                fontStyle: FontStyle.italic,
                color: kTextGrey,
              ),
            ),
          ),
          const SizedBox(height: 90),

          // Baby Name: Large Emotional Highlight
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              babyName.toUpperCase(),
              style: GoogleFonts.dancingScript(
                fontSize: 150,
                fontWeight: FontWeight.w900,
                color: kPrimary,
                letterSpacing: -2,
              ),
            ),
          ),

          const SizedBox(height: 90),

          // Milestone Detail Header
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              (languageCode == 'en' ? 'For the wonderful achievement:' : 'Për arritjen e mrekullueshme:'),
              style: GoogleFonts.inter(
                fontSize: 32,
                color: kTextGrey.withOpacity(0.8),
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(height: 28),

          // Milestone Title
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              cert['title']?.toUpperCase() ?? '',
              textAlign: TextAlign.center,
              style: GoogleFonts.playfairDisplay(
                fontSize: 76,
                fontWeight: FontWeight.w900,
                color: kTextDark,
                letterSpacing: 2,
              ),
            ),
          ),
          const SizedBox(height: 35),

          // Description
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 50),
            child: Text(
              cert['desc'] ?? '',
              textAlign: TextAlign.center,
              style: GoogleFonts.playfairDisplay(
                fontSize: 38,
                color: kTextGrey,
                height: 1.6,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),

          const Spacer(),

          // 6. Dynamic Information Section
          _buildDynamicInformation(),

          const SizedBox(height: 90),

          // 7. Signature & Date Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: _buildSignatureBlock(
                  (languageCode == 'en' ? 'DATE OF ISSUE' : 'DATA E LËSHIMIT'),
                  DateFormat('dd.MM.yyyy').format(DateTime.now()),
                ),
              ),

              const SizedBox(width: 20),
              // Official Golden Seal
              _buildGoldenSeal(),
              const SizedBox(width: 20),

              Expanded(
                child: _buildSignatureBlock(
                  (languageCode == 'en' ? 'COMMUNITY' : 'KOMUNITETI'),
                  'SHTATZANIA IME',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDynamicInformation() {
    if (cert['type'] == 'birth') {
      return Container(
        padding: const EdgeInsets.all(45),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF7FA).withOpacity(0.5),
          borderRadius: BorderRadius.circular(45),
          border: Border.all(color: kGold.withOpacity(0.15)),
        ),
        child: Column(
          children: [
            _buildInfoRow((languageCode == 'en' ? 'BORN ON' : 'LINDUR MË'), birthDate.toUpperCase()),
            const SizedBox(height: 35),
            Row(
              children: [
                Expanded(child: _buildInfoRow((languageCode == 'en' ? 'TIME' : 'ORA'), birthTime)),
                Container(width: 2, height: 70, color: kGold.withOpacity(0.2)),
                Expanded(child: _buildInfoRow((languageCode == 'en' ? 'WEIGHT' : 'PESHA'), weight)),
                Container(width: 2, height: 70, color: kGold.withOpacity(0.2)),
                Expanded(child: _buildInfoRow((languageCode == 'en' ? 'HEIGHT' : 'GJATËSIA'), height)),
              ],
            ),
          ],
        ),
      );
    } else if (cert['type'] == 'tooth') {
      return Column(
        children: [
          _buildInfoRow((languageCode == 'en' ? 'FIRST TOOTH DATE' : 'DATA E DHËMBIT TË PARË'), toothDate),
          const SizedBox(height: 30),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
            decoration: BoxDecoration(
              border: Border.all(color: kPrimary.withOpacity(0.1)),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '"$toothMessage"',
              textAlign: TextAlign.center,
              style: GoogleFonts.playfairDisplay(
                fontSize: 42,
                color: kPrimary,
                fontWeight: FontWeight.w700,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      );
    }

    // Default generic info for other milestones
    return Column(
      children: [
        Container(width: 80, height: 3, color: kGold.withOpacity(0.2)),
        const SizedBox(height: 24),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            DateFormat('dd MMMM yyyy', languageCode == 'en' ? 'en' : 'sq').format(DateTime.now()),
            style: GoogleFonts.inter(
              fontSize: 34,
              fontWeight: FontWeight.w800,
              color: kTextDark,
            ),
          ),
        ),
        Text(
          (languageCode == 'en' ? 'ACHIEVEMENT DAY' : 'DITA E ARRTJES'),
          style: GoogleFonts.montserrat(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: kGold,
            letterSpacing: 3,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value.isEmpty ? '---' : value,
            style: GoogleFonts.inter(
              fontSize: 52,
              fontWeight: FontWeight.w900,
              color: kTextDark,
            ),
          ),
        ),
        const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: GoogleFonts.montserrat(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: kGold,
              letterSpacing: 2,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSignatureBlock(String label, String value) {
    final bool isEnd = label == 'KOMUNITETI' || label == 'COMMUNITY';
    return Column(
      crossAxisAlignment: isEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: GoogleFonts.playfairDisplay(
              fontSize: 38,
              fontWeight: FontWeight.w900,
              color: kTextDark,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          constraints: const BoxConstraints(maxWidth: 260),
          height: 2,
          color: kGold.withOpacity(0.4)
        ),
        const SizedBox(height: 10),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: GoogleFonts.montserrat(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: kGold,
              letterSpacing: 2,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGoldenSeal() {
    return Container(
      width: 220,
      height: 220,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: kGold.withOpacity(0.4), width: 5),
        boxShadow: [
          BoxShadow(
            color: kGold.withOpacity(0.2),
            blurRadius: 30,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: 180,
          height: 180,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [kGold, kGoldLight, kGold],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: const Icon(Icons.verified_rounded, color: Colors.white, size: 100),
        ),
      ),
    );
  }
}

class CornerOrnament extends StatelessWidget {
  final double rotation;
  const CornerOrnament({super.key, required this.rotation});

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: rotation,
      child: Icon(
        Icons.flare_rounded,
        color: const Color(0xFFD4AF37).withOpacity(0.5),
        size: 140,
      ),
    );
  }
}

class LuxuryPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD4AF37)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    const spacing = 130.0;
    for (var i = 0; i < size.width; i += spacing.toInt()) {
      for (var j = 0; j < size.height; j += spacing.toInt()) {
        canvas.drawCircle(Offset(i.toDouble(), j.toDouble()), 2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
