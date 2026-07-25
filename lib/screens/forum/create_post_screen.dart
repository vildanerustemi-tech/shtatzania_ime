import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shtatzania_ime_new/services/auth_service.dart';
import 'package:shtatzania_ime_new/widgets/custom_button.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shtatzania_ime_new/main.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';
import 'package:shtatzania_ime_new/services/locale_provider.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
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
        const SnackBar(content: Text('Ju lutem shkruani diçka')),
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

        // Get current language
        final languageCode = Provider.of<LocaleProvider>(context, listen: false).locale?.languageCode ?? 'sq';

        // We use a snippet of content as title for backward compatibility in the DB
        // but it won't be shown in the UI as per requirements.
        final titleSnippet = content.length > 50 ? '${content.substring(0, 47)}...' : content;

        await _db.collection('forum_posts').add({
          'userId': user.uid,
          'userName': userName,
          'userPhotoUrl': userPhotoUrl,
          'title': titleSnippet,
          'content': content,
          'category': _selectedCategory,
          'likes': 0,
          'commentCount': 0,
          'createdAt': FieldValue.serverTimestamp(),
          'language': languageCode, // Save the current language
        });

        analyticsService.logForumPostCreated(_selectedCategory);

        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Postimi u publikua me sukses!'),
              backgroundColor: Colors.green,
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
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Krijo një Diskutim'),
        backgroundColor: AppTheme.backgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, size: 28),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStepIndicator('1', 'Kategoria'),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _categories.map((cat) {
                final isSelected = _selectedCategory == cat;
                return ChoiceChip(
                  label: Text(cat),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) setState(() => _selectedCategory = cat);
                  },
                  backgroundColor: Colors.white,
                  selectedColor: AppTheme.primaryColor,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppTheme.textSecondary,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    fontSize: 13,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: isSelected ? AppTheme.primaryColor : Colors.black.withOpacity(0.05),
                      width: 1.5,
                    ),
                  ),
                  elevation: 0,
                  pressElevation: 0,
                  showCheckmark: false,
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
            _buildStepIndicator('2', 'Përmbajtja'),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  )
                ],
              ),
              child: TextField(
                controller: _contentController,
                maxLines: 12,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppTheme.textSecondary, height: 1.6),
                decoration: const InputDecoration(
                  hintText: 'Shkruaj mendimin ose pyetjen tënde këtu...',
                  hintStyle: TextStyle(color: AppTheme.textTertiary, fontWeight: FontWeight.w500),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.all(20),
                ),
              ),
            ),
            const SizedBox(height: 40),
            CustomButton(
              text: 'Publiko Diskutimin',
              isLoading: _isLoading,
              onPressed: _submitPost,
            ),
            const SizedBox(height: 24),
            Center(
              child: Text(
                'Duke publikuar, ju pranoni rregullat e komunitetit.',
                style: TextStyle(color: AppTheme.textTertiary, fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepIndicator(String step, String label) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withOpacity(0.15),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              step,
              style: const TextStyle(color: AppTheme.primaryColor, fontSize: 12, fontWeight: FontWeight.w900),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w900,
            color: AppTheme.textPrimary,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }
}
