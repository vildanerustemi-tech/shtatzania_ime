import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/models/forum_post.dart';
import 'package:shtatzania_ime_new/screens/forum/comments_screen.dart';
import 'package:shtatzania_ime_new/screens/forum/create_post_screen.dart';
import 'package:shtatzania_ime_new/services/auth_service.dart';
import 'package:shtatzania_ime_new/services/forum_safety_service.dart';
import 'package:shtatzania_ime_new/widgets/forum_safety_widgets.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/widgets/user_avatar.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';

class ForumScreen extends StatefulWidget {
  const ForumScreen({super.key});

  @override
  State<ForumScreen> createState() => _ForumScreenState();
}

class _ForumScreenState extends State<ForumScreen> {
  final _db = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();
  final ForumSafetyService _safetyService = ForumSafetyService();
  
  String _selectedCategory = 'Të gjitha';
  List<String> _blockedUsers = [];
  final Set<String> _processingLikes = {};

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
    _checkConsent();
    _loadBlockedUsers();
  }

  Future<void> _checkConsent() async {
    final accepted = await _safetyService.hasAcceptedConsent();
    if (!accepted && mounted) {
      _showConsentPopup();
    }
  }

  void _loadBlockedUsers() async {
    final blocked = await _safetyService.getBlockedUsers();
    if (mounted) {
      setState(() => _blockedUsers = blocked);
    }
  }

  void _showConsentPopup() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (context) => ForumConsentPopup(
        onAccept: () async {
          await _safetyService.acceptConsent();
          if (mounted) Navigator.pop(context);
        },
        onDecline: () {
          Navigator.pop(context);
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
      ),
    );
  }

  void _showReportDialog(String postId, String reportedUserId) {
    showDialog(
      context: context,
      builder: (context) => ReportContentDialog(
        onReport: (reason) async {
          await _safetyService.reportContent(
            contentId: postId,
            contentType: 'post',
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

  void _toggleLike(ForumPost post, bool isCurrentlyLiked) async {
    final user = _authService.currentUser;
    if (user == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ju lutem hyni në llogari për të pëlqyer')),
        );
      }
      return;
    }

    if (_processingLikes.contains(post.id)) return;

    setState(() {
      _processingLikes.add(post.id);
    });

    try {
      final postRef = _db.collection('forum_posts').doc(post.id);
      final likeRef = postRef.collection('likes').doc(user.uid);

      final batch = _db.batch();

      if (isCurrentlyLiked) {
        batch.delete(likeRef);
        batch.update(postRef, {'likes': FieldValue.increment(-1)});
      } else {
        batch.set(likeRef, {
          'userId': user.uid, 
          'timestamp': FieldValue.serverTimestamp()
        });
        batch.update(postRef, {'likes': FieldValue.increment(1)});
      }

      await batch.commit();
    } catch (e) {
      debugPrint("Error toggling like: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ndodhi një gabim: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _processingLikes.remove(post.id);
        });
      }
    }
  }

  void _showEditPostDialog(ForumPost post) {
    final contentController = TextEditingController(text: post.content);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Ndrysho Postimin'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: contentController,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Përmbajtja',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Anulo', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              if (contentController.text.trim().isEmpty) {
                return;
              }
              await _db.collection('forum_posts').doc(post.id).update({
                'content': contentController.text.trim(),
                'updatedAt': FieldValue.serverTimestamp(),
              });
              if (mounted) Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Ruaj'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(String postId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('A je i sigurt?'),
        content: const Text('A dëshiron ta fshish këtë postim? Ky veprim nuk mund të kthehet.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Anulo', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () async {
              await _db.collection('forum_posts').doc(postId).delete();
              final comments = await _db.collection('forum_comments').where('postId', isEqualTo: postId).get();
              for (var doc in comments.docs) {
                await doc.reference.delete();
              }
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Fshi', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _navigateToComments(ForumPost post) {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => CommentsScreen(
            postId: post.id,
            postTitle: post.title,
          )
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: RefreshIndicator(
        onRefresh: () async {
          _loadBlockedUsers();
          await Future.delayed(const Duration(seconds: 1));
        },
        color: AppTheme.primaryColor,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverAppBar(
              expandedHeight: 120.0,
              floating: true,
              pinned: true,
              backgroundColor: AppTheme.backgroundColor,
              surfaceTintColor: AppTheme.backgroundColor,
              elevation: 0,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  'Komuniteti',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: AppTheme.textPrimary,
                    fontSize: 22,
                  ),
                ),
                centerTitle: false,
                titlePadding: const EdgeInsets.only(left: 24, bottom: 16),
              ),
            ),
            SliverToBoxAdapter(
              child: Column(
                children: [
                  const BannerAdWidget(),
                  _buildSafetyNotice(),
                  _buildCategories(),
                ],
              ),
            ),
            StreamBuilder<QuerySnapshot>(
              stream: _db
                  .collection('forum_posts')
                  .orderBy('createdAt', descending: false)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const SliverFillRemaining(
                    child: Center(child: Text('Ndodhi një gabim gjatë ngarkimit.')),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return _buildSkeletonLoader();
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

                const int adInterval = 6;

                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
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

                        return _buildPostCard(context, posts[postIndex]);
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (_authService.currentUser == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Ju lutem hyni në llogari për të postuar')),
            );
            return;
          }
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreatePostScreen()),
          );
        },
        backgroundColor: AppTheme.primaryColor,
        elevation: 6,
        icon: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
        label: const Text('Nis një bisedë', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  Widget _buildSkeletonLoader() {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) => Container(
            margin: const EdgeInsets.only(bottom: 20),
            height: 180,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.6),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      CircleAvatar(radius: 20, backgroundColor: Colors.grey[200]),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(width: 100, height: 12, decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(4))),
                          const SizedBox(height: 6),
                          Container(width: 60, height: 8, decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(4))),
                        ],
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(width: double.infinity, height: 16, decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(4))),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(width: 200, height: 12, decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(4))),
                ),
              ],
            ),
          ),
          childCount: 4,
        ),
      ),
    );
  }

  Widget _buildSafetyNotice() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9E6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.amber.withOpacity(0.2)),
      ),
      child: const Row(
        children: [
          Icon(Icons.security_rounded, size: 18, color: Colors.amber),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              "Siguria juaj: Mos ndani të dhëna personale. Raportoni çdo përmbajtje të papërshtatshme.",
              style: TextStyle(fontSize: 12, color: Color(0xFF7A5C00), fontWeight: FontWeight.w600, height: 1.4),
            ),
          ),
        ],
      ),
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
                color: AppTheme.primaryColor.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.forum_outlined, size: 72, color: AppTheme.primaryColor.withOpacity(0.4)),
            ),
            const SizedBox(height: 32),
            Text(
              'Nuk ka diskutime ende',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppTheme.textPrimary, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            const Text(
              'Ji ti e para që frymëzon nënat e tjera duke nisur një bisedë rreth rrugëtimit tënd.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 15, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategories() {
    return Container(
      height: 48,
      margin: const EdgeInsets.only(bottom: 24),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        physics: const BouncingScrollPhysics(),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final isSelected = _selectedCategory == cat;
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ChoiceChip(
              label: Text(cat),
              selected: isSelected,
              onSelected: (bool selected) {
                setState(() => _selectedCategory = cat);
              },
              backgroundColor: Colors.white,
              selectedColor: AppTheme.primaryColor,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppTheme.textSecondary,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                fontSize: 14,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: BorderSide(
                  color: isSelected ? AppTheme.primaryColor : Colors.transparent,
                  width: 1.5,
                ),
              ),
              elevation: isSelected ? 4 : 0,
              shadowColor: AppTheme.primaryColor.withOpacity(0.3),
              pressElevation: 0,
              showCheckmark: false,
            ),
          );
        },
      ),
    );
  }

  Widget _buildPostCard(BuildContext context, ForumPost post) {
    final bool isOwner = _authService.currentUser?.uid == post.userId;
    final currentUserId = _authService.currentUser?.uid;

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: AppTheme.softCardDecoration.copyWith(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header and Content Area - Clickable for navigation
          InkWell(
            onTap: () => _navigateToComments(post),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2), width: 2),
                        ),
                        child: UserAvatar(
                          photoUrl: post.userPhotoUrl,
                          displayName: post.userName,
                          radius: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              post.userName,
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppTheme.textPrimary, letterSpacing: -0.2),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Icon(Icons.access_time_rounded, size: 12, color: AppTheme.textTertiary),
                                const SizedBox(width: 4),
                                Text(
                                  DateFormat('dd MMM, HH:mm').format(post.createdAt),
                                  style: const TextStyle(color: AppTheme.textTertiary, fontSize: 11, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          post.category,
                          style: const TextStyle(fontSize: 10, color: AppTheme.primaryColor, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                        ),
                      ),
                      const SizedBox(width: 4),
                      _buildMoreOptions(post, isOwner),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    post.content,
                    maxLines: 5,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      height: 1.6,
                      fontSize: 15,
                      color: AppTheme.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (post.updatedAt != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        'Përditësuar kohët e fundit',
                        style: TextStyle(fontSize: 10, color: AppTheme.textTertiary, fontStyle: FontStyle.italic, fontWeight: FontWeight.w600),
                      ),
                    ),
                ],
              ),
            ),
          ),
          
          // Action Area - Separated from the card's main tap area
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
            child: Row(
              children: [
                if (currentUserId != null)
                  StreamBuilder<DocumentSnapshot>(
                    stream: _db.collection('forum_posts').doc(post.id).collection('likes').doc(currentUserId).snapshots(),
                    builder: (context, snapshot) {
                      final bool isLiked = snapshot.hasData && snapshot.data!.exists;
                      return StreamBuilder<DocumentSnapshot>(
                        stream: _db.collection('forum_posts').doc(post.id).snapshots(),
                        builder: (context, postSnapshot) {
                          int likesCount = post.likes;
                          if (postSnapshot.hasData && postSnapshot.data != null && postSnapshot.data!.exists) {
                            final data = postSnapshot.data!.data() as Map<String, dynamic>?;
                            likesCount = data?['likes'] ?? 0;
                          }
                          return _buildPostAction(
                            isLiked ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
                            likesCount.toString(),
                            isLiked ? Colors.redAccent : AppTheme.textSecondary,
                            onTap: () => _toggleLike(post, isLiked),
                            isActive: isLiked,
                          );
                        }
                      );
                    }
                  )
                else
                  _buildPostAction(
                    Icons.favorite_outline_rounded, 
                    post.likes.toString(), 
                    AppTheme.textSecondary,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Ju lutem hyni në llogari për të pëlqyer')),
                      );
                    },
                  ),
                
                const SizedBox(width: 12),
                _buildPostAction(
                  Icons.chat_bubble_outline_rounded,
                  post.commentCount.toString(),
                  AppTheme.textSecondary,
                  onTap: () => _navigateToComments(post),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => _navigateToComments(post),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: const Row(
                    children: [
                      Text(
                        'Shiko Diskutimin',
                        style: TextStyle(color: AppTheme.primaryColor, fontSize: 13, fontWeight: FontWeight.w800),
                      ),
                      SizedBox(width: 6),
                      Icon(Icons.arrow_forward_ios_rounded, size: 12, color: AppTheme.primaryColor),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoreOptions(ForumPost post, bool isOwner) {
    return PopupMenuButton<String>(
      padding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      onSelected: (value) {
        if (value == 'edit') {
          _showEditPostDialog(post);
        } else if (value == 'delete') {
          _showDeleteConfirmation(post.id);
        } else if (value == 'report') {
          _showReportDialog(post.id, post.userId);
        } else if (value == 'block') {
          _blockUser(post.userId, post.userName);
        }
      },
      itemBuilder: (context) => isOwner ? [
        const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit_outlined, size: 18), SizedBox(width: 10), Text('Ndrysho')])),
        const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete_outline_rounded, size: 18, color: Colors.red), SizedBox(width: 10), Text('Fshi', style: TextStyle(color: Colors.red))])),
      ] : [
        const PopupMenuItem(value: 'report', child: Row(children: [Icon(Icons.flag_outlined, size: 18), SizedBox(width: 10), Text('Raporto')])),
        const PopupMenuItem(value: 'block', child: Row(children: [Icon(Icons.block_flipped, size: 18, color: Colors.red), SizedBox(width: 10), Text('Blloko', style: TextStyle(color: Colors.red))])),
      ],
      icon: const Icon(Icons.more_horiz_rounded, size: 24, color: AppTheme.textTertiary),
    );
  }

  Widget _buildPostAction(IconData icon, String count, Color color, {VoidCallback? onTap, bool isActive = false}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isActive ? color.withOpacity(0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 8),
              Text(
                count, 
                style: TextStyle(
                  color: isActive ? color : AppTheme.textPrimary, 
                  fontSize: 14, 
                  fontWeight: FontWeight.w800
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
