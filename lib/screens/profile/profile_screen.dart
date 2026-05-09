import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/widgets/user_avatar.dart';
import 'package:shtatzania_ime_new/widgets/contact_card.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _authService = AuthService();
  bool _isUploading = false;

  Future<void> _pickAndUploadImage() async {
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
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Fotoja e profilit u përditësua!')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gabim gjatë ngarkimit: ${e.toString()}')),
          );
        }
      } finally {
        if (mounted) setState(() => _isUploading = false);
      }
    }
  }

  void _handleLogout() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Dil nga llogaria'),
        content: const Text('A jeni i sigurt që dëshironi të dilni?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Anulo'),
          ),
          TextButton(
            onPressed: () async {
              await _authService.signOut();
              if (mounted) {
                Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
              }
            },
            child: const Text('Dil', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profili Im'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(user?.uid).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          String name = 'Përdorues';
          String currentWeek = '1';
          String dueDateText = 'Data e pritshme: E papërcaktuar';
          String? photoUrl;

          if (snapshot.hasData && snapshot.data!.exists) {
            final data = snapshot.data!.data() as Map<String, dynamic>;
            name = data['fullName'] ?? data['displayName'] ?? 'Përdorues';
            currentWeek = data['currentWeek']?.toString() ?? '1';
            photoUrl = data['photoUrl'];
            if (data['dueDate'] != null) {
              dueDateText = 'Data e pritshme: ${data['dueDate']}';
            }
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                Stack(
                  children: [
                    UserAvatar(
                      photoUrl: photoUrl,
                      displayName: name,
                      radius: 60,
                      fontSize: 40,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        radius: 20,
                        child: _isUploading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                              )
                            : IconButton(
                                icon: const Icon(Icons.camera_alt, size: 18, color: Colors.white),
                                onPressed: _pickAndUploadImage,
                              ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  name,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Java $currentWeek • $dueDateText',
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 32),
                _buildProfileMenuItem(context, Icons.favorite_outline, 'Të preferuarat', () {
                  Navigator.pushNamed(context, '/favorites');
                }),
                _buildProfileMenuItem(context, Icons.notifications_none, 'Njoftimet', () {
                  Navigator.pushNamed(context, '/reminders');
                }),
                _buildProfileMenuItem(context, Icons.lock_outline, 'Privatësia', () {
                  Navigator.pushNamed(context, '/privacy');
                }),
                _buildProfileMenuItem(context, Icons.settings_outlined, 'Cilësimet', () {
                  Navigator.pushNamed(context, '/settings');
                }),
                _buildProfileMenuItem(context, Icons.info_outline, 'Rreth aplikacionit', () {
                  Navigator.pushNamed(context, '/about');
                }),
                const SizedBox(height: 24),
                const ContactCard(),
                const SizedBox(height: 24),
                const BannerAdWidget(),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: _handleLogout,
                  child: const Text(
                    'Dil nga llogaria',
                    style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileMenuItem(BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: Colors.grey[200]!),
      ),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        trailing: const Icon(Icons.chevron_right, size: 20),
        onTap: onTap,
      ),
    );
  }
}
