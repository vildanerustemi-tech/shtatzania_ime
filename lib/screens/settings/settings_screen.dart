import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shtatzania_ime_new/services/auth_service.dart';
import 'package:shtatzania_ime_new/services/baby_tracker_service.dart';
import 'package:shtatzania_ime_new/models/baby_tracker_models.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/services/locale_provider.dart';
import '../../l10n/generated/app_localizations.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final AuthService _authService = AuthService();
  final BabyTrackerService _babyService = BabyTrackerService();
  bool _notificationsEnabled = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final user = _authService.currentUser;
    final localeProvider = Provider.of<LocaleProvider>(context);
    final String currentLang = localeProvider.locale?.languageCode == 'en' ? l10n.english : l10n.shqip;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(user?.uid).snapshots(),
        builder: (context, snapshot) {
          String name = l10n.settingsUserDefault;
          String babyName = l10n.settingsBabyDefault;
          AppMode mode = AppMode.pregnancy;
          if (snapshot.hasData && snapshot.data!.exists) {
            final data = snapshot.data!.data() as Map<String, dynamic>;
            name = data['fullName'] ?? data['displayName'] ?? l10n.settingsUserDefault;
            babyName = data['babyName'] ?? l10n.settingsBabyDefault;
            final modeIndex = data['appMode'] as int?;
            mode = modeIndex == 1 ? AppMode.baby : AppMode.pregnancy;
          }

          final isBabyMode = mode == AppMode.baby;

          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            physics: const BouncingScrollPhysics(),
            children: [
              _buildSectionHeader(l10n.settingsSectionProfile),
              const SizedBox(height: 12),
              _buildSettingsCard([
                _buildSettingItem(
                  icon: Icons.person_outline_rounded,
                  title: l10n.settingsMotherName,
                  subtitle: name,
                  onTap: () => _showEditNameDialog(name),
                ),
                _buildDivider(),
                _buildSettingItem(
                  icon: Icons.child_care_rounded,
                  title: l10n.settingsBabyName,
                  subtitle: babyName,
                  onTap: () => _showEditBabyNameDialog(babyName),
                ),
              ]),
              const SizedBox(height: 32),
              _buildSectionHeader(l10n.settingsSectionAppMode),
              const SizedBox(height: 12),
              _buildBabyModeProminentCard(isBabyMode, l10n),
              const SizedBox(height: 32),
              _buildSectionHeader(l10n.settingsSectionPreferences),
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
                  title: Text(l10n.settingsAllowNotifications, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                  subtitle: Text(l10n.settingsNotificationSubtitle, style: const TextStyle(fontSize: 12)),
                  value: _notificationsEnabled,
                  activeColor: AppTheme.primaryColor,
                  onChanged: (val) => setState(() => _notificationsEnabled = val),
                ),
                _buildDivider(),
                _buildSettingItem(
                  icon: Icons.language_rounded,
                  title: l10n.settingsAppLanguage,
                  subtitle: currentLang,
                  onTap: () => _showLanguageSelectionDialog(context),
                ),
              ]),
              const SizedBox(height: 32),
              _buildSectionHeader(l10n.settingsSectionSupport),
              const SizedBox(height: 12),
              _buildSettingsCard([
                _buildSettingItem(
                  icon: Icons.support_agent_rounded,
                  title: l10n.settingsContactSupport,
                  subtitle: l10n.settingsContactSupportSubtitle,
                  onTap: () => Navigator.pushNamed(context, '/contact'),
                ),
                _buildDivider(),
                _buildSettingItem(
                  icon: Icons.info_outline_rounded,
                  title: l10n.settingsAboutApp,
                  subtitle: l10n.settingsAppVersion('1.0.1'),
                  onTap: () => Navigator.pushNamed(context, '/about'),
                ),
                _buildDivider(),
                _buildSettingItem(
                  icon: Icons.privacy_tip_outlined,
                  title: l10n.settingsPrivacyPolicy,
                  onTap: () => Navigator.pushNamed(context, '/privacy'),
                ),
              ]),
              const SizedBox(height: 32),
              _buildMedicalDisclaimer(l10n),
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
                    label: Text(
                      l10n.settingsLogout,
                      style: const TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => _showDeleteAccountDialog(),
                    child: Text(
                      l10n.settingsDeleteAccount,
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

  Widget _buildBabyModeProminentCard(bool isActive, AppLocalizations l10n) {
    return Material(
      elevation: 0,
      color: isActive ? BabyTheme.primary.withOpacity(0.1) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: isActive ? BabyTheme.primary : Colors.transparent,
          width: 2,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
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
          l10n.babyMode,
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 18,
            color: isActive ? BabyTheme.primary : AppTheme.textPrimary
          ),
        ),
        subtitle: Text(
          isActive ? l10n.settingsBabyModeActive : l10n.settingsBabyModeInactive,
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
    return Material(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: AppTheme.primaryColor.withOpacity(0.05)),
      ),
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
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

  Widget _buildMedicalDisclaimer(AppLocalizations l10n) {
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
              Text(
                l10n.settingsMedicalDisclaimerTitle,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.settingsMedicalDisclaimerText,
            style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary, height: 1.4),
          ),
        ],
      ),
    );
  }

  void _showLanguageSelectionDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: Text(
          l10n.selectLanguage,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppTheme.textPrimary),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(l10n.shqip, style: const TextStyle(fontWeight: FontWeight.w600)),
              trailing: localeProvider.locale?.languageCode == 'sq' ? const Icon(Icons.check, color: AppTheme.primaryColor) : null,
              onTap: () {
                localeProvider.setLocale(const Locale('sq'));
                Navigator.pop(context);
              },
            ),
            Divider(height: 1, color: Colors.grey.shade200),
            ListTile(
              title: Text(l10n.english, style: const TextStyle(fontWeight: FontWeight.w600)),
              trailing: localeProvider.locale?.languageCode == 'en' ? const Icon(Icons.check, color: AppTheme.primaryColor) : null,
              onTap: () {
                localeProvider.setLocale(const Locale('en'));
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showEditNameDialog(String currentName) {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(l10n.settingsEditMotherName),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: l10n.settingsNewNameLabel,
            border: const UnderlineInputBorder(),
          ),
          textCapitalization: TextCapitalization.words,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.anulo, style: const TextStyle(color: AppTheme.textSecondary))),
          TextButton(
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isNotEmpty) {
                try {
                  await _authService.updateDisplayName(newName);
                  if (mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.settingsNameUpdated)),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.errorGeneric(e.toString()))),
                    );
                  }
                }
              }
            },
            child: Text(l10n.ruaj, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
          ),
        ],
      ),
    );
  }

  void _showEditBabyNameDialog(String currentName) {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: currentName == l10n.settingsBabyDefault ? '' : currentName);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(l10n.settingsEditBabyName),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: l10n.settingsBabyNameLabel,
            border: const UnderlineInputBorder(),
            hintText: l10n.settingsBabyNameHint,
          ),
          textCapitalization: TextCapitalization.words,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.anulo, style: const TextStyle(color: AppTheme.textSecondary))),
          TextButton(
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isNotEmpty) {
                try {
                  await _authService.updateBabyName(newName);
                  if (mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.settingsBabyNameUpdated)),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.errorGeneric(e.toString()))),
                    );
                  }
                }
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.settingsPleaseEnterName)),
                );
              }
            },
            child: Text(l10n.ruaj, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog() {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(l10n.settingsDeleteAccountTitle),
        content: Text(
          l10n.settingsDeleteAccountContent,
          style: const TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.anulo, style: const TextStyle(color: AppTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.settingsDeleteRequestSent)),
              );
            },
            child: Text(l10n.settingsDeleteConfirm, style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
