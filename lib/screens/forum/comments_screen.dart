import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shtatzania_ime_new/models/forum_comment.dart';
import 'package:shtatzania_ime_new/services/auth_service.dart';
import 'package:shtatzania_ime_new/services/forum_safety_service.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/widgets/user_avatar.dart';
import 'package:shtatzania_ime_new/services/locale_provider.dart';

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
  final AuthService _authService = AuthService();
  final ForumSafetyService _safetyService = ForumSafetyService();
  
  bool _isSubmitting = false;
  List<String> _blockedUsers = [];
  
  @override
  void initState() {
    super.initState();
    _loadBlockedUsers();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _commentController.dispose();
    super.dispose();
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

  void _submitComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    final user = _authService.currentUser;
    if (user == null) return;

    setState(() => _isSubmitting = true);

    try {
      final userDoc = await _db.collection('users').doc(user.uid).get();
      final userData = userDoc.data();
      final userName = userData?['fullName'] ?? userData?['displayName'] ?? 'Përdorues';
      final userPhotoUrl = userData?['photoUrl'];
      final languageCode = Provider.of<LocaleProvider>(context, listen: false).locale?.languageCode ?? 'sq';

      await _db.collection('forum_posts').doc(widget.postId).collection('comments').add({
        'postId': widget.postId,
        'userId': user.uid,
        'userName': userName,
        'userPhotoUrl': userPhotoUrl,
        'content': text,
        'createdAt': FieldValue.serverTimestamp(),
        'language': languageCode,
      });

      await _db.collection('forum_posts').doc(widget.postId).update({
        'commentCount': FieldValue.increment(1),
      });

      _commentController.clear();
      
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
    return Theme(
      data: Theme.of(context).copyWith(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: kPrimary),
      ),
      child: Scaffold(
        backgroundColor: kBackground,
        appBar: _buildAppBar(),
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
                  if (snapshot.hasError) return Center(child: Text('Gabim: ${snapshot.error}'));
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
                            (context, index) => _buildCommentItem(comments[index], index),
                            childCount: comments.length,
                          ),
                        ),
                      ),
                      if (comments.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: _buildEmptyComments(),
                        ),
                      SliverToBoxAdapter(
                        child: _buildPostContentHeader(),
                      ),
                    ],
                  );
                },
              ),
            ),
            _buildCommentInputArea(),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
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
          const Text(
            'Diskutimi',
            style: TextStyle(color: kTextDark, fontWeight: FontWeight.w900, fontSize: 18, letterSpacing: -0.5),
          ),
          Text(
            'Komuniteti Shtatzania Ime',
            style: TextStyle(color: kTextGrey, fontWeight: FontWeight.w600, fontSize: 11),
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

  Widget _buildPostContentHeader() {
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
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'MESAZHI ORIGJINAL',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: kPrimary, letterSpacing: 1.5),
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
                    data['userName'] ?? 'Mami',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: kTextGrey),
                  ),
                ],
              ),
            ],
          ),
        );
      }
    );
  }

  Widget _buildCommentItem(ForumComment comment, int index) {
    final bool isMe = _authService.currentUser?.uid == comment.userId;
    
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
                    child: Text(
                      comment.content,
                      style: TextStyle(
                        color: isMe ? kWhite : kTextDark,
                        fontSize: 15,
                        fontWeight: isMe ? FontWeight.w700 : FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 6, left: 4, right: 4),
                    child: Text(
                      DateFormat('HH:mm').format(comment.createdAt),
                      style: TextStyle(fontSize: 10, color: kTextGrey.withOpacity(0.5), fontWeight: FontWeight.w700),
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

  Widget _buildCommentInputArea() {
    return Container(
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
          const SizedBox(width: 12),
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
                decoration: const InputDecoration(
                  hintText: 'Shkruaj një mesazh...',
                  hintStyle: TextStyle(color: Color(0xFFBDBDBD), fontWeight: FontWeight.w500),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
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
    );
  }

  Widget _buildInputActionButton(IconData icon) {
    return Container(
      height: 40,
      width: 40,
      decoration: BoxDecoration(
        color: kPrimary.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: kPrimary, size: 22),
    );
  }

  Widget _buildEmptyComments() {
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
          const Text(
            'Asnjë mesazh ende',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: kTextDark, letterSpacing: -0.5),
          ),
          const SizedBox(height: 8),
          Text(
            'Bëhu e para që ofron mbështetje për nënat!',
            style: TextStyle(fontSize: 14, color: kTextGrey, fontWeight: FontWeight.w500),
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
