import 'package:flutter/material.dart';
import 'package:moja_bremenost/services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:moja_bremenost/widgets/banner_ad_widget.dart';
import 'package:moja_bremenost/widgets/user_avatar.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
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
            const SnackBar(content: Text('Фотографијата на профилот е ажурирана!')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Грешка при прикачување: ${e.toString()}')),
          );
        }
      } finally {
        if (mounted) setState(() => _isUploading = false);
      }
    }
  }

  Future<void> _sendEmail() async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'vildanerustemi@gmail.com',
      queryParameters: {
        'subject': 'Pregnancy App Support',
      },
    );

    try {
      if (await canLaunchUrl(emailLaunchUri)) {
        await launchUrl(emailLaunchUri);
      } else {
        throw 'Could not launch $emailLaunchUri';
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Не може да се отвори апликацијата за е-пошта')),
        );
      }
    }
  }

  void _handleLogout() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Одјави се'),
        content: const Text('Дали сте сигурни дека сакате да се одјавите?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Откажи'),
          ),
          TextButton(
            onPressed: () async {
              await _authService.signOut();
              if (mounted) {
                Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
              }
            },
            child: const Text('Одјави се', style: TextStyle(color: Colors.red)),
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
        title: const Text('Мој профил'),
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

          String name = 'Корисник';
          String currentWeek = '1';
          String dueDateText = 'Очекуван датум: Не е одреден';
          String? photoUrl;

          if (snapshot.hasData && snapshot.data!.exists) {
            final data = snapshot.data!.data() as Map<String, dynamic>;
            name = data['fullName'] ?? data['displayName'] ?? 'Корисник';
            currentWeek = data['currentWeek']?.toString() ?? '1';
            photoUrl = data['photoUrl'];
            if (data['dueDate'] != null) {
              dueDateText = 'Очекуван датум: ${data['dueDate']}';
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
                  'Недела $currentWeek • $dueDateText',
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 32),
                _buildProfileMenuItem(context, Icons.favorite_outline, 'Омилени', () {
                  Navigator.pushNamed(context, '/favorites');
                }),
                _buildProfileMenuItem(context, Icons.notifications_none, 'Известувања', () {
                  Navigator.pushNamed(context, '/reminders');
                }),
                _buildProfileMenuItem(context, Icons.lock_outline, 'Приватност', () {
                  Navigator.pushNamed(context, '/privacy');
                }),
                _buildProfileMenuItem(context, Icons.settings_outlined, 'Поставки', () {
                  Navigator.pushNamed(context, '/settings');
                }),
                _buildProfileMenuItem(context, Icons.info_outline, 'За апликацијата', () {
                  Navigator.pushNamed(context, '/about');
                }),
                const SizedBox(height: 24),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Контакт',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF4A4A4A)),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                    side: BorderSide(color: Colors.grey[200]!),
                  ),
                  child: ListTile(
                    leading: Icon(Icons.email_outlined, color: Theme.of(context).colorScheme.primary),
                    title: const Text('Email', style: TextStyle(fontSize: 12, color: Colors.grey)),
                    subtitle: const Text(
                      'vildanerustemi@gmail.com',
                      style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4E342E)),
                    ),
                    onTap: _sendEmail,
                  ),
                ),
                const SizedBox(height: 24),
                const BannerAdWidget(),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: _handleLogout,
                  child: const Text(
                    'Одјави се',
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
