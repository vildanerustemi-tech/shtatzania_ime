import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:shtatzania_ime_new/models/forum_comment.dart';
import 'package:shtatzania_ime_new/services/auth_service.dart';
import 'package:shtatzania_ime_new/services/forum_safety_service.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/widgets/user_avatar.dart';
import 'package:shtatzania_ime_new/services/locale_provider.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';
import 'package:shtatzania_ime_new/services/ai_service.dart';
import 'package:shtatzania_ime_new/widgets/mention_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:uuid/uuid.dart';

class CommentsScreen extends StatefulWidget {
  final String postId;
  final String postTitle;

  const CommentsScreen({super.key, required this.postId, required this.postTitle});

  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> {
  // Premium Design System Colors
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF2D3142);
  static const kTextGrey = Color(0xFF6B7280);
  static const kCardRadius = 32.0;

  final TextEditingController _commentController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final AuthService _authService = AuthService();
  final ForumSafetyService _safetyService = ForumSafetyService();
  final AIService _aiService = AIService();
  final _picker = ImagePicker();

  bool _isSubmitting = false;
  List<String> _blockedUsers = [];
  final Map<String, String> _mentionMap = {};
  File? _selectedImage;

  String _previousText = '';
  bool _isShowingMentionPicker = false;

  // Translation State
  final Map<String, String> _translatedComments = {};
  final Map<String, bool> _loadingComments = {};
  final Map<String, bool> _failedComments = {};

  @override
  void initState() {
    super.initState();
    _loadBlockedUsers();
    _commentController.addListener(_handleTextChange);
  }

  @override
  void dispose() {
    _commentController.removeListener(_handleTextChange);
    _scrollController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  void _handleTextChange() {
    final text = _commentController.text;
    final selection = _commentController.selection;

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

  void _loadBlockedUsers() async {
    try {
      final blocked = await _safetyService.getBlockedUsers();
      if (mounted) {
        setState(() => _blockedUsers = blocked);
      }
    } catch (e) {
      debugPrint('ERROR LOADING BLOCKED USERS: $e');
    }
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 60,
        maxWidth: 1000,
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
          final String name = userData['fullName'] ?? userData?['displayName'] ?? 'Përdorues';
          final String uid = userData['uid'];
          final mentionTag = "@${name.replaceAll(' ', '')}";

          setState(() {
             _mentionMap[uid] = mentionTag;
          });

          final text = _commentController.text;
          final selection = _commentController.selection;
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

          setState(() {
            _commentController.text = newText;
            _commentController.selection = TextSelection.collapsed(
              offset: start + tagToInsert.length,
            );
          });
        },
      ),
    );

