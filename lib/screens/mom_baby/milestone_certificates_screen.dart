import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shtatzania_ime_new/widgets/premium_certificate_widgets.dart';
import 'package:shtatzania_ime_new/screens/mom_baby/certificate_preview_screen.dart';

class MilestoneCertificatesScreen extends StatefulWidget {
  const MilestoneCertificatesScreen({super.key});

  @override
  State<MilestoneCertificatesScreen> createState() => _MilestoneCertificatesScreenState();
}

class _MilestoneCertificatesScreenState extends State<MilestoneCertificatesScreen> {
  // Premium Design System Colors
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kGold = Color(0xFFD4AF37);
  static const kTextDark = Color(0xFF2D3142);
  static const kTextGrey = Color(0xFF6B7280);

  // Custom field states (Initialized with defaults)
  String _birthDate = DateFormat('dd/MM/yyyy').format(DateTime.now());
  String _birthTime = '';
  String _weight = '';
  String _height = '';
  String _gender = '';

  String _toothDate = DateFormat('dd/MM/yyyy').format(DateTime.now());
  String _toothAge = '';
  String _toothMessage = '';

  bool get _isAlbanian =>
      Localizations.localeOf(context).languageCode == 'sq';

  String _tr(String sq, String en) => _isAlbanian ? sq : en;

  String _certificateTitle(int index) {
    final sq = ['Certifikata e Lindjes', 'Dhëmbi i Parë', '1 Muaj', '3 Muaj', '6 Muaj', '1 Vit'];
    final en = ['Birth Certificate', 'First Tooth', '1 Month', '3 Months', '6 Months', '1 Year'];
    return _isAlbanian ? sq[index] : en[index];
  }

  String _certificateDescription(int index) {
    final sq = [
      'Mirë se erdhe në botë, vogëlush!',
      'Një buzëqeshje e re po ndriçon!',
      'Zbulimet e para dhe netët pa gjumë.',
      'Buzëqeshjet që na ndriçojnë ditën.',
      'Gjysmë viti plot gëzim dhe hapa të vegjël.',
      'Ditëlindja e parë! Një vit plot dashuri.',
    ];
    final en = [
      'Welcome to the world, little one!',
      'A new smile is shining bright!',
      'First discoveries and sleepless nights.',
      'Smiles that brighten our days.',
      'Half a year of joy and little milestones.',
      'First birthday! A year full of love.',
    ];
    return _isAlbanian ? sq[index] : en[index];
  }

  Map<String, String> _localizedCertificate(int index) => {
    ..._certificates[index],
    'title': _certificateTitle(index),
    'desc': _certificateDescription(index),
  };

