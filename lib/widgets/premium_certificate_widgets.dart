import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CertificateFrame extends StatelessWidget {
  final Widget child;
  final Color borderColor;
  final double borderWidth;

  const CertificateFrame({
    super.key,
    required this.child,
    this.borderColor = const Color(0xFFD4AF37),
    this.borderWidth = 12.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: borderColor.withOpacity(0.4),
          width: 2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: borderColor.withOpacity(0.7),
              width: borderWidth,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

class PremiumCertificateCard extends StatelessWidget {
  final String title;
  final String desc;
  final String? type;
  final String heroTag;
  final VoidCallback onTap;
  final VoidCallback? onShare;
  final String? date;

  const PremiumCertificateCard({
    super.key,
    required this.title,
    required this.desc,
    required this.heroTag,
    this.type,
    required this.onTap,
    this.onShare,
    this.date,
  });

  static const kPrimary = Color(0xFFFF5F9E);
  static const kGold = Color(0xFFD4AF37);
  static const kTextDark = Color(0xFF2D3142);
  static const kTextGrey = Color(0xFF6B7280);
  static const kChampagne = Color(0xFFFDF5E6);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: kPrimary.withOpacity(0.08),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Hero(
                  tag: heroTag,
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          kChampagne,
                          Colors.white,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Opacity(
                          opacity: 0.05,
                          child: Icon(Icons.flare_rounded, size: 120, color: kGold),
                        ),
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: kGold.withOpacity(0.1),
                                blurRadius: 20,
                                offset: const Offset(0, 5),
                              )
                            ],
                          ),
                          child: Icon(
                            _getIconForType(type),
                            size: 42,
                            color: kPrimary,
                          ),
                        ),
                        Positioned(
                          top: 16,
                          right: 16,
                          child: MilestoneBadge(type: type),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.playfairDisplay(
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                        color: kTextDark,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    if (date != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          date!,
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            color: kPrimary,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    Text(
                      desc,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        color: kTextGrey.withOpacity(0.8),
                        height: 1.3,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: _buildSmallAction(
                            icon: Icons.visibility_outlined,
                            label: Localizations.localeOf(context).languageCode == 'en' ? 'View' : 'Shiko',
                            onTap: onTap,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: _buildSmallAction(
                            icon: Icons.share_outlined,
                            label: Localizations.localeOf(context).languageCode == 'en' ? 'Share' : 'Nda',
                            onTap: onShare ?? () {},
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSmallAction({required IconData icon, required String label, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF7FA).withOpacity(0.5),
          borderRadius: BorderRadius.circular(100),
          border: Border.all(color: kPrimary.withOpacity(0.1)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: kPrimary),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: kPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIconForType(String? type) {
    switch (type) {
      case 'birth': return Icons.auto_awesome_rounded;
      case 'tooth': return Icons.sentiment_very_satisfied_rounded;
      default: return Icons.favorite_rounded;
    }
  }
}

class MilestoneBadge extends StatelessWidget {
  final String? type;
  const MilestoneBadge({super.key, this.type});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.2), width: 1),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4),
        ],
      ),
      child: const Icon(Icons.workspace_premium_rounded, size: 14, color: Color(0xFFD4AF37)),
    );
  }
}

class CertificateActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isPrimary;

  const CertificateActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: isPrimary ? [
          BoxShadow(
            color: const Color(0xFFFF5F9E).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ] : [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, color: isPrimary ? Colors.white : const Color(0xFFFF5F9E), size: 22),
        label: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w900,
              fontSize: 15,
              color: isPrimary ? Colors.white : const Color(0xFFFF5F9E),
              letterSpacing: 0.5,
            ),
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary ? const Color(0xFFFF5F9E) : Colors.white,
          foregroundColor: isPrimary ? Colors.white : const Color(0xFFFF5F9E),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: isPrimary ? BorderSide.none : const BorderSide(color: Color(0xFFFF5F9E), width: 1.5),
          ),
        ),
      ),
    );
  }
}

class PremiumEmptyState extends StatelessWidget {
  final String title;
  final String subtitle;

  const PremiumEmptyState({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(40),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF5F9E).withOpacity(0.1),
                    blurRadius: 40,
                    offset: const Offset(0, 20),
                  ),
                ],
              ),
              child: const Icon(Icons.workspace_premium_outlined, size: 80, color: Color(0xFFFFB7D2)),
            ),
            const SizedBox(height: 40),
            Text(
              title,
              style: GoogleFonts.playfairDisplay(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF2D3142),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                color: const Color(0xFF6B7280),
                fontSize: 17,
                height: 1.6,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CertificateShimmer extends StatelessWidget {
  const CertificateShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
          )
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7FA),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: const Center(
                child: Icon(Icons.workspace_premium_rounded, size: 40, color: Colors.white),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                Container(width: 120, height: 16, decoration: BoxDecoration(color: const Color(0xFFFFF7FA), borderRadius: BorderRadius.circular(8))),
                const SizedBox(height: 10),
                Container(width: 160, height: 12, decoration: BoxDecoration(color: const Color(0xFFFFF7FA), borderRadius: BorderRadius.circular(6))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
