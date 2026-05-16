import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shtatzania_ime_new/models/forum_comment.dart';
import 'package:shtatzania_ime_new/services/auth_service.dart';
import 'package:shtatzania_ime_new/services/forum_safety_service.dart';
import 'package:shtatzania_ime_new/widgets/forum_safety_widgets.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/widgets/user_avatar.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';

class CommentsScreen extends StatefulWidget {
  final String postId;
  final String postTitle;

  const CommentsScreen({super.key, required this.postId, required this.postTitle});

  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> {
  final TextEditingController _commentController = TextEditingController();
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

  void _loadBlockedUsers() async {
    final blocked = await _safetyService.getBlockedUsers();
    if (mounted) {
      setState(() => _blockedUsers = blocked);
    }
  }

  void _submitComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    final user = _authService.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ju lutem hyni në llogari për të komentuar')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final userDoc = await _db.collection('users').doc(user.uid).get();
      final userData = userDoc.data();
      final userName = userData?['fullName'] ?? userData?['displayName'] ?? 'Përdorues';
      final userPhotoUrl = userData?['photoUrl'];

      await _db.collection('forum_comments').add({
        'postId': widget.postId,
        'userId': user.uid,
        'userName': userName,
        'userPhotoUrl': userPhotoUrl,
        'content': text,
        'createdAt': FieldValue.serverTimestamp(),
      });

      final postRef = _db.collection('forum_posts').doc(widget.postId);
      await postRef.set({
        'commentCount': FieldValue.increment(1),
      }, SetOptions(merge: true));

      _commentController.clear();
      if (mounted) {
        FocusScope.of(context).unfocus();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gabim: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showReportDialog(String commentId, String reportedUserId) {
    showDialog(
      context: context,
      builder: (context) => ReportContentDialog(
        onReport: (reason) async {
          await _safetyService.reportContent(
            contentId: commentId,
            contentType: 'comment',
            reason: reason,
            reportedUserId: reportedUserId,
          );
          if (mounted) {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Raportimi u dërgua me sukses.')),
            );
          }
        },
      ),
    );
  }

  void _blockUser(String userIdToBlock, String userNameToBlock) async {
    await _safetyService.blockUser(
      blockedUserId: userIdToBlock,
      blockedUserName: userNameToBlock,
    );

    _loadBlockedUsers();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ky përdorues është bllokuar.'),
        ),
      );
    }
  }

  void _showEditCommentDialog(ForumComment comment) {
    final controller = TextEditingController(text: comment.content);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Ndrysho Komentin'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Shkruaj komentin këtu...'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Anulo', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.trim().isEmpty) return;
              await _db.collection('forum_comments').doc(comment.id).set({
                'content': controller.text.trim(),
                'updatedAt': FieldValue.serverTimestamp(),
              }, SetOptions(merge: true));
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Ruaj'),
          ),
        ],
      ),
    );
  }

  void _showDeleteCommentConfirmation(String commentId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Fshi Komentin?'),
        content: const Text('A dëshironi ta fshini këtë koment përgjithmonë?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Anulo', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () async {
              await _db.collection('forum_comments').doc(commentId).delete();
              final postRef = _db.collection('forum_posts').doc(widget.postId);
              await postRef.set({
                'commentCount': FieldValue.increment(-1),
              }, SetOptions(merge: true));
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Fshi', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Diskutimi'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: AppTheme.backgroundColor, width: 2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'POSTIMI',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryColor,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.postTitle,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _db
                  .collection('forum_comments')
                  .where('postId', isEqualTo: widget.postId)
                  .orderBy('createdAt', descending: false)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Ndodhi një gabim gjatë ngarkimit.'));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data?.docs ?? [];
                
                final comments = docs
                    .map((doc) => ForumComment.fromFirestore(doc))
                    .where((comment) => !_blockedUsers.contains(comment.userId))
                    .toList();

                if (comments.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withOpacity(0.05),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.chat_bubble_outline_rounded, size: 48, color: AppTheme.primaryColor.withOpacity(0.3)),
                        ),
                        const SizedBox(height: 16),
                        const Text('Nuk ka komente ende.', style: TextStyle(color: AppTheme.textTertiary, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
                  physics: const BouncingScrollPhysics(),
                  itemCount: comments.length,
                  itemBuilder: (context, index) {
                    return _buildCommentItem(comments[index]);
                  },
                );
              },
            ),
          ),
          _buildCommentInputArea(),
        ],
      ),
    );
  }

  Widget _buildCommentItem(ForumComment comment) {
    final bool isOwner = _authService.currentUser?.uid == comment.userId;

    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UserAvatar(
            photoUrl: comment.userPhotoUrl,
            displayName: comment.userName,
            radius: 18,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(20),
                      bottomLeft: Radius.circular(20),
                      bottomRight: Radius.circular(20),
                    ),
                    boxShadow: [AppTheme.softShadow],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            comment.userName,
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AppTheme.textPrimary),
                          ),
                          GestureDetector(
                            onTapDown: (details) {
                              showMenu(
                                context: context,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                position: RelativeRect.fromLTRB(
                                  details.globalPosition.dx,
                                  details.globalPosition.dy,
                                  details.globalPosition.dx,
                                  details.globalPosition.dy,
                                ),
                                items: isOwner ? [
                                  const PopupMenuItem(value: 'edit', child: Text('Ndrysho')),
                                  const PopupMenuItem(value: 'delete', child: Text('Fshi', style: TextStyle(color: Colors.redAccent))),
                                ] : [
                                  const PopupMenuItem(value: 'report', child: Text('Raporto Përmbajtjen')),
                                  const PopupMenuItem(value: 'block', child: Text('Blloko Përdoruesin', style: TextStyle(color: Colors.redAccent))),
                                ],
                              ).then((value) {
                                if (value == 'edit') _showEditCommentDialog(comment);
                                if (value == 'delete') _showDeleteCommentConfirmation(comment.id);
                                if (value == 'report') _showReportDialog(comment.id, comment.userId);
                                if (value == 'block') {
                                  _blockUser(comment.userId, comment.userName);
                                }
                              });
                            },
                            child: const Icon(Icons.more_horiz_rounded, size: 18, color: AppTheme.textTertiary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        comment.content,
                        style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary, height: 1.5, fontWeight: FontWeight.w500),
                      ),
                      if (comment.updatedAt != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6.0),
                          child: Text(
                            '(e përditësuar)',
                            style: TextStyle(fontSize: 9, color: AppTheme.textTertiary, fontStyle: FontStyle.italic),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8.0, top: 6.0),
                  child: Text(
                    DateFormat('dd/MM HH:mm').format(comment.createdAt),
                    style: const TextStyle(color: AppTheme.textTertiary, fontSize: 10, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentInputArea() {
    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 12,
        bottom: MediaQuery.of(context).padding.bottom + 16,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.backgroundColor,
                borderRadius: BorderRadius.circular(28),
              ),
              child: TextField(
                controller: _commentController,
                maxLines: null,
                style: const TextStyle(fontSize: 15),
                decoration: const InputDecoration(
                  hintText: 'Shto një koment...',
                  hintStyle: TextStyle(color: AppTheme.textTertiary, fontSize: 14),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          _isSubmitting
              ? const SizedBox(width: 32, height: 32, child: CircularProgressIndicator(strokeWidth: 2))
              : GestureDetector(
                  onTap: _submitComment,
                  child: Container(
                    height: 48,
                    width: 48,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor,
                      shape: BoxShape.circle,
                      boxShadow: [AppTheme.primaryShadow],
                    ),
                    child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                  ),
                ),
        ],
      ),
    );
  }
}