  final List<Map<String, String>> _certificates = const [
    {'title': 'Certifikata e Lindjes', 'desc': 'Mirë se erdhe në botë, vogëlush!', 'category': 'certificate', 'type': 'birth'},
    {'title': 'Dhëmbi i Parë', 'desc': 'Një buzëqeshje e re po ndriçon!', 'category': 'certificate', 'type': 'tooth'},
    {'title': '1 Muaj', 'desc': 'Zbulimet e para dhe netët pa gjumë.', 'category': 'certificate'},
    {'title': '3 Muaj', 'desc': 'Buzëqeshjet që na ndriçojnë ditën.', 'category': 'certificate'},
    {'title': '6 Muaj', 'desc': 'Gjysmë viti plot gëzim dhe hapa të vegjël.', 'category': 'certificate'},
    {'title': '1 Vit', 'desc': 'Ditëlindja e parë! Një vit plot dashuri.', 'category': 'certificate'},
  ];

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: kPrimary, primary: kPrimary),
      ),
      child: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance.collection('users').doc(FirebaseAuth.instance.currentUser?.uid).snapshots(),
          builder: (context, userSnapshot) {
            String babyName = _tr('Bebi', 'Baby');
            if (userSnapshot.hasData && userSnapshot.data!.exists) {
              final data = userSnapshot.data!.data() as Map<String, dynamic>;
              babyName = data['babyName'] ?? _tr('Bebi', 'Baby');
            }

            return Scaffold(
              backgroundColor: kBackground,
              body: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  _buildAppBar(),
                  SliverToBoxAdapter(child: _buildGalleryHeader()),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
                    sliver: SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 20,
                        mainAxisSpacing: 20,
                        mainAxisExtent: 310,
                      ),
                      delegate: SliverChildBuilderDelegate(
                            (context, index) {
                          final cert = _localizedCertificate(index);
                          final heroTag = 'cert_hero_$index';
                          return PremiumCertificateCard(
                            title: cert['title']!,
                            desc: cert['desc']!,
                            type: cert['type'],
                            heroTag: heroTag,
                            onTap: () => _navigateToPreview(cert, babyName, heroTag),
                            onShare: () => _navigateToPreview(cert, babyName, heroTag), // Quick action
                          );
                        },
                        childCount: _certificates.length,
                      ),
                    ),
                  ),
                  if (_certificates.isEmpty)
                    SliverFillRemaining(
                      child: PremiumEmptyState(
                        title: _tr('Asnjë certifikatë ende', 'No certificates yet'),
                        subtitle: _tr('Momentet më të bukura sapo kanë filluar ❤️',
                            'The most beautiful moments are just beginning ❤️'),
                      ),
                    ),
                ],
              ),
            );
          }
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 140.0,
      floating: false,
      pinned: true,
      backgroundColor: kBackground,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: Padding(
        padding: const EdgeInsets.all(8.0),
        child: CircleAvatar(
          backgroundColor: kWhite,
          child: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: kTextDark, size: 18),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          _tr('Koleksioni i Arritjeve', 'Milestone Collection'),
          style: const TextStyle(
            color: kTextDark,
            fontWeight: FontWeight.w900,
            fontSize: 20,
            letterSpacing: -0.5,
          ),
        ),
        centerTitle: false,
        titlePadding: const EdgeInsets.only(left: 60, bottom: 20),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [kPrimary.withOpacity(0.08), kBackground],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGalleryHeader() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _tr('Kujtimet e Arta', 'Golden Memories'),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: kTextDark),
          ),
          const SizedBox(height: 6),
          Text(
            _tr('Shndërroni hapat e parë në certifikata të paharrueshme.',
                'Turn first milestones into unforgettable certificates.'),
            style: const TextStyle(fontSize: 15, color: kTextGrey, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  void _navigateToPreview(Map<String, String> cert, String babyName, String heroTag) {
    if (cert['type'] != null) {
      _showInputOverlay(cert, babyName, heroTag);
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CertificatePreviewScreen(
            cert: cert,
            babyName: babyName,
            heroTag: heroTag,
          ),
        ),
      );
    }
  }

  void _showInputOverlay(Map<String, String> cert, String babyName, String heroTag) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              top: false,
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.9,
                ),
                decoration: const BoxDecoration(
                  color: kWhite,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
                ),
                padding: EdgeInsets.fromLTRB(24, 12, 24, MediaQuery.of(context).viewInsets.bottom + 32),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(width: 40, height: 4, decoration: BoxDecoration(color: kTextGrey.withOpacity(0.2), borderRadius: BorderRadius.circular(10))),
                      const SizedBox(height: 32),
                      Text(_tr('Përshtat Certifikatën', 'Customize Certificate'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: kTextDark)),
                      const SizedBox(height: 24),
                      if (cert['type'] == 'birth') ...[
                        _buildInputField(_tr('Data e Lindjes', 'Birth Date'), _birthDate, (v) => setState(() => _birthDate = v)),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(child: _buildInputField(_tr('Ora', 'Time'), _birthTime, (v) => setState(() => _birthTime = v))),
                            const SizedBox(width: 16),
                            Expanded(child: _buildInputField(_tr('Pesha (kg)', 'Weight (kg)'), _weight, (v) => setState(() => _weight = v))),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(child: _buildInputField(_tr('Gjatësia (cm)', 'Height (cm)'), _height, (v) => setState(() => _height = v))),
                            const SizedBox(width: 16),
                            Expanded(child: _buildInputField(_tr('Gjinia', 'Gender'), _gender, (v) => setState(() => _gender = v))),
                          ],
                        ),
                      ] else if (cert['type'] == 'tooth') ...[
                        _buildInputField(_tr('Data e Dhëmbit', 'Tooth Date'), _toothDate, (v) => setState(() => _toothDate = v)),
                        const SizedBox(height: 16),
                        _buildInputField(_tr('Mesazhi', 'Message'), _toothMessage.isEmpty ? _tr('Dhëmbi i parë sapo u shfaq!', 'The first tooth just appeared!') : _toothMessage, (v) => setState(() => _toothMessage = v)),
                      ],
                      const SizedBox(height: 32),
                      CertificateActionButton(
                        icon: Icons.visibility_rounded,
                        label: _tr('SHIKO PREVIEW', 'VIEW PREVIEW'),
                        isPrimary: true,
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CertificatePreviewScreen(
                                cert: cert,
                                babyName: babyName,
                                heroTag: heroTag,
                                birthDate: _birthDate,
                                birthTime: _birthTime,
                                weight: _weight,
                                height: _height,
                                gender: _gender,
                                toothDate: _toothDate,
                                toothMessage: _toothMessage.isEmpty ? _tr('Dhëmbi i parë sapo u shfaq!', 'The first tooth just appeared!') : _toothMessage,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
      ),
    );
  }

  Widget _buildInputField(String label, String value, Function(String) onChanged) {
    return TextField(
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: kTextGrey, fontWeight: FontWeight.w700, fontSize: 13),
        filled: true,
        fillColor: kBackground,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      ),
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: kTextDark),
      controller: TextEditingController(text: value)..selection = TextSelection.collapsed(offset: value.length),
    );
  }
}
