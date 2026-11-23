import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:shtatzania_ime_new/models/social_models.dart';
import 'package:shtatzania_ime_new/services/social_service.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';

import 'package:share_plus/share_plus.dart';
import 'social_profile_screen.dart';

class TikTokFeedScreen extends StatefulWidget {
  const TikTokFeedScreen({super.key});

  @override
  State<TikTokFeedScreen> createState() => _TikTokFeedScreenState();
}

class _TikTokFeedScreenState extends State<TikTokFeedScreen> {
  final SocialService _socialService = SocialService();

  bool get _english => Localizations.localeOf(context).languageCode == 'en';
  String _t(String sq, String en) => _english ? en : sq;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: StreamBuilder<List<String>>(
        stream: _socialService.getBlockedUsersStream(),
        builder: (context, blockedSnapshot) {
          final blockedUsers = blockedSnapshot.data ?? [];
          return StreamBuilder<List<SocialPost>>(
            stream: _socialService.getFeedPosts(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return Center(child: CircularProgressIndicator(color: Colors.white));
              final posts = snapshot.data!
                  .where((p) => p.type == 'video' && !blockedUsers.contains(p.userId))
                  .toList();

              if (posts.isEmpty) {
                return Center(
                  child: Text(_t("Nuk ka video ende", "No videos yet"),
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)
                  )
                );
              }

              return PageView.builder(
                scrollDirection: Axis.vertical,
                itemCount: posts.length,
                itemBuilder: (context, index) {
                  return TikTokPostPlayer(post: posts[index]);
                },
              );
            },
          );
        }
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

  bool get _english => Localizations.localeOf(context).languageCode == 'en';
  String _t(String sq, String en) => _english ? en : sq;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.post.videoUrl!))
      ..initialize().then((_) {
        if (mounted) {
          setState(() {
            _initialized = true;
            _controller.setLooping(true);
          });
        }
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
    final String currentUserId = _socialService.currentUserId;
    final bool isLiked = widget.post.likedBy.contains(currentUserId);
    final bool isOwner = widget.post.userId == currentUserId;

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
                  GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SocialProfileScreen(uid: widget.post.userId))),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: BabyTheme.primary,
                          backgroundImage: widget.post.userPhotoUrl != null ? NetworkImage(widget.post.userPhotoUrl!) : null,
                          child: widget.post.userPhotoUrl == null ? const Icon(Icons.person, color: Colors.white) : null,
                        ),
                        const SizedBox(width: 12),
                        Text("@${widget.post.userName}",
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17)
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(widget.post.caption,
                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)
                  ),
                  const SizedBox(height: 60),
                ],
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _buildAction(Icons.favorite_rounded, widget.post.likesCount.toString(), isLiked ? Colors.redAccent : Colors.white, () {
                  _socialService.toggleLike(widget.post.id);
                }),
                _buildAction(Icons.chat_bubble_rounded, widget.post.commentsCount.toString(), Colors.white, () {
                  // This could open comments if needed
                }),
                _buildAction(Icons.share_rounded, _t("Shpërndaj", "Share"), Colors.white, () {
                  _sharePost(widget.post);
                }),
                StreamBuilder<bool>(
                  stream: _socialService.isPostSaved(widget.post.id),
                  builder: (context, snapshot) {
                    final bool isSaved = snapshot.data ?? false;
                    return _buildAction(
                      isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                      "Save",
                      isSaved ? BabyTheme.primary : Colors.white,
                      () => _socialService.toggleSavePost(widget.post)
                    );
                  }
                ),
                _buildMoreAction(widget.post, isOwner),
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
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          GestureDetector(
            onTap: onTap,
            child: Icon(icon, color: color, size: 36),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildMoreAction(SocialPost post, bool isOwner) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: PopupMenuButton<String>(
        icon: const Icon(Icons.more_horiz_rounded, color: Colors.white, size: 36),
        onSelected: (value) {
          if (value == 'delete') _deletePost(post);
          if (value == 'report') _reportPost(post);
          if (value == 'block') _blockUser(post);
        },
        itemBuilder: (context) => [
          if (isOwner)
            PopupMenuItem(
              value: 'delete',
              child: Row(children: [Icon(Icons.delete_outline_rounded, color: Colors.red), SizedBox(width: 8), Text(_t('Fshi', 'Delete'))]),
            ),
          PopupMenuItem(
            value: 'report',
            child: Row(children: [Icon(Icons.flag_outlined), SizedBox(width: 8), Text(_t('Raporto', 'Report'))]),
          ),
          if (!isOwner)
            PopupMenuItem(
              value: 'block',
              child: Row(children: [Icon(Icons.block_flipped), SizedBox(width: 8), Text(_t('Blloko', 'Block'))]),
            ),
        ],
      ),
    );
  }

  void _sharePost(SocialPost post) {
    String text = "${post.userName}: ${post.caption}";
    if (post.videoUrl != null) {
      text += "\n\n${post.videoUrl}";
    }
    Share.share(text);
  }

  void _deletePost(SocialPost post) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_t('Fshi Videon?', 'Delete Video?')),
        content: Text(_t('A jeni të sigurt që dëshironi ta fshini këtë video?', 'Are you sure you want to delete this video?')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(_t('Anulo', 'Cancel'))),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(_t('Fshi', 'Delete'), style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true) {
      await _socialService.deletePost(post.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_t('Videoja u fshi.', 'Video deleted.'))));
      }
    }
  }

  void _reportPost(SocialPost post) async {
    final TextEditingController reasonController = TextEditingController();
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_t('Raporto Videon', 'Report Video')),
        content: TextField(
          controller: reasonController,
          decoration: InputDecoration(hintText: _t('Arsyeja e raportimit...', 'Reason for reporting...')),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(_t('Anulo', 'Cancel'))),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(_t('Raporto', 'Report'))),
        ],
      ),
    );

    if (confirm == true && reasonController.text.trim().isNotEmpty) {
      await _socialService.reportPost(post, reasonController.text.trim());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_t('Videoja u raportua.', 'Video reported.'))));
      }
    }
  }

  void _blockUser(SocialPost post) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_t('Blloko Përdoruesin?', 'Block User?')),
        content: Text(_t('A jeni të sigurt që dëshironi të bllokoni @${post.userName}? Nuk do të shihni më postimet e tyre.', 'Are you sure you want to block @${post.userName}? You will no longer see their posts.')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(_t('Anulo', 'Cancel'))),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(_t('Blloko', 'Block'), style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true) {
      await _socialService.blockUser(post.userId, post.userName);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_t('Përdoruesi @${post.userName} u bllokua.', 'User @${post.userName} was blocked.'))));
      }
    }
  }
}
