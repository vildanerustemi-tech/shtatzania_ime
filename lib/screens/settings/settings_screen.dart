import 'package:flutter/material.dart';
import 'package:moja_bremenost/services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final AuthService _authService = AuthService();
  bool _notificationsEnabled = true;
  String _selectedLanguage = 'Македонски';

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Поставки'),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(user?.uid).snapshots(),
        builder: (context, snapshot) {
          String name = 'Корисник';
          if (snapshot.hasData && snapshot.data!.exists) {
            final data = snapshot.data!.data() as Map<String, dynamic>;
            // Unified: reading from 'fullName'
            name = data['fullName'] ?? data['displayName'] ?? 'Корисник';
          }

          return ListView(
            children: [
              _buildSectionHeader('Профил'),
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: const Text('Име за прикажување'),
                subtitle: Text(name),
                trailing: const Icon(Icons.edit_outlined, size: 20),
                onTap: () => _showEditNameDialog(name),
              ),
              _buildSectionHeader('Известувања'),
              SwitchListTile(
                secondary: const Icon(Icons.notifications_none),
                title: const Text('Дозволи известувања'),
                subtitle: const Text('Добивај потсетници за лекови и прегледи'),
                value: _notificationsEnabled,
                onChanged: (val) {
                  setState(() {
                    _notificationsEnabled = val;
                  });
                },
              ),
              _buildSectionHeader('Јазик'),
              ListTile(
                leading: const Icon(Icons.language),
                title: const Text('Јазик на апликацијата'),
                subtitle: Text(_selectedLanguage),
                onTap: () {
                  // Placeholder for language selection
                },
              ),
              _buildSectionHeader('За апликацијата'),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('За апликацијата'),
                subtitle: const Text('Верзија 1.0.0'),
                onTap: () {
                  Navigator.pushNamed(context, '/about');
                },
              ),
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: const Text('Политика за приватност'),
                onTap: () {
                  Navigator.pushNamed(context, '/privacy');
                },
              ),
              const SizedBox(height: 32),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: OutlinedButton(
                  onPressed: () async {
                    await _authService.signOut();
                    if (mounted) {
                      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.redAccent,
                    side: const BorderSide(color: Colors.redAccent),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: const Text('Одјави се', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 48),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  void _showEditNameDialog(String currentName) {
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Промени име'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Ново име'),
          textCapitalization: TextCapitalization.words,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Откажи'),
          ),
          TextButton(
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isNotEmpty) {
                try {
                  await _authService.updateDisplayName(newName);
                  if (mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Името е успешно ажурирано!')),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Грешка: ${e.toString()}')),
                    );
                  }
                }
              }
            },
            child: const Text('Зачувај'),
          ),
        ],
      ),
    );
  }
}
