import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/models/social_models.dart';
import 'package:shtatzania_ime_new/services/social_service.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/widgets/premium_widgets.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'create_post_screen.dart';
import 'social_profile_screen.dart';

class SocialFeedScreen extends StatefulWidget {
  const SocialFeedScreen({super.key});

  @override
  State<SocialFeedScreen> createState() => _SocialFeedScreenState();
}

class _SocialFeedScreenState extends State<SocialFeedScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final SocialService _socialService = SocialService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: BabyTheme.theme,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('Moments', style: TextStyle(letterSpacing: -1, fontWeight: FontWeight.w900, fontSize: 24)),
          centerTitle: false,
          actions: [
            IconButton(
              icon: const Icon(Icons.add_box_outlined, size: 28),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreatePostScreen())),
            ),
            IconButton(
              icon: const Icon(Icons.favorite_border_rounded, size: 28),
              onPressed: () {}, // Notifications/Activity center
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: BabyTheme.primary,
            indicatorWeight: 3,
            labelColor: BabyTheme.primary,
            unselectedLabelColor: Colors.grey,
            labelStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
            tabs: const [
              Tab(text: 'PËR TY'),
              Tab(text: 'TRENDING'),
            ],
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
    return StreamBuilder<List<SocialPost>>(
      stream: isTrending ? _socialService.getTrendingPosts() : _socialService.getFeedPosts(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final posts = snapshot.data ?? [];

        if (posts.isEmpty) {
          return _buildEmptyState();
        }

        return ListView.builder(
          physics: const BouncingScrollPhysics(),
          itemCount: posts.length,
          itemBuilder: (context, index) {
            final post = posts[index];
            Widget postWidget = _buildPostCard(post);
            
            if (index > 0 && index % 5 == 0) {
              return Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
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
  }

  Widget _buildPostCard(SocialPost post) {
    final bool isLiked = post.likedBy.contains(_socialService.currentUserId);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SocialProfileScreen(uid: post.userId))),
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: BabyTheme.primary.withOpacity(0.1),
                    backgroundImage: post.userPhotoUrl != null ? CachedNetworkImageProvider(post.userPhotoUrl!) : null,
                    child: post.userPhotoUrl == null ? const Icon(Icons.person, size: 20) : null,
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SocialProfileScreen(uid: post.userId))),
                  child: Text(post.userName, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                ),
                const Spacer(),
                const Icon(Icons.more_vert_rounded, color: Colors.grey, size: 20),
              ],
            ),
          ),
          if (post.imageUrl != null)
            CachedNetworkImage(
              imageUrl: post.imageUrl!,
              width: double.infinity,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(height: 350, color: Colors.grey.shade50),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded, 
                    color: isLiked ? Colors.redAccent : Colors.black87, size: 28),
                  onPressed: () => _socialService.toggleLike(post.id, post.likedBy),
                ),
                IconButton(
                  icon: const Icon(Icons.chat_bubble_outline_rounded, size: 26),
                  onPressed: () => _showCommentsSheet(post),
                ),
                IconButton(
                  icon: const Icon(Icons.send_rounded, size: 26),
                  onPressed: () {},
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.bookmark_border_rounded, size: 28),
                  onPressed: () {},
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (post.likesCount > 0)
                  Text('${post.likesCount} pëlqime', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
                const SizedBox(height: 6),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(color: Colors.black87, fontSize: 14, height: 1.3),
                    children: [
                      TextSpan(text: '${post.userName} ', style: const TextStyle(fontWeight: FontWeight.w900)),
                      TextSpan(text: post.caption),
                    ],
                  ),
                ),
                if (post.commentsCount > 0)
                  GestureDetector(
                    onTap: () => _showCommentsSheet(post),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text('Shiko të gjitha ${post.commentsCount} komentet', 
                        style: const TextStyle(color: Colors.grey, fontSize: 14, fontWeight: FontWeight.w500)),
                    ),
                  ),
                const SizedBox(height: 2),
                Text(
                  DateFormat('dd MMMM', 'sq').format(post.createdAt).toUpperCase(),
                  style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.5),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
          Divider(height: 1, color: Colors.grey.shade100),
        ],
      ),
    );
  }

  void _showCommentsSheet(SocialPost post) {
    final TextEditingController commentController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => GlassCard(
        borderRadius: 32,
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          height: MediaQuery.of(context).size.height * 0.75,
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            children: [
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 20),
              const Text('Komentet', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
              const SizedBox(height: 16),
              Expanded(
                child: StreamBuilder<List<SocialComment>>(
                  stream: _socialService.getComments(post.id),
                  builder: (context, snapshot) {
                    final comments = snapshot.data ?? [];
                    if (comments.isEmpty) return const Center(child: Text("Nuk ka komente ende. Bëhu i pari!"));
                    return ListView.builder(
                      itemCount: comments.length,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemBuilder: (context, index) {
                        final c = comments[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 16,
                                backgroundImage: c.userPhotoUrl != null ? NetworkImage(c.userPhotoUrl!) : null,
                                child: c.userPhotoUrl == null ? const Icon(Icons.person, size: 18) : null,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    RichText(
                                      text: TextSpan(
                                        style: const TextStyle(color: Colors.black87, fontSize: 13, height: 1.4),
                                        children: [
                                          TextSpan(text: '${c.userName} ', style: const TextStyle(fontWeight: FontWeight.w900)),
                                          TextSpan(text: c.text),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(DateFormat('HH:mm').format(c.createdAt), style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold)),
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
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: Colors.grey.shade100)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: commentController,
                        decoration: InputDecoration(
                          hintText: 'Shto një koment...',
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.arrow_circle_up_rounded, color: BabyTheme.primary, size: 36),
                      onPressed: () {
                        if (commentController.text.isNotEmpty) {
                          _socialService.addComment(post.id, commentController.text);
                          commentController.clear();
                        }
                      },
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.photo_library_outlined, size: 80, color: Colors.grey.withOpacity(0.1)),
          const SizedBox(height: 16),
          const Text('Nuk ka postime ende', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 16)),
        ],
      ),
    );
  }
}
