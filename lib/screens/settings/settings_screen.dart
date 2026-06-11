import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/services/auth_service.dart';
import 'package:shtatzania_ime_new/services/baby_tracker_service.dart';
import 'package:shtatzania_ime_new/models/baby_tracker_models.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final AuthService _authService = AuthService();
  final BabyTrackerService _babyService = BabyTrackerService();
  bool _notificationsEnabled = true;
  String _selectedLanguage = 'Shqip';

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Cilësimet'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(user?.uid).snapshots(),
        builder: (context, snapshot) {
          String name = 'Përdorues';
          String babyName = 'Bebi';
          AppMode mode = AppMode.pregnancy;
          if (snapshot.hasData && snapshot.data!.exists) {
            final data = snapshot.data!.data() as Map<String, dynamic>;
            name = data['fullName'] ?? data['displayName'] ?? 'Përdorues';
            babyName = data['babyName'] ?? 'Bebi';
            final modeIndex = data['appMode'] as int?;
            mode = modeIndex == 1 ? AppMode.baby : AppMode.pregnancy;
          }

          final isBabyMode = mode == AppMode.baby;

          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            physics: const BouncingScrollPhysics(),
            children: [
              _buildSectionHeader('Profili'),
              const SizedBox(height: 12),
              _buildSettingsCard([
                _buildSettingItem(
                  icon: Icons.person_outline_rounded,
                  title: 'Emri i nënës',
                  subtitle: name,
                  onTap: () => _showEditNameDialog(name),
                ),
                _buildDivider(),
                _buildSettingItem(
                  icon: Icons.child_care_rounded,
                  title: 'Emri i bebit',
                  subtitle: babyName,
                  onTap: () => _showEditBabyNameDialog(babyName),
                ),
              ]),
              const SizedBox(height: 32),
              _buildSectionHeader('Mënyra e Aplikacionit'),
              const SizedBox(height: 12),
              _buildBabyModeProminentCard(isBabyMode),
              const SizedBox(height: 32),
              _buildSectionHeader('Preferencat'),
              const SizedBox(height: 12),
              _buildSettingsCard([
                SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  secondary: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.backgroundColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.notifications_none_rounded, color: AppTheme.primaryColor, size: 22),
                  ),
                  title: const Text('Lejo njoftimet', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                  subtitle: const Text('Merr kujtesa për barna dhe vizita', style: TextStyle(fontSize: 12)),
                  value: _notificationsEnabled,
                  activeColor: AppTheme.primaryColor,
                  onChanged: (val) => setState(() => _notificationsEnabled = val),
                ),
                _buildDivider(),
                _buildSettingItem(
                  icon: Icons.language_rounded,
                  title: 'Gjuha e aplikacionit',
                  subtitle: _selectedLanguage,
                  onTap: () => _showLanguageInfoDialog(),
                ),
              ]),
              const SizedBox(height: 32),
              _buildSectionHeader('Informacion & Mbështetje'),
              const SizedBox(height: 12),
              _buildSettingsCard([
                _buildSettingItem(
                  icon: Icons.support_agent_rounded,
                  title: 'Kontakt & Mbështetje',
                  subtitle: 'Na kontaktoni për ndihmë',
                  onTap: () => Navigator.pushNamed(context, '/contact'),
                ),
                _buildDivider(),
                _buildSettingItem(
                  icon: Icons.info_outline_rounded,
                  title: 'Rreth Aplikacionit',
                  subtitle: 'Versioni 1.0.1',
                  onTap: () => Navigator.pushNamed(context, '/about'),
                ),
                _buildDivider(),
                _buildSettingItem(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Politika e Privatësisë',
                  onTap: () => Navigator.pushNamed(context, '/privacy'),
                ),
              ]),
              const SizedBox(height: 32),
              _buildMedicalDisclaimer(),
              const SizedBox(height: 48),
              Column(
                children: [
                  TextButton.icon(
                    onPressed: () async {
                      await _authService.signOut();
                      if (mounted) {
                        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
                      }
                    },
                    icon: const Icon(Icons.logout_rounded, color: AppTheme.textSecondary, size: 18),
                    label: const Text(
                      'Dil nga llogaria',
                      style: TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => _showDeleteAccountDialog(),
                    child: Text(
                      'Fshi llogarinë dhe të dhënat',
                      style: TextStyle(color: Colors.redAccent.withOpacity(0.8), fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBabyModeProminentCard(bool isActive) {
    return Container(
      decoration: BoxDecoration(
        color: isActive ? BabyTheme.primary.withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isActive ? BabyTheme.primary : Colors.transparent,
          width: 2,
        ),
        boxShadow: isActive ? [
          BoxShadow(
            color: BabyTheme.primary.withOpacity(0.15),
            blurRadius: 15,
            offset: const Offset(0, 5),
          )
        ] : [
          BoxShadow(
            color: const Color(0xFF4A3A3A).withOpacity(0.04),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isActive ? BabyTheme.primary : AppTheme.backgroundColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(
            Icons.child_care_rounded, 
            color: isActive ? Colors.white : AppTheme.textTertiary, 
            size: 28
          ),
        ),
        title: Text(
          'Baby Mode',
          style: TextStyle(
            fontWeight: FontWeight.w900, 
            fontSize: 18, 
            color: isActive ? BabyTheme.primary : AppTheme.textPrimary
          ),
        ),
        subtitle: Text(
          isActive ? 'Aktivizuar - Gjurmimi i bebes' : 'Jo aktiv - Ndërro në mode bebi',
          style: TextStyle(
            fontSize: 13, 
            color: isActive ? BabyTheme.primary.withOpacity(0.8) : AppTheme.textSecondary
          ),
        ),
        trailing: Switch(
          value: isActive,
          activeColor: BabyTheme.primary,
          onChanged: (val) {
            _babyService.updateAppMode(val ? AppMode.baby : AppMode.pregnancy);
          },
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: AppTheme.textTertiary,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingsCard(List<Widget> children) {
    return Container(
      decoration: AppTheme.softCardDecoration,
      child: Column(children: children),
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppTheme.backgroundColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppTheme.primaryColor, size: 22),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: AppTheme.textPrimary)),
      subtitle: subtitle != null ? Text(subtitle, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)) : null,
      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppTheme.textTertiary),
      onTap: onTap,
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Divider(height: 1, color: AppTheme.backgroundColor.withOpacity(0.8)),
    );
  }

  Widget _buildMedicalDisclaimer() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.amber.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.amber.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline_rounded, size: 16, color: AppTheme.textSecondary.withOpacity(0.8)),
              const SizedBox(width: 8),
              const Text(
                'Disclaimer Mjekësor',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Ky aplikacion nuk ofron diagnoza ose trajtime mjekësore. Informacioni i dhënë është vetëm për qëllime informuese. Gjithmonë konsultohuni me një mjek të kualifikuar për çështje shëndetësore.',
            style: TextStyle(fontSize: 11, color: AppTheme.textSecondary, height: 1.4),
          ),
        ],
      ),
    );
  }

  void _showLanguageInfoDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        contentPadding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.language_outlined,
                color: AppTheme.primaryColor,
                size: 32,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Gjuha e aplikacionit',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Ky aplikacion aktualisht përdor vetëm gjuhën shqipe.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Mbështetja për gjuhë të tjera do të shtohet në përditësimet e ardhshme.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Në rregull',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditNameDialog(String currentName) {
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Ndrysho Emrin e Nënes'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Emri i ri',
            border: UnderlineInputBorder(),
          ),
          textCapitalization: TextCapitalization.words,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Anulo', style: TextStyle(color: AppTheme.textSecondary))),
          TextButton(
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isNotEmpty) {
                try {
                  await _authService.updateDisplayName(newName);
                  if (mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Emri u përditësua me sukses!')),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Gabim: ${e.toString()}')),
                    );
                  }
                }
              }
            },
            child: const Text('Ruaj', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
          ),
        ],
      ),
    );
  }

  void _showEditBabyNameDialog(String currentName) {
    final controller = TextEditingController(text: currentName == 'Bebi' ? '' : currentName);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Ndrysho Emrin e Bebit'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Emri i bebit',
            border: UnderlineInputBorder(),
            hintText: 'Psh. Noar, Amla...',
          ),
          textCapitalization: TextCapitalization.words,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Anulo', style: TextStyle(color: AppTheme.textSecondary))),
          TextButton(
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isNotEmpty) {
                try {
                  await _authService.updateBabyName(newName);
                  if (mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Emri i bebit u përditësua!')),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Gabim: ${e.toString()}')),
                    );
                  }
                }
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Ju lutem vendosni një emër')),
                );
              }
            },
            child: const Text('Ruaj', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Fshi Llogarinë?'),
        content: const Text(
          'Ky veprim do të fshijë llogarinë tuaj dhe të gjitha të dhënat tuaja personale përgjithmonë. Ky veprim nuk mund të kthehet mbrapsht.',
          style: TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Anulo', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () async {
              // Placeholder for delete logic
              // await _authService.deleteAccount(); 
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Kërkesa për fshirje u dërgua. Ju lutem kontaktoni mbështetjen për konfirmim.')),
              );
            },
            child: const Text('Fshi', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
