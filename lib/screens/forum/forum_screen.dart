import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/screens/forum/create_post_screen.dart';
import 'package:shtatzania_ime_new/screens/forum/comments_screen.dart';
import 'package:shtatzania_ime_new/services/forum_safety_service.dart';
import 'package:shtatzania_ime_new/models/forum_post.dart';
import 'package:intl/intl.dart';

class ForumScreen extends StatefulWidget {
  const ForumScreen({super.key});

  @override
  State<ForumScreen> createState() => _ForumScreenState();
}

class _ForumScreenState extends State<ForumScreen> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final ScrollController _scrollController = ScrollController();
  final ForumSafetyService _safetyService = ForumSafetyService();
  String _selectedCategory = 'Të gjitha';
  final List<String> _blockedUsers = []; 
  int _lastPostCount = 0;
  bool _isInitialLoad = true;

  // Premium Design System Colors
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF2D3142);
  static const kTextGrey = Color(0xFF6B7280);
  static const kCardRadius = 32.0;

  final List<String> _categories = [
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
    try {
      await _db.collection('forum_posts').doc(postId).delete();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Postimi u fshi.')),
        );
      }
    } catch (e) {
      debugPrint('Error deleting post: $e');
    }
  }

  void _reportPost(ForumPost post) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
        title: const Text('Raporto Postimin', style: TextStyle(fontWeight: FontWeight.w900)),
        content: const Text('A jeni të sigurt që dëshironi të raportoni këtë postim?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Anulo', style: TextStyle(color: kTextGrey))),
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
                  const SnackBar(content: Text('Postimi u raportua.')),
                );
              }
            },
            child: const Text('Raporto', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _blockUser(String userId, String userName) async {
    await _safetyService.blockUser(blockedUserId: userId, blockedUserName: userName);
    _loadBlockedUsers();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Përdoruesi $userName u bllokua.')),
      );
    }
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
        floatingActionButton: _buildFAB(),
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
              _buildAppBar(),
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    const BannerAdWidget(),
                    _buildSafetyNotice(),
                    _buildCategories(),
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
                    return const SliverFillRemaining(
                      child: Center(child: Text('Ndodhi një gabim gjatë ngarkimit.')),
                    );
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return SliverToBoxAdapter(child: _buildShimmerLoading());
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return SliverFillRemaining(child: _buildEmptyState());
                  }

                  var posts = snapshot.data!.docs
                      .map((doc) => ForumPost.fromFirestore(doc))
                      .where((post) => !_blockedUsers.contains(post.userId))
                      .toList();

                  if (_selectedCategory != 'Të gjitha') {
                    posts = posts.where((p) => p.category == _selectedCategory).toList();
                  }

                  if (posts.isEmpty) return SliverFillRemaining(child: _buildEmptyState());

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

                          return _buildPostCard(context, posts[postIndex], postIndex);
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

  Widget _buildFAB() {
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
      label: const Text(
        'DISKUTO',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
          fontSize: 14,
        ),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 140.0,
      floating: true,
      pinned: true,
      backgroundColor: kBackground,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        title: const Text(
          'Komuniteti',
          style: TextStyle(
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

  Widget _buildSafetyNotice() {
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
          const Expanded(
            child: Text(
              'Ky forum është për mbështetje. Për pyetje mjekësore urgjente, kontaktoni mjekun tuaj.',
              style: TextStyle(fontSize: 13, color: Color(0xFF1976D2), fontWeight: FontWeight.w700, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    return Container(
      height: 68,
      padding: const EdgeInsets.only(top: 10),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final isSelected = _selectedCategory == _categories[index];
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ChoiceChip(
              label: Text(_categories[index]),
              selected: isSelected,
              onSelected: (val) {
                if (val) setState(() => _selectedCategory = _categories[index]);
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

  Widget _buildPostCard(BuildContext context, ForumPost post, int index) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    final bool isLiked = post.likedBy.contains(currentUserId);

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
                              DateFormat('dd MMM, HH:mm', 'sq').format(post.createdAt),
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
                          post.category.toUpperCase(),
                          style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: kPrimary, letterSpacing: 0.8),
                        ),
                      ),
                      _buildPostMenu(post, currentUserId),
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
                    post.content,
                    style: TextStyle(fontSize: 15, color: kTextDark.withOpacity(0.9), height: 1.6, fontWeight: FontWeight.w500),
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 24),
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
                      Text(
                        'Bashkohu bisedës',
                        style: TextStyle(color: kPrimary, fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 0.2),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: kPrimary),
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

  Widget _buildPostMenu(ForumPost post, String? currentUserId) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert_rounded, color: kTextGrey, size: 22),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 10,
      shadowColor: Colors.black26,
      itemBuilder: (context) => [
        if (currentUserId == post.userId)
          const PopupMenuItem(
            value: 'delete',
            child: Row(
              children: [
                Icon(Icons.delete_outline_rounded, color: Colors.red, size: 20),
                SizedBox(width: 12),
                Text('Fshi postimin', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        const PopupMenuItem(
          value: 'block',
          child: Row(
            children: [
              Icon(Icons.block_outlined, size: 20, color: kTextDark),
              SizedBox(width: 12),
              Text('Blloko përdoruesin', style: TextStyle(fontWeight: FontWeight.w700)),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'report',
          child: Row(
            children: [
              Icon(Icons.flag_outlined, size: 20, color: kTextDark),
              SizedBox(width: 12),
              Text('Raporto', style: TextStyle(fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ],
      onSelected: (value) {
        if (value == 'delete') _deletePost(post.id);
        if (value == 'block') _blockUser(post.userId, post.userName);
        if (value == 'report') _reportPost(post);
      },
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
            const Text(
              'Komuniteti po pret',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.6),
            ),
            const SizedBox(height: 14),
            Text(
              'Bëhu e para që nis një bisedë në komunitetin tonë të ngrohtë dhe mbështetës.',
              textAlign: TextAlign.center,
              style: TextStyle(color: kTextGrey, fontSize: 16, height: 1.5, fontWeight: FontWeight.w500),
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
