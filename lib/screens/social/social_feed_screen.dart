import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/models/social_models.dart';
import 'package:shtatzania_ime_new/services/social_service.dart';

import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:share_plus/share_plus.dart';
import 'create_post_screen.dart';
import 'social_profile_screen.dart';

class SocialFeedScreen extends StatefulWidget {
  const SocialFeedScreen({super.key});

  @override
  State<SocialFeedScreen> createState() => _SocialFeedScreenState();
}

class _SocialFeedScreenState extends State<SocialFeedScreen> with SingleTickerProviderStateMixin {
  bool get _english => Localizations.localeOf(context).languageCode == 'en';
  String _t(String sq, String en) => _english ? en : sq;

  late TabController _tabController;
  final SocialService _socialService = SocialService();

  // Premium Design System Colors
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF2D3142);
  static const kTextGrey = Color(0xFF6B7280);
  static const kCardRadius = 28.0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: kPrimary,
          primary: kPrimary,
          surface: kWhite,
          background: kBackground,
        ),
      ),
      child: Scaffold(
        backgroundColor: kBackground,
        appBar: AppBar(
          backgroundColor: kBackground,
          elevation: 0,
          scrolledUnderElevation: 0,
          toolbarHeight: 70,
          title: const Text(
            'Moments',
            style: TextStyle(
              color: kTextDark,
              fontWeight: FontWeight.w900,
              fontSize: 30,
              letterSpacing: -1.2,
            ),
          ),
          centerTitle: false,
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: IconButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreatePostScreen())),
                icon: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: kPrimary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: kPrimary.withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.add_rounded, color: Colors.white, size: 24),
                ),
              ),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(60),
            child: Align(
              alignment: Alignment.centerLeft,
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                dividerColor: Colors.transparent,
                indicatorColor: kPrimary,
                indicatorWeight: 4,
                indicatorSize: TabBarIndicatorSize.label,
                indicatorPadding: const EdgeInsets.only(top: 45),
                labelColor: kTextDark,
                unselectedLabelColor: kTextGrey.withOpacity(0.4),
                labelStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, letterSpacing: -0.5),
                unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                tabs: [
                  Tab(text: _t('PËR TY', 'FOR YOU')),
                  Tab(text: 'TRENDING'),
                ],
              ),
            ),
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildFeed(isTrending: false),
            _buildFeed(isTrending: true),
          ],
        ),
      ),
    );
  }

  Widget _buildFeed({required bool isTrending}) {
    return StreamBuilder<List<String>>(
      stream: _socialService.getBlockedUsersStream(),
      builder: (context, blockedSnapshot) {
        final blockedUsers = blockedSnapshot.data ?? [];
        return StreamBuilder<List<SocialPost>>(
          stream: isTrending ? _socialService.getTrendingPosts() : _socialService.getFeedPosts(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: kPrimary));
            }
            final allPosts = snapshot.data ?? [];
            final posts = allPosts.where((p) => !blockedUsers.contains(p.userId)).toList();

            if (posts.isEmpty) {
              return _buildEmptyState();
            }

            return ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(vertical: 20),
              itemCount: posts.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _buildCreatePostPreview();
                }

                final postIndex = index - 1;
                final post = posts[postIndex];
                Widget postWidget = _buildPostCard(post, postIndex);

                if (postIndex > 0 && postIndex % 5 == 0) {
                  return Column(
                    children: [
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: BannerAdWidget(),
                      ),
                      postWidget,
                    ],
                  );
                }
                return postWidget;
              },
            );
          },
        );
      },
    );
  }

  Widget _buildCreatePostPreview() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 6)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: kPrimary.withOpacity(0.2), width: 1.5),
            ),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: kBackground,
              child: const Icon(Icons.person, color: kPrimary, size: 24),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreatePostScreen())),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                decoration: BoxDecoration(
                  color: kBackground,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  _t('Ndaj një moment me ne...', 'Share a moment with us...'),
                  style: TextStyle(color: kTextGrey.withOpacity(0.6), fontWeight: FontWeight.w600, fontSize: 14),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          IconButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreatePostScreen())),
            icon: const Icon(Icons.photo_library_rounded, color: kPrimary, size: 24),
          ),
        ],
      ),
    );
  }

  Widget _buildPostCard(SocialPost post, int index) {
    final String currentUserId = _socialService.currentUserId;
    final bool isLiked = post.likedBy.contains(currentUserId);
    final bool isOwner = post.userId == currentUserId;

    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 400 + (index % 3 * 100)),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(left: 20, right: 20, bottom: 28),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Header
            Padding(
              padding: const EdgeInsets.all(18.0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
  debugPrint('[SOCIAL AUDIT] postId=${post.id} postUserId=${post.userId} currentUserId=${_socialService.currentUserId}');
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => SocialProfileScreen(uid: post.userId),
    ),
  );
},
                    child: Hero(
                      tag: 'avatar_${post.id}',
                      child: Container(
                        padding: const EdgeInsets.all(2.5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [kPrimary, Color(0xFFFFB2D1)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 24,
                          backgroundColor: kWhite,
                          child: CircleAvatar(
                            radius: 22,
                            backgroundColor: kBackground,
                            backgroundImage: post.userPhotoUrl != null ? CachedNetworkImageProvider(post.userPhotoUrl!) : null,
                            child: post.userPhotoUrl == null ? const Icon(Icons.person, color: kPrimary, size: 24) : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
  debugPrint('[SOCIAL AUDIT] postId=${post.id} postUserId=${post.userId} currentUserId=${_socialService.currentUserId}');
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => SocialProfileScreen(uid: post.userId),
    ),
  );
},
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            post.userName,
                            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: kTextDark, letterSpacing: -0.5),
                          ),
                          Text(
                            DateFormat('dd MMMM, HH:mm', _english ? 'en' : 'sq').format(post.createdAt),
                            style: TextStyle(color: kTextGrey.withOpacity(0.7), fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                  _buildPostMenu(post, isOwner),
                ],
              ),
            ),

            // Post Image
            if (post.imageUrl != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Hero(
                  tag: 'post_image_${post.id}',
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: CachedNetworkImage(
                      imageUrl: post.imageUrl!,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        height: 350,
                        decoration: BoxDecoration(
                          color: kBackground,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const Center(child: CircularProgressIndicator(strokeWidth: 2, color: kPrimary)),
                      ),
                    ),
                  ),
                ),
              ),

            // Actions
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              child: Row(
                children: [
                  _buildActionButton(
                    icon: isLiked ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
                    color: isLiked ? Colors.redAccent : kTextDark,
                    onPressed: () => _socialService.toggleLike(post.id),
                    label: post.likesCount > 0 ? post.likesCount.toString() : null,
                    isSelected: isLiked,
                  ),
                  _buildActionButton(
                    icon: Icons.chat_bubble_outline_rounded,
                    color: kTextDark,
                    onPressed: () => _showCommentsSheet(post),
                    label: post.commentsCount > 0 ? post.commentsCount.toString() : null,
                  ),
                  _buildActionButton(
                    icon: Icons.ios_share_rounded,
                    color: kTextDark,
                    onPressed: () => _sharePost(post),
                  ),
                  const Spacer(),
                  StreamBuilder<bool>(
                    stream: _socialService.isPostSaved(post.id),
                    builder: (context, snapshot) {
                      final bool isSaved = snapshot.data ?? false;
                      return _buildActionButton(
                        icon: isSaved ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
                        color: isSaved ? kPrimary : kTextDark,
                        onPressed: () => _socialService.toggleSavePost(post),
                        isSelected: isSaved,
                      );
                    },
                  ),
                ],
              ),
            ),

            // Caption
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 4, 22, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      style: const TextStyle(color: kTextDark, fontSize: 15, height: 1.5, letterSpacing: -0.2),
                      children: [
                        TextSpan(
                          text: '${post.userName} ',
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                        TextSpan(
                          text: post.caption,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                  if (post.commentsCount > 0)
                    GestureDetector(
                      onTap: () => _showCommentsSheet(post),
                      child: Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          _t('Shiko të gjitha ${post.commentsCount} komentet', 'View all ${post.commentsCount} comments'),
                          style: TextStyle(color: kPrimary.withOpacity(0.85), fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: -0.3),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
    String? label,
    bool isSelected = false,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedScale(
              scale: isSelected ? 1.2 : 1.0,
              duration: const Duration(milliseconds: 200),
              child: Icon(
                icon,
                color: isSelected ? color : kTextDark.withOpacity(0.8),
                size: 26,
              ),
            ),
            if (label != null) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                  color: isSelected ? color : kTextDark.withOpacity(0.8),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPostMenu(SocialPost post, bool isOwner) {
    return PopupMenuButton<String>(
      icon: Icon(Icons.more_horiz_rounded, color: kTextGrey.withOpacity(0.5), size: 26),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 12,
      shadowColor: Colors.black.withOpacity(0.1),
      offset: const Offset(0, 45),
      onSelected: (value) {
        if (value == 'delete') _deletePost(post);
        if (value == 'report') _reportPost(post);
        if (value == 'block') _blockUser(post);
        if (value == 'share') _sharePost(post);
      },
      itemBuilder: (context) => [
        if (isOwner)
          PopupMenuItem(
            value: 'delete',
            child: Row(children: [
              Icon(Icons.delete_outline_rounded, color: Colors.red.shade400, size: 22),
              const SizedBox(width: 14),
              Text(_t('Fshi Postimin', 'Delete Post'), style: TextStyle(color: Colors.red, fontWeight: FontWeight.w700))
            ]),
          ),
        PopupMenuItem(
          value: 'report',
          child: Row(children: [
            Icon(Icons.flag_outlined, size: 22, color: kTextDark),
            const SizedBox(width: 14),
            Text(_t('Raporto', 'Report'), style: TextStyle(fontWeight: FontWeight.w700, color: kTextDark))
          ]),
        ),
        if (!isOwner)
          PopupMenuItem(
            value: 'block',
            child: Row(children: [
              Icon(Icons.block_outlined, size: 22, color: Colors.redAccent),
              const SizedBox(width: 14),
              Text(_t('Blloko Përdoruesin', 'Block User'), style: TextStyle(fontWeight: FontWeight.w700, color: Colors.redAccent))
            ]),
          ),
        PopupMenuItem(
          value: 'share',
          child: Row(children: [
            Icon(Icons.ios_share_rounded, size: 22, color: kTextDark),
            const SizedBox(width: 14),
            Text(_t('Shpërndaj', 'Share'), style: TextStyle(fontWeight: FontWeight.w700, color: kTextDark))
          ]),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(36),
              decoration: BoxDecoration(
                color: kWhite,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: kPrimary.withOpacity(0.12),
                    blurRadius: 32,
                    offset: const Offset(0, 12)
                  )
                ],
              ),
              child: const Icon(Icons.auto_stories_rounded, size: 80, color: kPrimary),
            ),
            const SizedBox(height: 36),
            const Text(
              'Asnjë moment ende',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 24, color: kTextDark, letterSpacing: -0.5),
            ),
            const SizedBox(height: 12),
            Text(
              _t('Bëhu e para që ndan një moment të veçantë me komunitetin tonë të ngrohtë.', 'Be the first to share a special moment with our community.'),
              textAlign: TextAlign.center,
              style: TextStyle(color: kTextGrey, fontSize: 17, fontWeight: FontWeight.w500, height: 1.5),
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              height: 64,
              child: ElevatedButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreatePostScreen())),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimary,
                  foregroundColor: kWhite,
                  elevation: 10,
                  shadowColor: kPrimary.withOpacity(0.4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                ),
                child: Text(_t('KRIJO POSTIMIN E PARË', 'CREATE THE FIRST POST'), style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _deletePost(SocialPost post) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
        title: Text(_t('Fshi Postimin?', 'Delete Post?'), style: TextStyle(fontWeight: FontWeight.w900, fontSize: 22)),
        content: Text(_t('A jeni të sigurt që dëshironi ta fshini këtë moment përgjithmonë?', 'Are you sure you want to permanently delete this moment?')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(_t('ANULO', 'CANCEL'), style: TextStyle(color: kTextGrey, fontWeight: FontWeight.w800))),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(_t('FSHI', 'DELETE'), style: TextStyle(color: Colors.red, fontWeight: FontWeight.w900))),
        ],
      ),
    );

    if (confirm == true) {
      await _socialService.deletePost(post.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_t('Postimi u fshi me sukses.', 'Post deleted successfully.'), style: TextStyle(fontWeight: FontWeight.w700)),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            backgroundColor: kTextDark,
          ),
        );
      }
    }
  }

  void _reportPost(SocialPost post) async {
    final TextEditingController reasonController = TextEditingController();
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
        title: Text(_t('Raporto Postimin', 'Report Post'), style: TextStyle(fontWeight: FontWeight.w900, fontSize: 22)),
        content: TextField(
          controller: reasonController,
          style: const TextStyle(fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            hintText: _t('Pse po e raportoni këtë postim?', 'Why are you reporting this post?'),
            filled: true,
            fillColor: kBackground,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(_t('ANULO', 'CANCEL'), style: TextStyle(color: kTextGrey, fontWeight: FontWeight.w800))),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(_t('RAPORTO', 'REPORT'), style: TextStyle(color: kPrimary, fontWeight: FontWeight.w900))),
        ],
      ),
    );

    if (confirm == true && reasonController.text.trim().isNotEmpty) {
      await _socialService.reportPost(post, reasonController.text.trim());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_t('Postimi u raportua. Faleminderit.', 'Post reported. Thank you.'), style: TextStyle(fontWeight: FontWeight.w700)),
            behavior: SnackBarBehavior.floating,
            backgroundColor: kPrimary,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        );
      }
    }
  }

  void _blockUser(SocialPost post) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
        title: Text(_t('Blloko Përdoruesin?', 'Block User?'), style: TextStyle(fontWeight: FontWeight.w900, fontSize: 22)),
        content: Text(_t('Nuk do të shihni më postimet e @${post.userName}. Kjo mund të anulohet te rregullimet.', 'You will no longer see posts from @${post.userName}. You can undo this in settings.')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(_t('ANULO', 'CANCEL'), style: TextStyle(color: kTextGrey, fontWeight: FontWeight.w800))),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(_t('BLLOKO', 'BLOCK'), style: TextStyle(color: Colors.red, fontWeight: FontWeight.w900))),
        ],
      ),
    );

    if (confirm == true) {
      await _socialService.blockUser(post.userId, post.userName);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_t('Përdoruesi @${post.userName} u bllokua.', 'User @${post.userName} was blocked.'), style: const TextStyle(fontWeight: FontWeight.w700)),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.redAccent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  void _sharePost(SocialPost post) {
    String text = "${post.userName}: ${post.caption}";
    if (post.imageUrl != null) {
      text += "\n\n${post.imageUrl}";
    }
    Share.share(text);
  }

  void _showCommentsSheet(SocialPost post) {
    final TextEditingController commentController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: kWhite,
          borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
        ),
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          height: MediaQuery.of(context).size.height * 0.8,
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(
            children: [
              Container(width: 45, height: 6, decoration: BoxDecoration(color: Colors.black.withOpacity(0.06), borderRadius: BorderRadius.circular(100))),
              const SizedBox(height: 28),
              Text(_t('Komentet', 'Comments'), style: TextStyle(fontWeight: FontWeight.w900, fontSize: 24, color: kTextDark, letterSpacing: -0.8)),
              const SizedBox(height: 20),
              Expanded(
                child: StreamBuilder<List<SocialComment>>(
                  stream: _socialService.getComments(post.id),
                  builder: (context, snapshot) {
                    final comments = snapshot.data ?? [];
                    if (comments.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(28),
                              decoration: BoxDecoration(color: kBackground, shape: BoxShape.circle),
                              child: Icon(Icons.chat_bubble_outline_rounded, size: 56, color: kTextGrey.withOpacity(0.2)),
                            ),
                            const SizedBox(height: 20),
                            Text(_t("Asnjë koment ende.", "No comments yet."), style: TextStyle(color: kTextGrey.withOpacity(0.6), fontWeight: FontWeight.w700, fontSize: 17, letterSpacing: -0.3)),
                          ],
                        ),
                      );
                    }
                    return ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      itemCount: comments.length,
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      itemBuilder: (context, index) {
                        final c = comments[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 28),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  Navigator.pop(context);
                                  Navigator.push(context, MaterialPageRoute(builder: (_) => SocialProfileScreen(uid: c.userId)));
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: kPrimary.withOpacity(0.15), width: 1.5)),
                                  child: CircleAvatar(
                                    radius: 22,
                                    backgroundColor: kBackground,
                                    backgroundImage: c.userPhotoUrl != null ? CachedNetworkImageProvider(c.userPhotoUrl!) : null,
                                    child: c.userPhotoUrl == null ? const Icon(Icons.person, size: 22, color: kPrimary) : null,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                                      decoration: BoxDecoration(
                                        color: kBackground,
                                        borderRadius: const BorderRadius.only(
                                          topRight: Radius.circular(24),
                                          bottomLeft: Radius.circular(24),
                                          bottomRight: Radius.circular(24),
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(c.userName, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: kPrimary, letterSpacing: -0.3)),
                                          const SizedBox(height: 6),
                                          Text(c.text, style: const TextStyle(fontSize: 16, height: 1.5, color: kTextDark, fontWeight: FontWeight.w500)),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Padding(
                                      padding: const EdgeInsets.only(left: 6),
                                      child: Text(
                                        DateFormat('dd MMM, HH:mm', _english ? 'en' : 'sq').format(c.createdAt),
                                        style: TextStyle(fontSize: 11, color: kTextGrey.withOpacity(0.6), fontWeight: FontWeight.w800),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                decoration: BoxDecoration(
                  color: kWhite,
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 24, offset: const Offset(0, -8))],
                ),
                child: SafeArea(
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 22),
                          decoration: BoxDecoration(
                            color: kBackground,
                            borderRadius: BorderRadius.circular(32),
                            border: Border.all(color: Colors.black.withOpacity(0.03), width: 1),
                          ),
                          child: TextField(
                            controller: commentController,
                            style: const TextStyle(fontWeight: FontWeight.w700, color: kTextDark, fontSize: 16),
                            decoration: InputDecoration(
                              hintText: _t('Shto një koment të ëmbël...', 'Add a sweet comment...'),
                              border: InputBorder.none,
                              hintStyle: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.grey),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      GestureDetector(
                        onTap: () async {
                          if (commentController.text.trim().isNotEmpty) {
                            await _socialService.addComment(post.id, commentController.text.trim());
                            commentController.clear();
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: const BoxDecoration(
                            color: kPrimary,
                            shape: BoxShape.circle,
                            boxShadow: [BoxShadow(color: kPrimary, blurRadius: 10, offset: Offset(0, 4), spreadRadius: -2)],
                          ),
                          child: const Icon(Icons.send_rounded, color: kWhite, size: 22),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
