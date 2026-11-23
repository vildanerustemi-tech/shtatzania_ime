import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/widgets/user_avatar.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:shtatzania_ime_new/theme/app_theme.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _authService = AuthService();
  bool _isUploading = false;

  Future<void> _pickAndUploadImage() async {
    final l10n = AppLocalizations.of(context)!;
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
      maxWidth: 500,
    );

    if (image != null) {
      setState(() => _isUploading = true);
      try {
        await _authService.updateProfileImage(File(image.path));
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(l10n.profilePhotoUpdated)));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.errorGeneric(e.toString()))),
          );
        }
      } finally {
        if (mounted) setState(() => _isUploading = false);
      }
    }
  }

  void _handleLogout() async {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(l10n.settingsLogout),
        content: Text(l10n.profileLogoutConfirmContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              l10n.anulo,
              style: const TextStyle(color: AppTheme.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () async {
              await _authService.signOut();
              if (mounted) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                  (route) => false,
                );
              }
            },
            child: Text(
              l10n.settingsLogout.split(' ')[0],
              style: const TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;
    final l10n = AppLocalizations.of(context)!;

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
                l10n.profileTitle,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                ),
              ),
              centerTitle: false,
              titlePadding: const EdgeInsets.only(left: 24, bottom: 16),
            ),
            actions: [
              IconButton(
                icon: const Icon(
                  Icons.settings_outlined,
                  color: AppTheme.textPrimary,
                ),
                onPressed: () => Navigator.pushNamed(context, '/settings'),
              ),
              const SizedBox(width: 16),
            ],
          ),
          SliverToBoxAdapter(
            child: StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(user?.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(40.0),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                String name = l10n.settingsUserDefault;
                String currentWeek = '1';
                String dueDateText = l10n.all; // Fallback
                String? lmpDateText;
                String? photoUrl;

                if (snapshot.hasData && snapshot.data!.exists) {
                  final data = snapshot.data!.data() as Map<String, dynamic>;
                  name =
                      data['fullName'] ??
                      data['displayName'] ??
                      l10n.settingsUserDefault;
                  currentWeek = data['currentWeek']?.toString() ?? '1';
                  photoUrl = data['photoUrl'];
                  final savedLmp = data['lmpDate'];
                  if (savedLmp is Timestamp) {
                    lmpDateText = DateFormat(
                      'dd/MM/yyyy',
                    ).format(savedLmp.toDate());
                  }
                  if (data['dueDate'] != null) {
                    dueDateText = data['dueDate'];
                  }
                }

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      _buildProfileHeader(
                        context,
                        name,
                        photoUrl,
                        currentWeek,
                        dueDateText,
                        lmpDateText,
                        l10n,
                      ),
                      const SizedBox(height: 40),
                      _buildMenuSection(context, l10n),
                      const SizedBox(height: 32),
                      const BannerAdWidget(),
                      const SizedBox(height: 32),
                      TextButton.icon(
                        onPressed: _handleLogout,
                        icon: const Icon(
                          Icons.logout_rounded,
                          size: 18,
                          color: Colors.redAccent,
                        ),
                        label: Text(
                          l10n.settingsLogout,
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 100),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(
    BuildContext context,
    String name,
    String? photoUrl,
    String week,
    String dueDate,
    String? lmpDate,
    AppLocalizations l10n,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: AppTheme.softCardDecoration,
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.primaryColor.withOpacity(0.2),
                    width: 2,
                  ),
                ),
                child: UserAvatar(
                  photoUrl: photoUrl,
                  displayName: name,
                  radius: 54,
                  fontSize: 36,
                ),
              ),
              Positioned(
                bottom: 4,
                right: 4,
                child: GestureDetector(
                  onTap: _pickAndUploadImage,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryColor.withOpacity(0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: _isUploading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(
                            Icons.camera_alt_rounded,
                            size: 16,
                            color: Colors.white,
                          ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            name,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontSize: 22),
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildBadge('${l10n.week} $week', AppTheme.primaryColor),
              _buildBadge('${l10n.dueDate}: $dueDate', const Color(0xFFFBA85C)),
              if (lmpDate != null)
                _buildBadge(
                  '${l10n.ovulationLastPeriod}: $lmpDate',
                  AppTheme.primaryColor,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = MediaQuery.sizeOf(context).width - 104;

        return Container(
          constraints: BoxConstraints(
            maxWidth: availableWidth > 0 ? availableWidth : 1,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            text,
            softWrap: true,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        );
      },
    );
  }

  Widget _buildMenuSection(BuildContext context, AppLocalizations l10n) {
    return Container(
      decoration: AppTheme.softCardDecoration,
      child: Column(
        children: [
          _buildProfileMenuItem(
            context,
            Icons.stars_rounded,
            l10n.profilePremium,
            () {
              Navigator.pushNamed(context, '/premium');
            },
          ),
          _buildDivider(),
          _buildProfileMenuItem(
            context,
            Icons.favorite_outline_rounded,
            l10n.profileFavorites,
            () {
              Navigator.pushNamed(context, '/favorites');
            },
          ),
          _buildDivider(),
          _buildProfileMenuItem(
            context,
            Icons.notifications_none_rounded,
            l10n.profileNotifications,
            () {
              Navigator.pushNamed(context, '/reminders');
            },
          ),
          _buildDivider(),
          _buildProfileMenuItem(
            context,
            Icons.lock_outline_rounded,
            l10n.profilePrivacy,
            () {
              Navigator.pushNamed(context, '/privacy');
            },
          ),
          _buildDivider(),
          _buildProfileMenuItem(
            context,
            Icons.info_outline_rounded,
            l10n.profileAbout,
            () {
              Navigator.pushNamed(context, '/about');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Divider(
        height: 1,
        color: AppTheme.backgroundColor.withOpacity(0.8),
      ),
    );
  }

  Widget _buildProfileMenuItem(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppTheme.backgroundColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppTheme.primaryColor, size: 22),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 15,
          color: AppTheme.textPrimary,
        ),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios_rounded,
        size: 14,
        color: AppTheme.textTertiary,
      ),
      onTap: onTap,
    );
  }
}
