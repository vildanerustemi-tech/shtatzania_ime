import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/models/social_models.dart';
import 'package:shtatzania_ime_new/services/social_service.dart';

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

  bool get _english => Localizations.localeOf(context).languageCode == 'en';
  String _t(String sq, String en) => _english ? en : sq;

  // Premium Design System Colors
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF2D3142);
  static const kTextGrey = Color(0xFF6B7280);
  static const kCardRadius = 32.0;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: kPrimary,
          primary: kPrimary,
        ),
      ),
      child: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(widget.uid).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Scaffold(
              backgroundColor: kBackground,
              body: Center(child: const CircularProgressIndicator(color: kPrimary)),
            );
          }
          if (!snapshot.data!.exists) {
            return Scaffold(
              backgroundColor: kBackground,
              body: Center(child: Text(_t("Përdoruesi nuk u gjet", "User not found"))),
            );
          }

          final userData = SocialUser.fromMap(snapshot.data!.data() as Map<String, dynamic>);
debugPrint('[SOCIAL AUDIT] requestedUid=${widget.uid} documentId=${snapshot.data!.id} modelUid=${userData.uid} currentUserId=${_socialService.currentUserId}');

          return StreamBuilder<List<SocialPost>>(
            stream: _socialService.getUserPosts(widget.uid),
            builder: (context, postsSnapshot) {
              final posts = postsSnapshot.data ?? [];

              return Scaffold(
                backgroundColor: kBackground,
                appBar: AppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  scrolledUnderElevation: 0,
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: kTextDark, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                  title: Text(
                    userData.fullName,
                    style: const TextStyle(color: kTextDark, fontWeight: FontWeight.w900, fontSize: 20, letterSpacing: -0.5),
                  ),
                  centerTitle: true,
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.more_horiz_rounded, color: kTextDark),
                      onPressed: () => _showMoreOptions(),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
                body: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      _buildProfileCard(userData, posts.length),
                      const SizedBox(height: 32),
                      _buildContentSection(userData, posts),
                      const SizedBox(height: 60),
                    ],
                  ),
                ),
              );
            }
          );
        },
      ),
    );
  }

  Widget _buildProfileCard(SocialUser user, int postsCount) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(28),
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
        children: [
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [kPrimary, Color(0xFFFFB2D1)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: UserAvatar(
                  photoUrl: user.photoUrl,
                  displayName: user.fullName,
                  radius: 54,
                  fontSize: 36,
                ),
              ),
              if (user.isVerified ?? false)
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
                  child: const Icon(Icons.check_rounded, color: kWhite, size: 16),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            user.fullName,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
          ),
          const SizedBox(height: 8),
          if (user.bio != null && user.bio!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                user.bio!,
                textAlign: TextAlign.center,
                style: TextStyle(color: kTextGrey, fontSize: 14, height: 1.4, fontWeight: FontWeight.w500),
              ),
            ),
          const SizedBox(height: 28),
          _buildStatsRow(user, postsCount),
          const SizedBox(height: 28),
          _buildActionButtons(user),
        ],
      ),
    );
  }

  Widget _buildStatsRow(SocialUser user, int postsCount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildStatItem(_t("Postime", "Posts"), postsCount.toString()),
        _buildVerticalDivider(),
        _buildStatItem(_t("Ndjekës", "Followers"), user.followersCount.toString()),
        _buildVerticalDivider(),
        _buildStatItem(_t("Ndjek", "Following"), user.followingCount.toString()),
      ],
    );
  }

  Widget _buildVerticalDivider() {
    return Container(height: 30, width: 1, color: Colors.black.withOpacity(0.05));
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: kTextDark),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(color: kTextGrey.withOpacity(0.8), fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.2),
        ),
      ],
    );
  }

  Widget _buildActionButtons(SocialUser user) {
    final bool isMe = _socialService.currentUserId == widget.uid;
    if (isMe) {
      return SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton.icon(
          onPressed: () => Navigator.pushNamed(context, '/settings'),
          icon: const Icon(Icons.settings_rounded, size: 18),
          label: Text(_t("RREGULLIMET", "SETTINGS"), style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
          style: ElevatedButton.styleFrom(
            backgroundColor: kBackground,
            foregroundColor: kPrimary,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
      );
    }

    return StreamBuilder<bool>(
      stream: _socialService.isFollowing(widget.uid),
      builder: (context, snapshot) {
        final bool isFollowing = snapshot.data ?? false;

        return Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: () => isFollowing
                      ? _socialService.unfollowUser(widget.uid)
                      : _socialService.followUser(widget.uid),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isFollowing ? kBackground : kPrimary,
                    foregroundColor: isFollowing ? kPrimary : kWhite,
                    elevation: isFollowing ? 0 : 8,
                    shadowColor: kPrimary.withOpacity(0.3),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text(
                    isFollowing ? _t("NDJEKUR", "FOLLOWING") : _t("NDIQ", "FOLLOW"),
                    style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              height: 52,
              width: 52,
              decoration: BoxDecoration(
                color: kWhite,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.black.withOpacity(0.05)),
              ),
              child: IconButton(
                onPressed: () {},
                icon: const Icon(Icons.mail_outline_rounded, color: kTextDark),
              ),
            ),
          ],
        );
      }
    );
  }

  Widget _buildContentSection(SocialUser user, List<SocialPost> posts) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            _t("MOMENTET", "MOMENTS"),
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: kPrimary, letterSpacing: 1.5),
          ),
        ),
        const SizedBox(height: 16),
        StreamBuilder<bool>(
          stream: _socialService.isFollowing(widget.uid),
          builder: (context, snapshot) {
            final bool isFollowing = snapshot.data ?? false;
            final bool canSeeContent = !user.isPrivate || isFollowing || _socialService.currentUserId == widget.uid;

            if (!canSeeContent) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    color: kWhite,
                    borderRadius: BorderRadius.circular(kCardRadius),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(color: kBackground, shape: BoxShape.circle),
                        child: const Icon(Icons.lock_outline_rounded, size: 40, color: kPrimary),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        _t("Ky llogari është private", "This account is private"),
                        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: kTextDark),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _t("Ndiqni ${user.fullName} për të parë momentet e tyre të bukura.", "Follow ${user.fullName} to see their special moments."),
                        textAlign: TextAlign.center,
                        style: TextStyle(color: kTextGrey, fontSize: 14, fontWeight: FontWeight.w500, height: 1.4),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (posts.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(40.0),
                  child: Text(
                    _t("Asnjë moment ende", "No moments yet"),
                    style: TextStyle(color: kTextGrey.withOpacity(0.6), fontWeight: FontWeight.w600),
                  ),
                ),
              );
            }

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: posts.length,
                itemBuilder: (context, index) {
                  final post = posts[index];
                  return Container(
                    decoration: BoxDecoration(
                      color: kWhite,
                      borderRadius: BorderRadius.circular(16),
                      image: post.imageUrl != null ? DecorationImage(
                        image: NetworkImage(post.imageUrl!),
                        fit: BoxFit.cover,
                      ) : null,
                    ),
                    child: post.imageUrl == null && post.videoUrl != null
                      ? const Icon(Icons.play_circle_outline, color: kPrimary, size: 30)
                      : null,
                  );
                },
              ),
            );
          }
        ),
      ],
    );
  }

  void _showMoreOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: kWhite,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.black.withOpacity(0.05), borderRadius: BorderRadius.circular(100))),
            const SizedBox(height: 32),
            ListTile(
              leading: const Icon(Icons.report_gmailerrorred_rounded, color: Colors.redAccent),
              title: Text(_t('Raporto Përdoruesin', 'Report User'), style: TextStyle(fontWeight: FontWeight.w700)),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.block_flipped, color: Colors.redAccent),
              title: Text(_t('Blloko Përdoruesin', 'Block User'), style: TextStyle(fontWeight: FontWeight.w700)),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.share_rounded, color: kTextDark),
              title: Text(_t('Shpërndaj Profilin', 'Share Profile'), style: TextStyle(fontWeight: FontWeight.w700)),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
