import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:shtatzania_ime_new/models/social_models.dart';
import 'package:shtatzania_ime_new/services/social_service.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/widgets/premium_widgets.dart';

class TikTokFeedScreen extends StatefulWidget {
  const TikTokFeedScreen({super.key});

  @override
  State<TikTokFeedScreen> createState() => _TikTokFeedScreenState();
}

class _TikTokFeedScreenState extends State<TikTokFeedScreen> {
  final SocialService _socialService = SocialService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: StreamBuilder<List<SocialPost>>(
        stream: _socialService.getFeedPosts(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Colors.white));
          final posts = snapshot.data!.where((p) => p.type == 'video').toList();

          if (posts.isEmpty) {
            return const Center(child: Text("Nuk ka video ende", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)));
          }

          return PageView.builder(
            scrollDirection: Axis.vertical,
            itemCount: posts.length,
            itemBuilder: (context, index) {
              return TikTokPostPlayer(post: posts[index]);
            },
          );
        },
      ),
    );
  }
}

class TikTokPostPlayer extends StatefulWidget {
  final SocialPost post;
  const TikTokPostPlayer({super.key, required this.post});

  @override
  State<TikTokPostPlayer> createState() => _TikTokPostPlayerState();
}

class _TikTokPostPlayerState extends State<TikTokPostPlayer> {
  late VideoPlayerController _controller;
  bool _initialized = false;
  final SocialService _socialService = SocialService();

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.post.videoUrl!))
      ..initialize().then((_) {
        setState(() {
          _initialized = true;
          _controller.setLooping(true);
        });
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: Key(widget.post.id),
      onVisibilityChanged: (info) {
        if (!mounted) return;
        if (info.visibleFraction > 0.6) {
          _controller.play();
        } else {
          _controller.pause();
        }
      },
      child: Stack(
        children: [
          Positioned.fill(
            child: _initialized
                ? FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width: _controller.value.size.width,
                      height: _controller.value.size.height,
                      child: VideoPlayer(_controller),
                    ),
                  )
                : const Center(child: CircularProgressIndicator(color: Colors.white)),
          ),
          _buildOverlay(),
        ],
      ),
    );
  }

  Widget _buildOverlay() {
    final bool isLiked = widget.post.likedBy.contains(_socialService.currentUserId);
    return Positioned.fill(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.black.withOpacity(0.2), Colors.transparent, Colors.black.withOpacity(0.5)],
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: BabyTheme.primary,
                        backgroundImage: widget.post.userPhotoUrl != null ? NetworkImage(widget.post.userPhotoUrl!) : null,
                      ),
                      const SizedBox(width: 12),
                      Text("@${widget.post.userName}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(widget.post.caption, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 60),
                ],
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _buildAction(Icons.favorite_rounded, widget.post.likesCount.toString(), isLiked ? Colors.redAccent : Colors.white, () {
                  _socialService.toggleLike(widget.post.id, widget.post.likedBy);
                }),
                _buildAction(Icons.chat_bubble_rounded, widget.post.commentsCount.toString(), Colors.white, () {
                  // Open comments
                }),
                _buildAction(Icons.share_rounded, "Share", Colors.white, () {
                  // Share system
                }),
                const SizedBox(height: 60),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildAction(IconData icon, String label, Color color, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        children: [
          GestureDetector(
            onTap: onTap,
            child: Icon(icon, color: color, size: 38),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
        ],
      ),
    );
  }
}
