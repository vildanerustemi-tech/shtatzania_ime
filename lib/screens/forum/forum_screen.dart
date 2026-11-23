import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/screens/forum/create_post_screen.dart';
import 'package:shtatzania_ime_new/screens/forum/comments_screen.dart';
import 'package:shtatzania_ime_new/services/forum_safety_service.dart';
import 'package:shtatzania_ime_new/models/forum_post.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';
import 'package:shtatzania_ime_new/services/ai_service.dart';
import 'package:shtatzania_ime_new/utils/forum_utils.dart';

class ForumScreen extends StatefulWidget {
  const ForumScreen({super.key});

  @override
  State<ForumScreen> createState() => _ForumScreenState();
}

class _ForumScreenState extends State<ForumScreen> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final ScrollController _scrollController = ScrollController();
  final ForumSafetyService _safetyService = ForumSafetyService();
  String _selectedCategoryInternal = 'Të gjitha';
  final List<String> _blockedUsers = [];
  int _lastPostCount = 0;
  bool _isInitialLoad = true;

  // Translation State
  final Map<String, String> _translatedPosts = {};
  final Map<String, bool> _loadingPosts = {};
  final Map<String, bool> _failedPosts = {};

  // Premium Design System Colors
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF2D3142);
  static const kTextGrey = Color(0xFF6B7280);
  static const kCardRadius = 32.0;

  final List<String> _categoriesInternal = [
    'Të gjitha',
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
    _loadBlockedUsers();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _loadBlockedUsers() async {
    try {
      final blocked = await _safetyService.getBlockedUsers();
      if (mounted) {
        setState(() {
          _blockedUsers.clear();
          _blockedUsers.addAll(blocked);
        });
      }
    } catch (e) {
      debugPrint('Error loading blocked users: $e');
    }
  }

  void _scrollToTop({bool animate = true}) {
    if (_scrollController.hasClients) {
      if (animate) {
        _scrollController.animateTo(0, duration: const Duration(milliseconds: 500), curve: Curves.easeOut);
      } else {
        _scrollController.jumpTo(0);
      }
    }
  }

  Future<void> _toggleLike(ForumPost post) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final isLiked = post.likedBy.contains(uid);
    final postRef = _db.collection('forum_posts').doc(post.id);

    try {
      if (isLiked) {
        await postRef.update({
          'likes': FieldValue.increment(-1),
          'likedBy': FieldValue.arrayRemove([uid]),
        });
      } else {
        await postRef.update({
          'likes': FieldValue.increment(1),
          'likedBy': FieldValue.arrayUnion([uid]),
        });
      }
    } catch (e) {
      debugPrint('Error toggling like: $e');
    }
  }

  void _deletePost(String postId) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      await _db.collection('forum_posts').doc(postId).delete();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.forumPostDeleted)),
        );
      }
    } catch (e) {
      debugPrint('Error deleting post: $e');
    }
  }

  void _reportPost(ForumPost post) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
        title: Text(l10n.forumReportConfirmTitle, style: const TextStyle(fontWeight: FontWeight.w900)),
        content: Text(l10n.forumReportConfirmContent),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel, style: const TextStyle(color: kTextGrey))),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _safetyService.reportContent(
                contentId: post.id,
                contentType: 'post',
                reason: 'Reported by user',
                reportedUserId: post.userId,
              );
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.forumPostReported)),
                );
              }
            },
            child: Text(l10n.forumReport, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _blockUser(String userId, String userName) async {
    final l10n = AppLocalizations.of(context)!;
    await _safetyService.blockUser(blockedUserId: userId, blockedUserName: userName);
    _loadBlockedUsers();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.forumUserBlocked(userName))),
      );
    }
  }

  Future<void> _translatePost(ForumPost post) async {
    if (_loadingPosts[post.id] == true) return;

    final l10n = AppLocalizations.of(context)!;
    final targetLanguage = l10n.localeName == 'en' ? 'en' : 'sq';

    setState(() {
      _loadingPosts[post.id] = true;
      _failedPosts[post.id] = false;
    });

    try {
      final translatedText = await AIService().translateText(
        post.content,
        targetLanguage: targetLanguage,
      );

      if (mounted) {
        setState(() {
          _loadingPosts[post.id] = false;
          if (translatedText != null) {
            _translatedPosts[post.id] = translatedText;
            if (translatedText.trim() == post.content.trim()) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.localeName == 'en' ? 'Content is already in English' : 'Përmbajtja është tashmë në Shqip'),
                  duration: const Duration(seconds: 2),
                ),
              );
            }
          } else {
            _failedPosts[post.id] = true;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.forumTranslationFailed)),
            );
          }
        });
      }
    } catch (e) {
      debugPrint('Translation error for post ${post.id}: $e');
      if (mounted) {
        setState(() {
          _loadingPosts[post.id] = false;
          _failedPosts[post.id] = true;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.forumTranslationFailed)),
          );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Theme(
      data: Theme.of(context).copyWith(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: kPrimary,
          primary: kPrimary,
          surface: kWhite,
          surfaceContainerHighest: kBackground,
        ),
      ),
      child: Scaffold(
        backgroundColor: kBackground,
        floatingActionButton: _buildFAB(l10n),
        body: RefreshIndicator(
          onRefresh: () async {
            _loadBlockedUsers();
            setState(() {});
          },
          color: kPrimary,
          child: CustomScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildAppBar(l10n),
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    const BannerAdWidget(),
                    _buildSafetyNotice(l10n),
                    _buildCategories(l10n),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
              StreamBuilder<QuerySnapshot>(
                stream: _db
                    .collection('forum_posts')
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return SliverFillRemaining(
                      child: Center(child: Text(l10n.errorUnknown(snapshot.error.toString()))),
                    );
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return SliverToBoxAdapter(child: _buildShimmerLoading());
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return SliverFillRemaining(child: _buildEmptyState(l10n));
                  }

                  var posts = snapshot.data!.docs
                      .map((doc) => ForumPost.fromFirestore(doc))
                      .where((post) => !_blockedUsers.contains(post.userId))
                      .toList();

                  if (_selectedCategoryInternal != 'Të gjitha') {
                    posts = posts.where((p) => p.category == _selectedCategoryInternal).toList();
                  }

                  if (posts.isEmpty) return SliverFillRemaining(child: _buildEmptyState(l10n));

                  if (posts.length != _lastPostCount) {
                    final bool shouldAnimate = !_isInitialLoad && posts.length > _lastPostCount;
                    _lastPostCount = posts.length;
                    if (shouldAnimate) {
                      _scrollToTop(animate: true);
                    }
                    _isInitialLoad = false;
                  }

                  const int adInterval = 6;

                  return SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          if (index != 0 && index % (adInterval + 1) == adInterval) {
                            return const Padding(
                              padding: EdgeInsets.only(bottom: 24.0),
                              child: BannerAdWidget(),
                            );
                          }

                          final postIndex = index - (index ~/ (adInterval + 1));
                          if (postIndex >= posts.length) return null;

                          return _buildPostCard(context, posts[postIndex], postIndex, l10n);
                        },
                        childCount: posts.length + (posts.length ~/ adInterval),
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

  Widget _buildFAB(AppLocalizations l10n) {
    return FloatingActionButton.extended(
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const CreatePostScreen()),
      ),
      backgroundColor: kPrimary,
      elevation: 12,
      icon: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.add_comment_rounded, color: Colors.white, size: 22),
      ),
      label: Text(
        l10n.forumDiscuto,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
          fontSize: 14,
        ),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
    );
  }

  Widget _buildAppBar(AppLocalizations l10n) {
    return SliverAppBar(
      expandedHeight: 140.0,
      floating: true,
      pinned: true,
      backgroundColor: kBackground,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          l10n.community,
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            color: kTextDark,
            fontSize: 28,
            letterSpacing: -1.2,
          ),
        ),
        centerTitle: false,
        titlePadding: const EdgeInsets.only(left: 24, bottom: 20, right: 24),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                kPrimary.withOpacity(0.08),
                kBackground,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSafetyNotice(AppLocalizations l10n) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [const Color(0xFFE3F2FD), Colors.blue.shade50],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.blue.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.5),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.health_and_safety_rounded, color: Color(0xFF1976D2), size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              l10n.forumSafetyNotice,
              style: const TextStyle(fontSize: 13, color: Color(0xFF1976D2), fontWeight: FontWeight.w700, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories(AppLocalizations l10n) {
    return Container(
      height: 68,
      padding: const EdgeInsets.only(top: 10),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _categoriesInternal.length,
        itemBuilder: (context, index) {
          final internalCat = _categoriesInternal[index];
          final isSelected = _selectedCategoryInternal == internalCat;
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ChoiceChip(
              label: Text(ForumUtils.getLocalizedCategory(l10n, internalCat)),
              selected: isSelected,
              onSelected: (val) {
                if (val) setState(() => _selectedCategoryInternal = internalCat);
              },
              backgroundColor: kWhite,
              selectedColor: kPrimary,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : kTextGrey,
                fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
                fontSize: 14,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(100),
                side: BorderSide(
                  color: isSelected ? kPrimary : Colors.black.withOpacity(0.06),
                  width: 1.5,
                ),
              ),
              elevation: isSelected ? 8 : 0,
              shadowColor: kPrimary.withOpacity(0.4),
              pressElevation: 0,
              showCheckmark: false,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPostCard(BuildContext context, ForumPost post, int index, AppLocalizations l10n) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    final bool isLiked = post.likedBy.contains(currentUserId);
    final String? translatedText = _translatedPosts[post.id];
    final bool isLoading = _loadingPosts[post.id] ?? false;
    final bool hasFailed = _failedPosts[post.id] ?? false;
    final bool isUserLanguage = post.language == l10n.localeName;
    final bool isUnchanged = translatedText != null && translatedText.trim() == post.content.trim();
    final bool showTranslation = translatedText != null && !isUnchanged;

    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 500 + (index % 5 * 100)),
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 30 * (1 - value)),
          child: child,
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 24),
        decoration: BoxDecoration(
          color: kWhite,
          borderRadius: BorderRadius.circular(kCardRadius),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CommentsScreen(
                  postId: post.id,
                  postTitle: post.title,
                ),
              ),
            ),
            borderRadius: BorderRadius.circular(kCardRadius),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Hero(
                        tag: 'avatar_${post.id}',
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: kPrimary.withOpacity(0.2), width: 1.5),
                          ),
                          child: CircleAvatar(
                            radius: 22,
                            backgroundColor: kBackground,
                            backgroundImage: post.userPhotoUrl != null ? NetworkImage(post.userPhotoUrl!) : null,
                            child: post.userPhotoUrl == null ? const Icon(Icons.person, color: kPrimary) : null,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              post.userName,
                              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: kTextDark, letterSpacing: -0.3),
                            ),
                            Text(
                              DateFormat('dd MMM, HH:mm', l10n.localeName).format(post.createdAt),
                              style: TextStyle(fontSize: 12, color: kTextGrey.withOpacity(0.8), fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: kPrimary.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(100),
                          border: Border.all(color: kPrimary.withOpacity(0.1), width: 1),
                        ),
                        child: Text(
                          ForumUtils.getLocalizedCategory(l10n, post.category).toUpperCase(),
                          style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: kPrimary, letterSpacing: 0.8),
                        ),
                      ),
                      _buildPostMenu(post, currentUserId, l10n),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (post.title.isNotEmpty && post.title != post.content)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Text(
                        post.title,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.4, height: 1.3),
                      ),
                    ),
                  Text(
                    showTranslation ? translatedText! : post.content,
                    style: TextStyle(
                      fontSize: 15,
                      color: kTextDark.withOpacity(0.9),
                      height: 1.6,
                      fontWeight: showTranslation ? FontWeight.w600 : FontWeight.w500,
                      fontStyle: showTranslation ? FontStyle.italic : FontStyle.normal,
                    ),
                    maxLines: showTranslation ? null : 4,
                    overflow: showTranslation ? null : TextOverflow.ellipsis,
                  ),
                  if (post.imageUrl != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.network(
                          post.imageUrl!,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  if (translatedText != null || isLoading || hasFailed || !isUserLanguage)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: _buildTranslateButton(post, translatedText, isLoading, hasFailed, l10n),
                      ),
                    ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _buildActionBtn(
                        icon: isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        label: '${post.likes}',
                        color: isLiked ? Colors.redAccent : kTextGrey,
                        onTap: () => _toggleLike(post),
                      ),
                      const SizedBox(width: 20),
                      _buildActionBtn(
                        icon: Icons.chat_bubble_outline_rounded,
                        label: '${post.commentCount}',
                        color: kTextGrey,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CommentsScreen(
                              postId: post.id,
                              postTitle: post.title,
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      Flexible(
                        child: Text(
                          l10n.forumJoinConversation,
                          textAlign: TextAlign.end,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: const TextStyle(
                            color: kPrimary,
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 12,
                        color: kPrimary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTranslateButton(ForumPost post, String? translatedText, bool isLoading, bool hasFailed, AppLocalizations l10n) {
    if (isLoading) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 12,
            height: 12,
            child: CircularProgressIndicator(strokeWidth: 2, color: kPrimary),
          ),
          const SizedBox(width: 8),
          Text(
            l10n.forumTranslating,
            style: const TextStyle(fontSize: 12, color: kPrimary, fontWeight: FontWeight.bold),
          ),
        ],
      );
    }

    if (hasFailed) {
      return TextButton.icon(
        onPressed: () => _translatePost(post),
        icon: const Icon(Icons.refresh_rounded, size: 16, color: Colors.red),
        label: Text(
          l10n.retry,
          style: const TextStyle(fontSize: 12, color: Colors.red, fontWeight: FontWeight.bold),
        ),
        style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
      );
    }

    final bool isShowingTranslation = translatedText != null && translatedText.trim() != post.content.trim();

    return GestureDetector(
      onTap: () {
        if (translatedText != null) {
          setState(() => _translatedPosts.remove(post.id));
        } else {
          _translatePost(post);
        }
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isShowingTranslation ? Icons.undo_rounded : Icons.translate_rounded,
            size: 16,
            color: kPrimary,
          ),
          const SizedBox(width: 6),
          Text(
            isShowingTranslation ? l10n.forumShowOriginal : l10n.forumTranslate,
            style: const TextStyle(
              fontSize: 12,
              color: kPrimary,
              fontWeight: FontWeight.w800,
              decoration: TextDecoration.underline,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionBtn({required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(100),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.06),
          borderRadius: BorderRadius.circular(100),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _buildPostMenu(ForumPost post, String? currentUserId, AppLocalizations l10n) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert_rounded, color: kTextGrey, size: 22),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 10,
      shadowColor: Colors.black26,
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'translate',
          child: Row(
            children: [
              const Icon(Icons.translate_rounded, size: 20, color: kPrimary),
              const SizedBox(width: 12),
              Text(l10n.forumTranslate, style: const TextStyle(fontWeight: FontWeight.w700, color: kPrimary)),
            ],
          ),
        ),
        if (currentUserId == post.userId)
          PopupMenuItem(
            value: 'delete',
            child: Row(
              children: [
                const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 20),
                const SizedBox(width: 12),
                Text(l10n.forumDeletePost, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        PopupMenuItem(
          value: 'block',
          child: Row(
            children: [
              const Icon(Icons.block_outlined, size: 20, color: kTextDark),
              const SizedBox(width: 12),
              Text(l10n.forumBlockUser, style: const TextStyle(fontWeight: FontWeight.w700)),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'report',
          child: Row(
            children: [
              const Icon(Icons.flag_outlined, size: 20, color: kTextDark),
              const SizedBox(width: 12),
              Text(l10n.forumReport, style: const TextStyle(fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ],
      onSelected: (value) async {
        if (value == 'translate') _translatePost(post);
        if (value == 'delete') _deletePost(post.id);
        if (value == 'block') _blockUser(post.userId, post.userName);
        if (value == 'report') _reportPost(post);
      },
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(40),
              decoration: BoxDecoration(
                color: kWhite,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: kPrimary.withOpacity(0.1), blurRadius: 30, offset: const Offset(0, 15)),
                ],
              ),
              child: const Icon(Icons.forum_outlined, size: 70, color: Color(0xFFFFB7D2)),
            ),
            const SizedBox(height: 40),
            Text(
              l10n.forumEmptyTitle,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.6),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.forumEmptySubtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: kTextGrey, fontSize: 16, height: 1.5, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: List.generate(3, (index) => Container(
          height: 220,
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 24),
          decoration: BoxDecoration(
            color: kWhite,
            borderRadius: BorderRadius.circular(kCardRadius),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
          ),
          child: Column(
            children: [
              Container(
                height: 80,
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    CircleAvatar(radius: 22, backgroundColor: kBackground.withOpacity(0.5)),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(width: 120, height: 10, color: kBackground),
                        const SizedBox(height: 6),
                        Container(width: 80, height: 8, color: kBackground),
                      ],
                    )
                  ],
                ),
              ),
              Expanded(child: Container(margin: const EdgeInsets.symmetric(horizontal: 24), color: kBackground.withOpacity(0.3))),
              const SizedBox(height: 24),
            ],
          ),
        )),
      ),
    );
  }
}
