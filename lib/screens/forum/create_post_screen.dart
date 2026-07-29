import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shtatzania_ime_new/services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shtatzania_ime_new/main.dart';
import 'package:shtatzania_ime_new/services/locale_provider.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  // Premium Design System Colors
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF2D3142);
  static const kTextGrey = Color(0xFF6B7280);
  static const kCardRadius = 32.0;

  final _contentController = TextEditingController();
  final _db = FirebaseFirestore.instance;
  final _authService = AuthService();
  String _selectedCategory = 'Simptomat';
  bool _isLoading = false;

  final List<String> _categories = [
    'Simptomat',
    'Ushqimi',
    'Takimet',
    'Lëvizjet e bebes',
    'Përgatitja për lindje',
    'Mbështetje'
  ];

  @override
  void initState() {
    super.initState();
    analyticsService.logScreenView('Create Post Screen');
  }

  void _submitPost() async {
    final content = _contentController.text.trim();

    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Ju lutem shkruani diçka'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          backgroundColor: kTextDark,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final user = _authService.currentUser;
      if (user != null) {
        final userDoc = await _db.collection('users').doc(user.uid).get();
        final userData = userDoc.data();

        final userName = userData?['fullName'] ?? userData?['displayName'] ?? 'Përdorues';
        final userPhotoUrl = userData?['photoUrl'];

        final languageCode = Provider.of<LocaleProvider>(context, listen: false).locale?.languageCode ?? 'sq';
        final titleSnippet = content.length > 50 ? '${content.substring(0, 47)}...' : content;

        await _db.collection('forum_posts').add({
          'userId': user.uid,
          'userName': userName,
          'userPhotoUrl': userPhotoUrl,
          'title': titleSnippet,
          'content': content,
          'category': _selectedCategory,
          'likes': 0,
          'likedBy': [],
          'commentCount': 0,
          'createdAt': FieldValue.serverTimestamp(),
          'language': languageCode,
        });

        analyticsService.logForumPostCreated(_selectedCategory);

        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Row(
                children: [
                  Icon(Icons.check_circle_outline_rounded, color: Colors.white),
                  SizedBox(width: 12),
                  Text('Postimi u publikua me sukses!', style: TextStyle(fontWeight: FontWeight.w600)),
                ],
              ),
              backgroundColor: const Color(0xFF4CAF50),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gabim: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: kPrimary),
      ),
      child: Scaffold(
        backgroundColor: kBackground,
        appBar: _buildAppBar(),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 32),
              _buildSectionLabel('KATEGORIA'),
              const SizedBox(height: 16),
              _buildCategorySelector(),
              const SizedBox(height: 32),
              _buildSectionLabel('MENDIMI JUAJ'),
              const SizedBox(height: 16),
              _buildContentInput(),
              const SizedBox(height: 40),
              _buildSubmitButton(),
              const SizedBox(height: 24),
              _buildSafetyTip(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Container(
          decoration: BoxDecoration(
            color: kWhite,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
          ),
          child: IconButton(
            icon: const Icon(Icons.close_rounded, color: kTextDark, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      title: const Text(
        'Postim i ri',
        style: TextStyle(color: kTextDark, fontWeight: FontWeight.w900, fontSize: 20, letterSpacing: -0.5),
      ),
      centerTitle: true,
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [kPrimary.withOpacity(0.1), kPrimary.withOpacity(0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(color: kWhite, shape: BoxShape.circle),
            child: const Icon(Icons.auto_awesome_rounded, color: kPrimary, size: 28),
          ),
          const SizedBox(width: 20),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ndaj një moment',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: kTextDark),
                ),
                SizedBox(height: 4),
                Text(
                  'Mbështetja jote mund të ndihmojë dikë tjetër sot.',
                  style: TextStyle(fontSize: 13, color: kTextGrey, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        label,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: kPrimary, letterSpacing: 1.5),
      ),
    );
  }

  Widget _buildCategorySelector() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: _categories.map((cat) {
          final isSelected = _selectedCategory == cat;
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ChoiceChip(
              label: Text(cat),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) setState(() => _selectedCategory = cat);
              },
              backgroundColor: kWhite,
              selectedColor: kPrimary,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : kTextGrey,
                fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
                fontSize: 13,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(100),
                side: BorderSide(
                  color: isSelected ? kPrimary : Colors.black.withOpacity(0.05),
                  width: 1.5,
                ),
              ),
              elevation: isSelected ? 8 : 0,
              shadowColor: kPrimary.withOpacity(0.4),
              pressElevation: 0,
              showCheckmark: false,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildContentInput() {
    return Container(
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 25,
            offset: const Offset(0, 12),
          )
        ],
      ),
      child: Column(
        children: [
          TextField(
            controller: _contentController,
            maxLines: 10,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: kTextDark, height: 1.6),
            decoration: InputDecoration(
              hintText: 'Çfarë keni në mendje?',
              hintStyle: TextStyle(color: Colors.grey.shade400, fontWeight: FontWeight.w500),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(kCardRadius), borderSide: BorderSide.none),
              filled: true,
              fillColor: kWhite,
              contentPadding: const EdgeInsets.all(28),
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF5F5F5)),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                _buildInputTool(Icons.image_outlined, 'Foto'),
                const SizedBox(width: 16),
                _buildInputTool(Icons.alternate_email_rounded, 'Përmend'),
                const Spacer(),
                Text(
                  '${_contentController.text.length} karaktere',
                  style: TextStyle(color: kTextGrey.withOpacity(0.5), fontSize: 11, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputTool(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: kBackground,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: kPrimary),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: kTextDark)),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Container(
      width: double.infinity,
      height: 64,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(color: kPrimary.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: ElevatedButton(
        onPressed: _isLoading ? null : _submitPost,
        style: ElevatedButton.styleFrom(
          backgroundColor: kPrimary,
          foregroundColor: kWhite,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        ),
        child: _isLoading 
          ? const CircularProgressIndicator(color: kWhite, strokeWidth: 3)
          : const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('PUBLIKO DISKUTIMIN', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.2)),
                SizedBox(width: 12),
                Icon(Icons.send_rounded, size: 20),
              ],
            ),
      ),
    );
  }

  Widget _buildSafetyTip() {
    return Center(
      child: Column(
        children: [
          Icon(Icons.shield_moon_outlined, color: kTextGrey.withOpacity(0.3), size: 24),
          const SizedBox(height: 12),
          Text(
            'Komuniteti ynë është një vend i sigurt dhe i ngrohtë.\nJu lutemi respektoni rregullat e komunikimit.',
            textAlign: TextAlign.center,
            style: TextStyle(color: kTextGrey.withOpacity(0.6), fontSize: 12, fontWeight: FontWeight.w600, height: 1.4),
          ),
        ],
      ),
    );
  }
}
