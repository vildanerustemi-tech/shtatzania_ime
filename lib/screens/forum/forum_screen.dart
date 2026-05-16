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

  void _showEditPostDialog(ForumPost post) {
    final titleController = TextEditingController(text: post.title);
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
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Titulli'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: contentController,
                maxLines: 5,
                decoration: const InputDecoration(labelText: 'Përmbajtja'),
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
              if (titleController.text.trim().isEmpty || contentController.text.trim().isEmpty) {
                return;
              }
              await _db.collection('forum_posts').doc(post.id).set({
                'title': titleController.text.trim(),
                'content': contentController.text.trim(),
                'updatedAt': FieldValue.serverTimestamp(),
              }, SetOptions(merge: true));
              if (mounted) Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(minimumSize: const Size(80, 40)),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 100.0,
            floating: false,
            pinned: true,
            backgroundColor: AppTheme.backgroundColor,
            surfaceTintColor: AppTheme.backgroundColor,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'Komuniteti',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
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
                .orderBy('createdAt', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const SliverFillRemaining(
                  child: Center(child: Text('Ndodhi një gabim gjatë ngarkimit.')),
                );
              }
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                );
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

              const int adInterval = 5;

              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 100),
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
        elevation: 4,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Posto', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildSafetyNotice() {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      decoration: BoxDecoration(
        color: Colors.amber.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.amber.withOpacity(0.1)),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline_rounded, size: 16, color: Colors.amber),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              "Ju lutemi respektoni rregullat e komunitetit dhe shmangni përmbajtjen fyese ose të rreme.",
              style: TextStyle(fontSize: 11, color: AppTheme.textSecondary, fontWeight: FontWeight.w500),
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
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.forum_outlined, size: 64, color: AppTheme.primaryColor.withOpacity(0.3)),
            ),
            const SizedBox(height: 24),
            Text(
              'Nuk ka postime ende',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 8),
            const Text(
              'Bëhu e para që nis një bisedë me nënat e tjera.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textTertiary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategories() {
    return Container(
      height: 44,
      margin: const EdgeInsets.only(bottom: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        physics: const BouncingScrollPhysics(),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final isSelected = _selectedCategory == cat;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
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
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                fontSize: 13,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: isSelected ? AppTheme.primaryColor : Colors.white,
                  width: 1,
                ),
              ),
              elevation: 0,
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

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: AppTheme.softCardDecoration,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => CommentsScreen(
                    postId: post.id,
                    postTitle: post.title,
                  )
              ),
            );
          },
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    UserAvatar(
                      photoUrl: post.userPhotoUrl,
                      displayName: post.userName,
                      radius: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            post.userName,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppTheme.textPrimary),
                          ),
                          Text(
                            DateFormat('dd/MM HH:mm').format(post.createdAt),
                            style: const TextStyle(color: AppTheme.textTertiary, fontSize: 11, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        post.category,
                        style: const TextStyle(fontSize: 10, color: AppTheme.primaryColor, fontWeight: FontWeight.w800),
                      ),
                    ),
                    PopupMenuButton<String>(
                      padding: EdgeInsets.zero,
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
                        const PopupMenuItem(value: 'edit', child: Text('Ndrysho')),
                        const PopupMenuItem(value: 'delete', child: Text('Fshi', style: TextStyle(color: Colors.red))),
                      ] : [
                        const PopupMenuItem(value: 'report', child: Text('Raporto Përmbajtjen')),
                        const PopupMenuItem(value: 'block', child: Text('Blloko Përdoruesin', style: TextStyle(color: Colors.red))),
                      ],
                      icon: const Icon(Icons.more_horiz_rounded, size: 20, color: AppTheme.textTertiary),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  post.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  post.content,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5),
                ),
                if (post.updatedAt != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6.0),
                    child: Text(
                      '(e përditësuar)',
                      style: TextStyle(fontSize: 10, color: AppTheme.textTertiary, fontStyle: FontStyle.italic),
                    ),
                  ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    _buildPostAction(Icons.favorite_outline_rounded, post.likes.toString(), AppTheme.primaryColor),
                    const SizedBox(width: 24),
                    _buildPostAction(Icons.chat_bubble_outline_rounded, post.commentCount.toString(), AppTheme.textSecondary),
                    const Spacer(),
                    const Text(
                      'Shiko bisedën',
                      style: TextStyle(color: AppTheme.primaryColor, fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_forward_rounded, size: 14, color: AppTheme.primaryColor),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPostAction(IconData icon, String count, Color color) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color.withOpacity(0.7)),
        const SizedBox(width: 6),
        Text(
          count, 
          style: const TextStyle(
            color: AppTheme.textPrimary, 
            fontSize: 13, 
            fontWeight: FontWeight.w600
          ),
        ),
      ],
    );
  }
}
