import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/models/social_models.dart';
import 'package:shtatzania_ime_new/services/social_service.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/widgets/premium_widgets.dart';
import 'package:shtatzania_ime_new/widgets/user_avatar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SocialProfileScreen extends StatefulWidget {
  final String uid;
  const SocialProfileScreen({super.key, required this.uid});

  @override
  State<SocialProfileScreen> createState() => _SocialProfileScreenState();
}

class _SocialProfileScreenState extends State<SocialProfileScreen> {
  final SocialService _socialService = SocialService();
  bool _isFollowing = false;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: BabyTheme.theme,
      child: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(widget.uid).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));
          final userData = SocialUser.fromMap(snapshot.data!.data() as Map<String, dynamic>);
          
          return Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(
              title: Text(userData.fullName, style: const TextStyle(fontWeight: FontWeight.w900)),
              actions: [
                IconButton(icon: const Icon(Icons.more_horiz_rounded), onPressed: () {}),
              ],
            ),
            body: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  _buildHeader(userData),
                  const SizedBox(height: 32),
                  _buildStats(userData),
                  const SizedBox(height: 24),
                  _buildActionButtons(userData),
                  const SizedBox(height: 32),
                  _buildContentGrid(userData),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(SocialUser user) {
    return Column(
      children: [
        UserAvatar(
          photoUrl: user.photoUrl,
          displayName: user.fullName,
          radius: 50,
          fontSize: 32,
        ),
        const SizedBox(height: 16),
        Text(user.fullName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
        if (user.bio != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
            child: Text(user.bio!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
          ),
      ],
    );
  }

  Widget _buildStats(SocialUser user) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildStatItem("Postime", "12"),
        _buildStatItem("Ndjekës", user.followersCount.toString()),
        _buildStatItem("Ndjek", user.followingCount.toString()),
      ],
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildActionButtons(SocialUser user) {
    final bool isMe = _socialService.currentUserId == user.uid;
    if (isMe) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: OutlinedButton(
          onPressed: () => Navigator.pushNamed(context, '/settings'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, 45),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text("Edito Profilin", style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: () => _isFollowing ? _socialService.unfollowUser(user.uid) : _socialService.followUser(user.uid),
              style: ElevatedButton.styleFrom(
                backgroundColor: _isFollowing ? Colors.grey.shade100 : BabyTheme.primary,
                foregroundColor: _isFollowing ? Colors.black : Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(_isFollowing ? "Ndjekur" : "Ndjek", style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text("Mesazh", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContentGrid(SocialUser user) {
    final bool canSeeContent = !user.isPrivate || _isFollowing || _socialService.currentUserId == user.uid;

    if (!canSeeContent) {
      return Padding(
        padding: const EdgeInsets.all(40.0),
        child: GlassCard(
          padding: const EdgeInsets.all(32),
          opacity: 0.05,
          child: Column(
            children: [
              const Icon(Icons.lock_outline_rounded, size: 48, color: Colors.grey),
              const SizedBox(height: 16),
              const Text("Ky llogari është private", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text("Ndiqni ${user.fullName} për të parë momentet.", style: const TextStyle(color: Colors.grey, fontSize: 13)),
            ],
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
      ),
      itemCount: 9,
      itemBuilder: (context, index) => Container(color: Colors.grey.shade100, child: const Icon(Icons.image_outlined, color: Colors.grey)),
    );
  }
}
