import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/screens/forum/create_post_screen.dart';
import 'package:shtatzania_ime_new/screens/forum/comments_screen.dart';
import 'package:intl/intl.dart';

class ForumPost {
  final String id;
  final String userId;
  final String userName;
  final String? userPhotoUrl;
  final String title;
  final String content;
  final String category;
  final int likes;
  final int commentCount;
  final DateTime createdAt;

  ForumPost({
    required this.id,
    required this.userId,
    required this.userName,
    this.userPhotoUrl,
    required this.title,
    required this.content,
    required this.category,
    this.likes = 0,
    this.commentCount = 0,
    required this.createdAt,
  });

  factory ForumPost.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    
    // Robust date parsing to handle missing fields, nulls, or different types
    DateTime date;
    dynamic rawCreatedAt = data['createdAt'];
    if (rawCreatedAt is Timestamp) {
      date = rawCreatedAt.toDate();
    } else if (rawCreatedAt is String) {
      date = DateTime.tryParse(rawCreatedAt) ?? DateTime.now();
    } else if (rawCreatedAt is int) {
      date = DateTime.fromMillisecondsSinceEpoch(rawCreatedAt);
    } else {
      // For existing posts without createdAt, we use a fallback to avoid crash
      // but Firestore ordering will put these at the end if they are null.
      date = DateTime.now();
    }

    return ForumPost(
      id: doc.id,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? 'Mami',
      userPhotoUrl: data['userPhotoUrl'],
      title: data['title'] ?? '',
      content: data['content'] ?? '',
      category: data['category'] ?? 'Të gjitha',
      likes: data['likes'] ?? 0,
      commentCount: data['commentCount'] ?? 0,
      createdAt: date,
    );
  }
}

class ForumScreen extends StatefulWidget {
  const ForumScreen({super.key});

  @override
  State<ForumScreen> createState() => _ForumScreenState();
}

class _ForumScreenState extends State<ForumScreen> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final ScrollController _scrollController = ScrollController();
  String _selectedCategory = 'Të gjitha';
  final List<String> _blockedUsers = []; 
  int _lastPostCount = 0;
  bool _isInitialLoad = true;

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
  void dispose() {
    _scrollController.dispose();
    super.dispose();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CreatePostScreen()),
        ),
        backgroundColor: AppTheme.primaryColor,
        child: const Icon(Icons.add_comment_rounded, color: Colors.white),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {});
        },
        color: AppTheme.primaryColor,
        child: CustomScrollView(
          controller: _scrollController,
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
                titlePadding: const EdgeInsets.only(left: 24, bottom: 16, right: 24),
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
                  .orderBy('createdAt', descending: true) // MODIFIED: Always newest first
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  debugPrint('Forum Stream Error: ${snapshot.error}');
                  return const SliverFillRemaining(
                    child: Center(child: Text('Ndodhi një gabim gjatë ngarkimit.')),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SliverToBoxAdapter(child: Center(child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: CircularProgressIndicator(),
                  )));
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

                // AUTO-SCROLL: Scroll to top when a NEW post is added (standard behavior)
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
    );
  }

  Widget _buildSafetyNotice() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline, color: Colors.blue),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Ky forum është për mbështetje. Për pyetje mjekësore urgjente, kontaktoni mjekun.',
              style: TextStyle(fontSize: 12, color: Colors.blue),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final isSelected = _selectedCategory == _categories[index];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(_categories[index]),
              selected: isSelected,
              onSelected: (val) {
                setState(() => _selectedCategory = _categories[index]);
              },
              selectedColor: AppTheme.primaryColor,
              labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPostCard(BuildContext context, ForumPost post) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundImage: post.userPhotoUrl != null ? NetworkImage(post.userPhotoUrl!) : null,
                    child: post.userPhotoUrl == null ? const Icon(Icons.person) : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(post.userName, style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text(
                          DateFormat('dd/MM/yyyy HH:mm').format(post.createdAt),
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(post.category, style: const TextStyle(fontSize: 10, color: AppTheme.primaryColor)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(post.content, style: const TextStyle(fontSize: 15)),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.favorite_border, size: 20, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text('${post.likes}', style: const TextStyle(color: Colors.grey)),
                  const SizedBox(width: 16),
                  const Icon(Icons.mode_comment_outlined, size: 20, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text('${post.commentCount}', style: const TextStyle(color: Colors.grey)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(child: Text('Nuk u gjet asnjë postim.'));
  }
}