    if (mounted) {
      setState(() => _isShowingMentionPicker = false);
    }
  }

  void _translateComment(ForumComment comment) async {
    if (_loadingComments[comment.id] == true) return;

    final l10n = AppLocalizations.of(context)!;
    final targetLanguage = l10n.localeName == 'en' ? 'en' : 'sq';

    setState(() {
      _loadingComments[comment.id] = true;
      _failedComments[comment.id] = false;
    });

    try {
      final translation = await _aiService.translateText(
        comment.content,
        targetLanguage: targetLanguage,
      );

      if (mounted) {
        setState(() {
          _loadingComments[comment.id] = false;
          if (translation != null) {
            _translatedComments[comment.id] = translation;
            if (translation.trim() == comment.content.trim()) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.localeName == 'en' ? 'Already in English' : 'Tashmë në Shqip'),
                  duration: const Duration(seconds: 2),
                ),
              );
            }
          } else {
            _failedComments[comment.id] = true;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.forumTranslationFailed)),
            );
          }
        });
      }
    } catch (e) {
      debugPrint('Translation error for comment ${comment.id}: $e');
      if (mounted) {
        setState(() {
          _loadingComments[comment.id] = false;
          _failedComments[comment.id] = true;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.forumTranslationFailed)),
          );
        });
      }
    }
  }

  Future<String?> _uploadImage(String userId) async {
    if (_selectedImage == null) return null;
    try {
      final fileName = 'forum_comments/${widget.postId}/$userId/${const Uuid().v4()}.jpg';
      final ref = _storage.ref().child(fileName);
      await ref.putFile(_selectedImage!);
      return await ref.getDownloadURL();
    } catch (e) {
      debugPrint('Error uploading image: $e');
      return null;
    }
  }

  void _submitComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty && _selectedImage == null) return;

    final user = _authService.currentUser;
    if (user == null) return;

    setState(() => _isSubmitting = true);

    try {
      final imageUrl = await _uploadImage(user.uid);

      final userDoc = await _db.collection('users').doc(user.uid).get();
      final userData = userDoc.data();
      final userName = userData?['fullName'] ?? userData?['displayName'] ?? 'Përdorues';
      final userPhotoUrl = userData?['photoUrl'];
      final languageCode = Provider.of<LocaleProvider>(context, listen: false).locale?.languageCode ?? 'sq';

      // Filter mentions to only those currently in the text
      final List<String> finalMentions = _mentionMap.entries
          .where((entry) => text.contains(entry.value))
          .map((entry) => entry.key)
          .toList();

      await _db.collection('forum_posts').doc(widget.postId).collection('comments').add({
        'postId': widget.postId,
        'userId': user.uid,
        'userName': userName,
        'userPhotoUrl': userPhotoUrl,
        'content': text,
        'createdAt': FieldValue.serverTimestamp(),
        'language': languageCode,
        'mentions': finalMentions,
        'imageUrl': imageUrl,
      });

      await _db.collection('forum_posts').doc(widget.postId).update({
        'commentCount': FieldValue.increment(1),
      });

      _commentController.clear();
      _mentionMap.clear();
      _selectedImage = null;

      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0.0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    } catch (e) {
      debugPrint('SUBMIT COMMENT ERROR: $e');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Theme(
      data: Theme.of(context).copyWith(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: kPrimary),
      ),
      child: Scaffold(
        backgroundColor: kBackground,
        appBar: _buildAppBar(l10n),
        body: Column(
          children: [
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _db
                    .collection('forum_posts')
                    .doc(widget.postId)
                    .collection('comments')
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) return Center(child: Text(l10n.errorGeneric(snapshot.error.toString())));
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return _buildLoadingState();
                  }

                  final docs = snapshot.data?.docs ?? [];
                  final comments = docs.map((doc) => ForumComment.fromFirestore(doc))
                      .where((c) => !_blockedUsers.contains(c.userId))
                      .toList();

                  return CustomScrollView(
                    controller: _scrollController,
                    reverse: true,
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) => _buildCommentItem(comments[index], index, l10n),
                            childCount: comments.length,
                          ),
                        ),
                      ),
                      if (comments.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: _buildEmptyComments(l10n),
                        ),
                      SliverToBoxAdapter(
                        child: _buildPostContentHeader(l10n),
                      ),
                    ],
                  );
                },
              ),
            ),
            _buildCommentInputArea(l10n),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(AppLocalizations l10n) {
    return AppBar(
      backgroundColor: kBackground,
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
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: kTextDark, size: 18),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      title: Column(
        children: [
          Text(
            l10n.forumDiscussion,
            style: const TextStyle(color: kTextDark, fontWeight: FontWeight.w900, fontSize: 18, letterSpacing: -0.5),
          ),
          Text(
            l10n.forumCommunitySubtitle,
            style: const TextStyle(color: kTextGrey, fontWeight: FontWeight.w600, fontSize: 11),
          ),
        ],
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.info_outline_rounded, color: kTextGrey),
          onPressed: () {},
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildPostContentHeader(AppLocalizations l10n) {
    return StreamBuilder<DocumentSnapshot>(
      stream: _db.collection('forum_posts').doc(widget.postId).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || !snapshot.data!.exists) return const SizedBox.shrink();
        final data = snapshot.data!.data() as Map<String, dynamic>;
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [kPrimary.withOpacity(0.08), kWhite],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(kCardRadius),
            border: Border.all(color: kPrimary.withOpacity(0.1), width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(color: kPrimary, shape: BoxShape.circle),
                    child: const Icon(Icons.format_quote_rounded, size: 18, color: kWhite),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.forumOriginalMessage,
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: kPrimary, letterSpacing: 1.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (data['title'] != null && data['title'] != data['content'])
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Text(
                    data['title'],
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
                  ),
                ),
              Text(
                data['content'] ?? '',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: kTextDark,
                  height: 1.6,
                ),
              ),
              if (data['imageUrl'] != null)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.network(
                      data['imageUrl'],
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundImage: data['userPhotoUrl'] != null ? NetworkImage(data['userPhotoUrl']) : null,
                    child: data['userPhotoUrl'] == null ? const Icon(Icons.person, size: 12) : null,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    data['userName'] ?? l10n.mom,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: kTextGrey),
                  ),
                ],
              ),
            ],
          ),
        );
      }
    );
  }

  Widget _buildCommentItem(ForumComment comment, int index, AppLocalizations l10n) {
    final bool isMe = _authService.currentUser?.uid == comment.userId;
    final String? translatedText = _translatedComments[comment.id];
    final bool isLoading = _loadingComments[comment.id] ?? false;
    final bool hasFailed = _failedComments[comment.id] ?? false;
    final bool isUserLanguage = comment.language == l10n.localeName;
    final bool isUnchanged = translatedText != null && translatedText.trim() == comment.content.trim();
    final bool showTranslation = translatedText != null && !isUnchanged;

    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 400 + (index % 10 * 100)),
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: child,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Row(
          mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!isMe) ...[
              UserAvatar(photoUrl: comment.userPhotoUrl, displayName: comment.userName, radius: 18),
              const SizedBox(width: 10),
            ],
            Flexible(
              child: Column(
                crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  if (!isMe)
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 4),
                      child: Text(
                        comment.userName,
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: kTextGrey.withOpacity(0.8)),
                      ),
                    ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    decoration: BoxDecoration(
                      color: isMe ? kPrimary : kWhite,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(24),
                        topRight: const Radius.circular(24),
                        bottomLeft: Radius.circular(isMe ? 24 : 4),
                        bottomRight: Radius.circular(isMe ? 4 : 24),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: isMe
                              ? kPrimary.withOpacity(0.2)
                              : Colors.black.withOpacity(0.04),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                      children: [
                        if (comment.content.isNotEmpty)
                          Text(
                            showTranslation ? translatedText! : comment.content,
                            style: TextStyle(
                              color: isMe ? kWhite : kTextDark,
                              fontSize: 15,
                              fontWeight: isMe ? FontWeight.w700 : FontWeight.w600,
                              height: 1.4,
                              fontStyle: showTranslation ? FontStyle.italic : FontStyle.normal,
                            ),
                          ),
                        if (comment.imageUrl != null)
                          Padding(
                            padding: EdgeInsets.only(top: comment.content.isNotEmpty ? 12 : 0),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.network(
                                comment.imageUrl!,
                                width: 200,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 6, left: 4, right: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          DateFormat('HH:mm').format(comment.createdAt),
                          style: TextStyle(fontSize: 10, color: kTextGrey.withOpacity(0.5), fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(width: 12),
                        if (translatedText != null || isLoading || hasFailed || !isUserLanguage)
                          _buildTranslateButton(comment, translatedText, isLoading, hasFailed, l10n, isMe),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (isMe) const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildTranslateButton(ForumComment comment, String? translatedText, bool isLoading, bool hasFailed, AppLocalizations l10n, bool isMe) {
    final buttonColor = isMe ? kPrimary : kPrimary.withOpacity(0.7);

    if (isLoading) {
      return Text(
        l10n.forumTranslating,
        style: TextStyle(fontSize: 10, color: buttonColor, fontWeight: FontWeight.w800),
      );
    }

    if (hasFailed) {
      return GestureDetector(
        onTap: () => _translateComment(comment),
        child: Text(
          l10n.retry,
          style: const TextStyle(fontSize: 10, color: Colors.red, fontWeight: FontWeight.w800, decoration: TextDecoration.underline),
        ),
      );
    }

    final bool isShowingTranslation = translatedText != null && translatedText.trim() != comment.content.trim();

    return GestureDetector(
      onTap: () {
        if (translatedText != null) {
          setState(() => _translatedComments.remove(comment.id));
        } else {
          _translateComment(comment);
        }
      },
      child: Text(
        isShowingTranslation ? l10n.forumShowOriginal : l10n.forumTranslate,
        style: TextStyle(
          fontSize: 10,
          color: buttonColor,
          fontWeight: FontWeight.w800,
          decoration: TextDecoration.underline,
          decorationColor: isMe ? kPrimary.withOpacity(0.3) : kPrimary.withOpacity(0.2),
        ),
      ),
    );
  }

  Widget _buildCommentInputArea(AppLocalizations l10n) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_selectedImage != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            color: kWhite,
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.file(
                    _selectedImage!,
                    height: 100,
                    width: 100,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: GestureDetector(
                    onTap: _removeImage,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                      child: const Icon(Icons.close_rounded, color: Colors.white, size: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        Container(
          padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).padding.bottom + 16),
          decoration: BoxDecoration(
            color: kWhite,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(36)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 30,
                offset: const Offset(0, -10),
              ),
            ],
          ),
          child: Row(
            children: [
              _buildInputActionButton(Icons.add_circle_outline_rounded),
              const SizedBox(width: 8),
              _buildInputActionButton(Icons.image_outlined, onTap: _pickImage),
              const SizedBox(width: 8),
              _buildInputActionButton(Icons.alternate_email_rounded, onTap: _showMentionPicker),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: kBackground,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: Colors.black.withOpacity(0.03)),
                  ),
                  child: TextField(
                    controller: _commentController,
                    maxLines: null,
                    style: const TextStyle(fontWeight: FontWeight.w600, color: kTextDark, fontSize: 15),
                    decoration: InputDecoration(
                      hintText: l10n.forumWriteComment,
                      hintStyle: const TextStyle(color: Color(0xFFBDBDBD), fontWeight: FontWeight.w500),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: _isSubmitting ? null : _submitComment,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 48,
                  width: 48,
                  decoration: BoxDecoration(
                    color: kPrimary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: kPrimary.withOpacity(0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: _isSubmitting
                      ? const Padding(
                          padding: EdgeInsets.all(14.0),
                          child: CircularProgressIndicator(color: kWhite, strokeWidth: 2),
                        )
                      : const Icon(Icons.send_rounded, color: kWhite, size: 20),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInputActionButton(IconData icon, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: _isSubmitting ? null : onTap,
      child: Container(
        height: 40,
        width: 40,
        decoration: BoxDecoration(
          color: kPrimary.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: kPrimary, size: 22),
      ),
    );
  }

  Widget _buildEmptyComments(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: kWhite,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: kPrimary.withOpacity(0.08), blurRadius: 25)],
            ),
            child: Icon(Icons.chat_bubble_outline_rounded, size: 50, color: kPrimary.withOpacity(0.2)),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.forumNoCommentsTitle,
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: kTextDark, letterSpacing: -0.5),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.forumNoCommentsSubtitle,
            style: const TextStyle(fontSize: 14, color: kTextGrey, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: 5,
      itemBuilder: (context, index) => Container(
        height: 60,
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: kWhite.withOpacity(0.5),
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }
}
