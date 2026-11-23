import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shtatzania_ime_new/models/week_data.dart';
import 'package:shtatzania_ime_new/utils/week_image_mapper.dart';
import 'package:shtatzania_ime_new/data/pregnancy_data.dart';
import 'package:shtatzania_ime_new/main.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';
import 'package:shtatzania_ime_new/utils/pregnancy_content_localizer.dart';

class WeekDetailScreen extends StatefulWidget {
  final WeekData weekData;

  const WeekDetailScreen({super.key, required this.weekData});

  @override
  State<WeekDetailScreen> createState() => _WeekDetailScreenState();
}

class _WeekDetailScreenState extends State<WeekDetailScreen> {
  bool _isExpanded = false;
  late int _currentWeek;
  late WeekData _currentWeekData;

  @override
  void initState() {
    super.initState();
    _currentWeek = widget.weekData.week;
    _currentWeekData = widget.weekData;
    _logAnalytics();
  }

  void _logAnalytics() {
    analyticsService.logWeekViewOpened(_currentWeek);
    analyticsService.logBabyImageViewed(_currentWeek);
    analyticsService.logScreenView('Week $_currentWeek Detail');
  }

  void _updateWeek(int newWeek) {
    if (newWeek >= 1 && newWeek <= 40) {
      setState(() {
        _currentWeek = newWeek;
        _currentWeekData = PregnancyData.weeks[newWeek - 1];
        _isExpanded = false;
      });
      _logAnalytics();
    }
  }

  Future<void> _launchURL(String urlString) async {
    final l10n = AppLocalizations.of(context)!;
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.couldNotOpenLink(urlString))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 380.0,
            pinned: true,
            stretch: true,
            backgroundColor: AppTheme.backgroundColor,
            surfaceTintColor: AppTheme.backgroundColor,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                l10n.weekLabel(_currentWeek),
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              centerTitle: true,
              background: _buildPremiumImageSection(),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatRow(_currentWeekData),
                  const SizedBox(height: 32),
                  _buildSectionCard(
                    context,
                    l10n.babyDevelopment,
                    PregnancyContentLocalizer.getBabyDevelopment(context, _currentWeekData),
                    Icons.auto_awesome_rounded,
                    AppTheme.primaryColor,
                  ),
                  const SizedBox(height: 24),
                  const BannerAdWidget(),
                  const SizedBox(height: 24),
                  _buildFullTextCard(context, PregnancyContentLocalizer.getFullText(context, _currentWeekData)),
                  if (_currentWeekData.motherChanges.isNotEmpty || _currentWeek > 0 && _currentWeek <= 20) ...[
                    const SizedBox(height: 24),
                    _buildSectionCard(
                      context,
                      l10n.motherChanges,
                      PregnancyContentLocalizer.getMotherChanges(context, _currentWeekData),
                      Icons.person_outline_rounded,
                      const Color(0xFF918AEC),
                    ),
                  ],
                  if (_currentWeekData.tip.isNotEmpty || _currentWeek > 0 && _currentWeek <= 20) ...[
                    const SizedBox(height: 24),
                    _buildSectionCard(
                      context,
                      l10n.weeklyTip,
                      PregnancyContentLocalizer.getTip(context, _currentWeekData),
                      Icons.lightbulb_outline_rounded,
                      const Color(0xFFFBA85C),
                    ),
                  ],
                  const SizedBox(height: 40),
                  _buildDisclaimerSection(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumImageSection() {
    return GestureDetector(
      onHorizontalDragEnd: (details) {
        if (details.primaryVelocity! > 0) {
          _updateWeek(_currentWeek - 1);
        } else if (details.primaryVelocity! < 0) {
          _updateWeek(_currentWeek + 1);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.primaryColor.withOpacity(0.1),
              AppTheme.backgroundColor,
            ],
          ),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          child: Container(
            key: ValueKey<int>(_currentWeek),
            padding: const EdgeInsets.only(top: 100, bottom: 60, left: 40, right: 40),
            child: Center(
              child: Hero(
                tag: 'week_image_$_currentWeek',
                child: Image.asset(
                  WeekImageMapper.getPregnancyImage(_currentWeek),
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return Image.asset('assets/images/default.png', fit: BoxFit.contain);
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatRow(WeekData data) {
    final l10n = AppLocalizations.of(context)!;
    final week = data.week;
    final babySizeStr = PregnancyContentLocalizer.getBabySize(context, data);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 4,
          child: Column(
            children: [
              _buildStatItem(l10n.sizeLabel, babySizeStr, Icons.straighten_rounded),
              const SizedBox(height: 12),
              _buildStatItem(l10n.weight, data.babyWeight.isEmpty ? '---' : data.babyWeight, Icons.monitor_weight_outlined),
              const SizedBox(height: 12),
              _buildStatItem(l10n.length, data.babyLength.isEmpty ? '---' : data.babyLength, Icons.height_rounded),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 5,
          child: Container(
            height: 190,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [AppTheme.softShadow],
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Image.asset(
                  'assets/fruits/week_$week.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.child_care_rounded, size: 60, color: AppTheme.primaryColor),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [AppTheme.softShadow],
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppTheme.primaryColor.withOpacity(0.6)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(color: AppTheme.textSecondary.withOpacity(0.7), fontSize: 10, fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  value,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppTheme.textPrimary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard(BuildContext context, String title, String content, IconData icon, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: AppTheme.softCardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            content,
            style: const TextStyle(
              fontSize: 15,
              color: AppTheme.textSecondary,
              height: 1.6,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFullTextCard(BuildContext context, String fullText) {
    if (fullText.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;

    return Container(
      width: double.infinity,
      decoration: AppTheme.softCardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.description_outlined, color: AppTheme.primaryColor, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.additionalDetails,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Text(
              fullText,
              maxLines: _isExpanded ? null : 4,
              overflow: _isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                color: AppTheme.textSecondary,
                height: 1.6,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: AppTheme.backgroundColor, width: 1)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _isExpanded ? l10n.readLess : l10n.readMore,
                    style: const TextStyle(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    _isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                    color: AppTheme.primaryColor,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDisclaimerSection() {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.primaryColor.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.disclaimerTitle,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.disclaimerDesc,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.textSecondary,
              height: 1.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.sources,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          _buildSourceItem(
            l10n.sourceNhs,
            'https://www.nhs.uk/pregnancy/',
          ),
          const SizedBox(height: 16),
          _buildSourceItem(
            l10n.sourceMayo,
            'https://www.mayoclinic.org',
          ),
        ],
      ),
    );
  }

  Widget _buildSourceItem(String title, String url) {
    return InkWell(
      onTap: () => _launchURL(url),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('• ', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Text(
                url,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.primaryColor,
                  decoration: TextDecoration.underline,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
