import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shtatzania_ime_new/models/forum_comment.dart';
import 'package:shtatzania_ime_new/services/auth_service.dart';
import 'package:shtatzania_ime_new/services/forum_safety_service.dart';
import 'package:shtatzania_ime_new/widgets/forum_safety_widgets.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/widgets/user_avatar.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';
import 'package:shtatzania_ime_new/services/locale_provider.dart';
import 'package:shtatzania_ime_new/services/ai_service.dart';

class CommentsScreen extends StatefulWidget {
  final String postId;
  final String postTitle;

  const CommentsScreen({super.key, required this.postId, required this.postTitle});

  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> {
  final TextEditingController _commentController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();
  final ForumSafetyService _safetyService = ForumSafetyService();
  final AIService _aiService = AIService();
  
  bool _isSubmitting = false;
  List<String> _blockedUsers = [];
  
  // Translation cache: Map<commentId, translatedText>
  final Map<String, String> _translationCache = {};
  // Track which comments are currently showing translation
  final Set<String> _showingTranslation = {};
  // Track loading state per comment
  final Set<String> _loadingTranslation = {};

  @override
  void initState() {
    super.initState();
    _loadBlockedUsers();
    _debugLogInfo();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  void _debugLogInfo() {
    final user = _authService.currentUser;
    debugPrint('--- FORUM DEBUG INFO ---');
    debugPrint('USER UID: ${user?.uid ?? "Not logged in"}');
    debugPrint('COMMENTS PATH: forum_posts/${widget.postId}/comments');
    debugPrint('------------------------');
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

      // Get current language
      final languageCode = Provider.of<LocaleProvider>(context, listen: false).locale?.languageCode ?? 'sq';

      // Add to nested collection: forum_posts/{postId}/comments
      await _db.collection('forum_posts').doc(widget.postId).collection('comments').add({
        'postId': widget.postId,
        'userId': user.uid,
        'userName': userName,
        'userPhotoUrl': userPhotoUrl,
        'content': text,
        'createdAt': FieldValue.serverTimestamp(),
        'language': languageCode,
      });

      final postRef = _db.collection('forum_posts').doc(widget.postId);
      await postRef.update({
        'commentCount': FieldValue.increment(1),
      });

      _commentController.clear();
      if (mounted) {
        FocusScope.of(context).unfocus();
        // Scroll to bottom (0 in reversed list)
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    } catch (e, stack) {
      debugPrint('SUBMIT COMMENT ERROR: $e');
      debugPrint('STACK TRACE: $stack');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gabim: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _translateComment(ForumComment comment) async {
    if (_showingTranslation.contains(comment.id)) {
      setState(() => _showingTranslation.remove(comment.id));
      return;
    }

    if (_translationCache.containsKey(comment.id)) {
      setState(() => _showingTranslation.add(comment.id));
      return;
    }

    setState(() => _loadingTranslation.add(comment.id));

    try {
      final currentLanguage = Provider.of<LocaleProvider>(context, listen: false).locale?.languageCode ?? 'sq';
      final targetLanguageName = currentLanguage == 'en' ? 'English' : 'Albanian';
      
      final prompt = "Translate the following forum comment to $targetLanguageName. Return only the translated text: ${comment.content}";
      
      final translation = await _aiService.getResponse(prompt);
      
      if (translation.startsWith("Problem me rrjetin") || translation.startsWith("Asistenti ka një vështirësi") || translation.contains("Gabim teknik")) {
         throw Exception("Translation unavailable.");
      }

      _translationCache[comment.id] = translation;
      if (mounted) {
        setState(() {
          _loadingTranslation.remove(comment.id);
          _showingTranslation.add(comment.id);
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingTranslation.remove(comment.id));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Translation unavailable.')),
        );
      }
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
              await _db
                  .collection('forum_posts')
                  .doc(widget.postId)
                  .collection('comments')
                  .doc(comment.id)
                  .set({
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
              await _db
                  .collection('forum_posts')
                  .doc(widget.postId)
                  .collection('comments')
                  .doc(commentId)
                  .delete();
              final postRef = _db.collection('forum_posts').doc(widget.postId);
              await postRef.update({
                'commentCount': FieldValue.increment(-1),
              });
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
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          _buildPostContentHeader(),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _db
                  .collection('forum_posts')
                  .doc(widget.postId)
                  .collection('comments')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  debugPrint('ERROR: ${snapshot.error}');
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text('Gabim: ${snapshot.error}'),
                    ),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return _buildSkeletonComments();
                }

                final docs = snapshot.data?.docs ?? [];

                final comments = docs.map((doc) {
                  try {
                    return ForumComment.fromFirestore(doc);
                  } catch (e) {
                    debugPrint('COMMENT PARSE ERROR: $e');
                    return null;
                  }
                }).whereType<ForumComment>()
                    .where((comment) => !_blockedUsers.contains(comment.userId))
                    .toList();

                if (comments.isEmpty) {
                  return _buildEmptyComments();
                }

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                  physics: const BouncingScrollPhysics(),
                  reverse: true,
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

  Widget _buildPostContentHeader() {
    return StreamBuilder<DocumentSnapshot>(
      stream: _db.collection('forum_posts').doc(widget.postId).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          debugPrint('HEADER STREAM ERROR: ${snapshot.error}');
        }
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const SizedBox.shrink();
        }
        
        final data = snapshot.data!.data() as Map<String, dynamic>;
        final content = data['content'] ?? '';
        final postLang = data['language'] ?? 'sq';
        final currentAppLang = Provider.of<LocaleProvider>(context).locale?.languageCode ?? 'sq';

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(32),
              bottomRight: Radius.circular(32),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 15,
                offset: const Offset(0, 5),
              )
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 4,
                    height: 18,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'DISKUTIMI',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.primaryColor,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                _showingTranslation.contains(widget.postId) ? (_translationCache[widget.postId] ?? content) : content,
                style: const TextStyle(
                  fontSize: 15, 
                  fontWeight: FontWeight.w600, 
                  color: AppTheme.textPrimary,
                  height: 1.5,
                ),
              ),
              if (postLang != currentAppLang)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: GestureDetector(
                    onTap: () async {
                       if (_showingTranslation.contains(widget.postId)) {
                         setState(() => _showingTranslation.remove(widget.postId));
                       } else if (_translationCache.containsKey(widget.postId)) {
                         setState(() => _showingTranslation.add(widget.postId));
                       } else {
                         setState(() => _loadingTranslation.add(widget.postId));
                         try {
                           final targetLanguageName = currentAppLang == 'en' ? 'English' : 'Albanian';
                           final prompt = "Translate the following forum post to $targetLanguageName. Return only the translated text: $content";
                           final translation = await _aiService.getResponse(prompt);
                           if (translation.startsWith("Problem me rrjetin") || translation.startsWith("Asistenti ka një vështirësi") || translation.contains("Gabim teknik")) {
                              throw Exception("Translation unavailable.");
                           }
                           _translationCache[widget.postId] = translation;
                           if (mounted) {
                             setState(() {
                               _loadingTranslation.remove(widget.postId);
                               _showingTranslation.add(widget.postId);
                             });
                           }
                         } catch (e) {
                           if (mounted) {
                             setState(() => _loadingTranslation.remove(widget.postId));
                             ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Translation unavailable.')));
                           }
                         }
                       }
                    },
                    child: _loadingTranslation.contains(widget.postId) 
                      ? const SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(
                        _showingTranslation.contains(widget.postId) ? '🌐 Show original' : '🌐 Translate',
                        style: const TextStyle(color: AppTheme.primaryColor, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                  ),
                ),
            ],
          ),
        );
      }
    );
  }

  Widget _buildEmptyComments() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.06),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.chat_bubble_outline_rounded,
              size: 56,
              color: AppTheme.primaryColor.withOpacity(0.3),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Asnjë koment ende',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Bëhu e para që jep një mendim ose këshillë.',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildSkeletonComments() {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: 5,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(radius: 18, backgroundColor: Colors.grey[100]),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommentItem(ForumComment comment) {
    final bool isMe = _authService.currentUser?.uid == comment.userId;
    final currentAppLang = Provider.of<LocaleProvider>(context).locale?.languageCode ?? 'sq';
    final isTranslated = _showingTranslation.contains(comment.id);
    final displayedContent = isTranslated ? (_translationCache[comment.id] ?? comment.content) : comment.content;

    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) ...[
            UserAvatar(
              photoUrl: comment.userPhotoUrl,
              displayName: comment.userName,
              radius: 17,
            ),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                if (!isMe)
                  Padding(
                    padding: const EdgeInsets.only(left: 10, bottom: 4),
                    child: Text(
                      comment.userName,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        color: AppTheme.textSecondary.withOpacity(0.8),
                      ),
                    ),
                  ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.75,
                  ),
                  decoration: BoxDecoration(
                    color: isMe ? AppTheme.primaryColor : Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(22),
                      topRight: const Radius.circular(22),
                      bottomLeft: Radius.circular(isMe ? 22 : 4),
                      bottomRight: Radius.circular(isMe ? 4 : 22),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: isMe 
                            ? AppTheme.primaryColor.withOpacity(0.2) 
                            : Colors.black.withOpacity(0.04),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayedContent,
                        style: TextStyle(
                          fontSize: 15,
                          color: isMe ? Colors.white : AppTheme.textPrimary,
                          height: 1.4,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (comment.updatedAt != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            '(e përditësuar)',
                            style: TextStyle(
                              fontSize: 9,
                              color: isMe ? Colors.white70 : AppTheme.textTertiary,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      if (comment.language != currentAppLang)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: GestureDetector(
                            onTap: () => _translateComment(comment),
                            child: _loadingTranslation.contains(comment.id)
                              ? const SizedBox(width: 10, height: 10, child: CircularProgressIndicator(strokeWidth: 2))
                              : Text(
                                isTranslated ? '🌐 Show original' : '🌐 Translate',
                                style: TextStyle(
                                  color: isMe ? Colors.white.withOpacity(0.9) : AppTheme.primaryColor,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(
                    left: isMe ? 0 : 8,
                    right: isMe ? 8 : 0,
                    top: 6,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isMe) ...[
                        _buildCommentMore(comment, isMe),
                        const SizedBox(width: 6),
                      ],
                      Text(
                        DateFormat('HH:mm').format(comment.createdAt),
                        style: TextStyle(
                          color: AppTheme.textTertiary.withOpacity(0.8),
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (!isMe) ...[
                        const SizedBox(width: 6),
                        _buildCommentMore(comment, isMe),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (isMe) const SizedBox(width: 4),
        ],
      ),
    );
  }

  Widget _buildCommentMore(ForumComment comment, bool isOwner) {
    return GestureDetector(
      onTapDown: (details) {
        showMenu(
          context: context,
          elevation: 8,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          position: RelativeRect.fromLTRB(
            details.globalPosition.dx,
            details.globalPosition.dy,
            details.globalPosition.dx,
            details.globalPosition.dy,
          ),
          items: isOwner ? [
            const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit_outlined, size: 18), SizedBox(width: 8), Text('Ndrysho')])),
            const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete_outline_rounded, size: 18, color: Colors.red), SizedBox(width: 8), Text('Fshi', style: TextStyle(color: Colors.red))])),
          ] : [
            const PopupMenuItem(value: 'report', child: Row(children: [Icon(Icons.flag_outlined, size: 18), SizedBox(width: 8), Text('Raporto')])),
            const PopupMenuItem(value: 'block', child: Row(children: [Icon(Icons.block_flipped, size: 18, color: Colors.red), SizedBox(width: 8), Text('Blloko', style: TextStyle(color: Colors.red))])),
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
    );
  }

  Widget _buildCommentInputArea() {
    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).padding.bottom + 20,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.backgroundColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.black.withOpacity(0.03)),
              ),
              child: TextField(
                controller: _commentController,
                maxLines: null,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                decoration: const InputDecoration(
                  hintText: 'Shto një mendim...',
                  hintStyle: TextStyle(color: AppTheme.textTertiary, fontSize: 14, fontWeight: FontWeight.w500),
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
              ? const SizedBox(width: 48, height: 48, child: Center(child: CircularProgressIndicator(strokeWidth: 3)))
              : GestureDetector(
                  onTap: _submitComment,
                  child: Container(
                    height: 48,
                    width: 48,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppTheme.primaryColor, AppTheme.primaryColor.withOpacity(0.8)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryColor.withOpacity(0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                  ),
                ),
        ],
      ),
    );
  }
}
