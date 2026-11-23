import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shtatzania_ime_new/services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:shtatzania_ime_new/main.dart';
import 'package:shtatzania_ime_new/services/locale_provider.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';
import 'package:shtatzania_ime_new/widgets/mention_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:uuid/uuid.dart';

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
  final _contentFocusNode = FocusNode();
  final _db = FirebaseFirestore.instance;
  final _storage = FirebaseStorage.instance;
  final _authService = AuthService();
  final _picker = ImagePicker();

  String? _selectedCategory;
  bool _isLoading = false;
  File? _selectedImage;
  final Map<String, String> _mentionMap = {};

  String _previousText = '';
  bool _isShowingMentionPicker = false;

  List<String> _getCategories(AppLocalizations l10n) => [
    l10n.forumCategorySymptoms,
    l10n.forumCategoryFood,
    l10n.forumCategoryMeetings,
    l10n.forumCategoryBabyMovements,
    l10n.forumCategoryPreparation,
    l10n.forumCategorySupport
  ];

  @override
  void initState() {
    super.initState();
    analyticsService.logScreenView('Create Post Screen');
    _contentController.addListener(_handleTextChange);
  }

  @override
  void dispose() {
    _contentController.removeListener(_handleTextChange);
    _contentController.dispose();
    _contentFocusNode.dispose();
    super.dispose();
  }

  void _handleTextChange() {
    final text = _contentController.text;
    final selection = _contentController.selection;

    if (!_isShowingMentionPicker &&
        text.length > _previousText.length &&
        selection.isCollapsed &&
        selection.start > 0) {
      final char = text[selection.start - 1];
      if (char == '@') {
        _showMentionPicker();
      }
    }
    _previousText = text;
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
        maxWidth: 1200,
      );
      if (image != null) {
        setState(() => _selectedImage = File(image.path));
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }

  void _removeImage() {
    setState(() => _selectedImage = null);
  }

  void _showMentionPicker() async {
    if (_isShowingMentionPicker) return;

    setState(() => _isShowingMentionPicker = true);

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => MentionPicker(
        onUserSelected: (userData) {
          final String name = userData['fullName'] ?? userData['displayName'] ?? 'Përdorues';
          final String uid = userData['uid'];
          final mentionTag = "@${name.replaceAll(' ', '')}";

          setState(() {
             _mentionMap[uid] = mentionTag;
          });

          final text = _contentController.text;
          final selection = _contentController.selection;
          final tagToInsert = "$mentionTag ";

          int start = selection.start;
          int end = selection.end;
          if (start < 0) {
            start = text.length;
            end = text.length;
          }

          // Replace the typed '@' if we are immediately after it
          if (start > 0 && text[start - 1] == '@') {
            start--;
          }

          final newText = text.replaceRange(start, end, tagToInsert);

          _contentController.value = TextEditingValue(
            text: newText,
            selection: TextSelection.collapsed(offset: start + tagToInsert.length),
          );

          _contentFocusNode.requestFocus();
        },
      ),
    );

    if (mounted) {
      setState(() => _isShowingMentionPicker = false);
    }
  }

  Future<String?> _uploadImage(String userId) async {
    if (_selectedImage == null) return null;
    try {
      final fileName = 'forum_posts/$userId/${const Uuid().v4()}.jpg';
      final ref = _storage.ref().child(fileName);
      await ref.putFile(_selectedImage!);
      return await ref.getDownloadURL();
    } catch (e) {
      debugPrint('Error uploading image: $e');
      return null;
    }
  }

  void _submitPost() async {
    final l10n = AppLocalizations.of(context)!;
    final content = _contentController.text.trim();

    if (content.isEmpty && _selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.forumPleaseWriteSomething),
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
        final imageUrl = await _uploadImage(user.uid);

        final userDoc = await _db.collection('users').doc(user.uid).get();
        final userData = userDoc.data();

        final userName = userData?['fullName'] ?? userData?['displayName'] ?? l10n.all;
        final userPhotoUrl = userData?['photoUrl'];

        final languageCode = Provider.of<LocaleProvider>(context, listen: false).locale?.languageCode ?? 'sq';
        final titleSnippet = content.length > 50 ? '${content.substring(0, 47)}...' : content;

        // Filter mentions to only those currently in the text
        final List<String> finalMentions = _mentionMap.entries
            .where((entry) => content.contains(entry.value))
            .map((entry) => entry.key)
            .toList();

        await _db.collection('forum_posts').add({
          'userId': user.uid,
          'userName': userName,
          'userPhotoUrl': userPhotoUrl,
          'title': titleSnippet,
          'content': content,
          'category': _selectedCategory ?? l10n.forumCategorySymptoms,
          'likes': 0,
          'likedBy': [],
          'commentCount': 0,
          'createdAt': FieldValue.serverTimestamp(),
          'language': languageCode,
          'mentions': finalMentions,
          'imageUrl': imageUrl,
        });

        analyticsService.logForumPostCreated(_selectedCategory ?? l10n.forumCategorySymptoms);

        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle_outline_rounded, color: Colors.white),
                  const SizedBox(width: 12),
                  Text(l10n.forumPublishedSuccess, style: const TextStyle(fontWeight: FontWeight.w600)),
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
          SnackBar(content: Text(l10n.errorGeneric(e.toString()))),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    _selectedCategory ??= l10n.forumCategorySymptoms;
    final categories = _getCategories(l10n);

    return Theme(
      data: Theme.of(context).copyWith(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: kPrimary),
      ),
      child: Scaffold(
        backgroundColor: kBackground,
        appBar: _buildAppBar(l10n),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(l10n),
              const SizedBox(height: 32),
              _buildSectionLabel(l10n.forumCategoryLabel),
              const SizedBox(height: 16),
              _buildCategorySelector(categories),
              const SizedBox(height: 32),
              _buildSectionLabel(l10n.forumThinkingLabel),
              const SizedBox(height: 16),
              _buildContentInput(l10n),
              const SizedBox(height: 40),
              _buildSubmitButton(l10n),
              const SizedBox(height: 24),
              _buildSafetyTip(l10n),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(AppLocalizations l10n) {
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
      title: Text(
        l10n.forumNewPost,
        style: const TextStyle(color: kTextDark, fontWeight: FontWeight.w900, fontSize: 20, letterSpacing: -0.5),
      ),
      centerTitle: true,
    );
  }

  Widget _buildHeader(AppLocalizations l10n) {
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.forumShareMoment,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: kTextDark),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.forumSupportSubtitle,
                  style: const TextStyle(fontSize: 13, color: kTextGrey, fontWeight: FontWeight.w500),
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

  Widget _buildCategorySelector(List<String> categories) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: categories.map((cat) {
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

  Widget _buildContentInput(AppLocalizations l10n) {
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _contentController,
            focusNode: _contentFocusNode,
            maxLines: 8,
            onChanged: (v) => setState(() {}),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: kTextDark, height: 1.6),
            decoration: InputDecoration(
              hintText: l10n.forumWriteComment,
              hintStyle: TextStyle(color: Colors.grey.shade400, fontWeight: FontWeight.w500),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(kCardRadius), borderSide: BorderSide.none),
              filled: true,
              fillColor: kWhite,
              contentPadding: const EdgeInsets.all(28),
            ),
          ),
          if (_selectedImage != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 0, 28, 20),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.file(
                      _selectedImage!,
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: _removeImage,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close_rounded, color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const Divider(height: 1, color: Color(0xFFF5F5F5)),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                _buildInputTool(Icons.image_outlined, l10n.forumPhoto, onTap: _pickImage),
                const SizedBox(width: 16),
                _buildInputTool(Icons.alternate_email_rounded, l10n.forumMention, onTap: _showMentionPicker),
                const Spacer(),
                Text(
                  l10n.forumCharactersCount(_contentController.text.length),
                  style: TextStyle(color: kTextGrey.withOpacity(0.5), fontSize: 11, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputTool(IconData icon, String label, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: _isLoading ? null : onTap,
      child: Container(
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
      ),
    );
  }

  Widget _buildSubmitButton(AppLocalizations l10n) {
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
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(l10n.forumPublishBtn, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.2)),
                const SizedBox(width: 12),
                const Icon(Icons.send_rounded, size: 20),
              ],
            ),
      ),
    );
  }

  Widget _buildSafetyTip(AppLocalizations l10n) {
    return Center(
      child: Column(
        children: [
          Icon(Icons.shield_moon_outlined, color: kTextGrey.withOpacity(0.3), size: 24),
          const SizedBox(height: 12),
          Text(
            l10n.forumSafetyTip,
            textAlign: TextAlign.center,
            style: TextStyle(color: kTextGrey.withOpacity(0.6), fontSize: 12, fontWeight: FontWeight.w600, height: 1.4),
          ),
        ],
      ),
    );
  }
}
