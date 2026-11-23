import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/models/daily_coach_model.dart';
import 'package:shtatzania_ime_new/services/daily_coach_service.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/widgets/premium_widgets.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';

class DailyAICoachScreen extends StatefulWidget {
  final int week;

  const DailyAICoachScreen({super.key, required this.week});

  @override
  State<DailyAICoachScreen> createState() => _DailyAICoachScreenState();
}

class _DailyAICoachScreenState extends State<DailyAICoachScreen> {
  final DailyCoachService _service = DailyCoachService();
  DailyCoachAdvice? _advice;
  List<DailyCoachAdvice> _history = [];
  bool _isLoading = true;
  bool _isLoadingHistory = false;
  String? _error;
  String? _lastLanguageCode;

  // Premium Design System
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF2D3142);
  static const kTextGrey = Color(0xFF6B7280);

  // Wellness Accent Colors
  static const kSoftLavender = Color(0xFFF3E5F5);
  static const kLavender = Color(0xFF9C27B0);
  static const kSoftBlue = Color(0xFFE3F2FD);
  static const kBlue = Color(0xFF2196F3);
  static const kSoftMint = Color(0xFFE8F5E9);
  static const kMint = Color(0xFF4CAF50);
  static const kSoftPeach = Color(0xFFFFF3E0);
  static const kPeach = Color(0xFFFF9800);

  static const kCardRadius = 32.0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context);
    if (_lastLanguageCode != locale.languageCode) {
      _lastLanguageCode = locale.languageCode;
      _loadAllData();
    }
  }

  Future<void> _loadAllData() async {
    await _loadTodayAdvice();
    await _loadHistory();
  }

  Future<void> _loadTodayAdvice() async {
    final l10n = AppLocalizations.of(context)!;
    final String currentLanguage = Localizations.localeOf(context).languageCode;

    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final result = await _service.getTodayAdvice(
        widget.week,
        languageCode: currentLanguage,
      );
      if (mounted) {
        setState(() {
          _advice = result;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = l10n.errorLoadingDailyAdvice;
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadHistory() async {
    if (!mounted) return;
    setState(() => _isLoadingHistory = true);
    try {
      final history = await _service.getAdviceHistory();
      if (mounted) {
        setState(() {
          _history = history;
          _isLoadingHistory = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingHistory = false);
    }
  }

  Future<void> _toggleFavorite() async {
    if (_advice == null) return;
    final l10n = AppLocalizations.of(context)!;
    final newFavoriteStatus = !_advice!.isFavorite;

    setState(() {
      _advice = _advice!.copyWith(isFavorite: newFavoriteStatus);
    });

    try {
      await _service.toggleFavorite(_advice!.id, newFavoriteStatus);
    } catch (e) {
      if (mounted) {
        setState(() {
          _advice = _advice!.copyWith(isFavorite: !newFavoriteStatus);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.failedToUpdateFavorites)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: kPrimary,
          primary: kPrimary,
          surface: kWhite,
          background: kBackground,
        ),
      ),
      child: Scaffold(
        backgroundColor: kBackground,
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            _buildAppBar(),
            SliverToBoxAdapter(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 600),
                child: _isLoading
                  ? _buildShimmerState()
                  : _error != null
                    ? _buildErrorState()
                    : _buildContent(),
              ),
            ),
            if (!_isLoading && _advice != null && _history.isNotEmpty)
              _buildHistorySection(),
            const SliverToBoxAdapter(child: SizedBox(height: 120)),
          ],
        ),
        bottomNavigationBar: const BannerAdWidget(),
      ),
    );
  }

  Widget _buildAppBar() {
    final l10n = AppLocalizations.of(context)!;
    return SliverAppBar(
      expandedHeight: 240,
      pinned: true,
      stretch: true,
      backgroundColor: kBackground,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: kWhite.withOpacity(0.9), shape: BoxShape.circle),
          child: const Icon(Icons.arrow_back_ios_new_rounded, color: kTextDark, size: 18),
        ),
        onPressed: () => Navigator.pop(context),
      ),
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.zoomBackground, StretchMode.blurBackground],
        title: Text(
          l10n.dailyAiCoachTitle,
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            color: kTextDark,
            fontSize: 20,
            letterSpacing: -1.0,
          ),
        ),
        centerTitle: true,
        background: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              right: -40,
              top: -40,
              child: Icon(Icons.auto_awesome_rounded, size: 280, color: kPrimary.withOpacity(0.05)),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [kPrimary.withOpacity(0.08), kBackground],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 20),
                Hero(
                  tag: 'ai_coach_avatar',
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: kWhite,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: kPrimary.withOpacity(0.15), blurRadius: 30, offset: const Offset(0, 15)),
                      ],
                    ),
                    child: Center(
                      child: Image.asset(
                        'assets/icon/3d/daily_ai_coach.png',
                        width: 65,
                        height: 65,
                        errorBuilder: (c,e,s) => const Icon(Icons.psychology_rounded, size: 50, color: kPrimary),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: kPrimary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    l10n.weekLabel(widget.week).toUpperCase(),
                    style: const TextStyle(color: kPrimary, fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        if (_advice != null)
          IconButton(
            onPressed: _toggleFavorite,
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: kWhite.withOpacity(0.9), shape: BoxShape.circle),
              child: Icon(
                _advice!.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: kPrimary,
                size: 20,
              ),
            ),
          ),
        IconButton(
          onPressed: _loadTodayAdvice,
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: kWhite.withOpacity(0.9), shape: BoxShape.circle),
            child: const Icon(Icons.refresh_rounded, color: kPrimary, size: 20),
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildShimmerState() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PremiumSkeleton(width: double.infinity, height: 180, borderRadius: kCardRadius),
          const SizedBox(height: 40),
          const PremiumSkeleton(width: 140, height: 18),
          const SizedBox(height: 20),
          ...List.generate(4, (index) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: PremiumSkeleton(width: double.infinity, height: 130, borderRadius: 24),
          )),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 40),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: Colors.red.shade50, shape: BoxShape.circle),
            child: Icon(Icons.cloud_off_rounded, size: 60, color: Colors.red.shade300),
          ),
          const SizedBox(height: 32),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: kTextDark),
          ),
          const SizedBox(height: 40),
          SizedBox(
            width: double.infinity,
            height: 64,
            child: ElevatedButton(
              onPressed: _loadTodayAdvice,
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimary,
                foregroundColor: kWhite,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                elevation: 10,
                shadowColor: kPrimary.withOpacity(0.4),
              ),
              child: Text(l10n.retry.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    final l10n = AppLocalizations.of(context)!;
    if (_advice == null) return _buildEmptyState();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMotivationalHero(),
          const SizedBox(height: 40),
          _buildSectionLabel(l10n.todayAdvice),
          const SizedBox(height: 20),
          _buildCoachSection(
            l10n.babyDevelopmentTitle,
            _advice!.babyDevelopment,
            kSoftLavender,
            kLavender,
            Icons.child_care_rounded,
            l10n.growth,
          ),
          _buildCoachSection(
            l10n.forMother,
            _advice!.motherTip,
            kSoftBlue,
            kBlue,
            Icons.pregnant_woman_rounded,
            l10n.care,
          ),
          _buildCoachSection(
            l10n.foodTitle,
            _advice!.foodRecommendation,
            kSoftMint,
            kMint,
            Icons.restaurant_rounded,
            l10n.health,
          ),
          _buildCoachSection(
            l10n.activityTitle,
            _advice!.activityAdvice,
            kSoftPeach,
            kPeach,
            Icons.fitness_center_rounded,
            l10n.energy,
          ),
          const SizedBox(height: 40),
          _buildHealthDisclaimer(),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        label,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: kPrimary, letterSpacing: 1.5),
      ),
    );
  }

  Widget _buildMotivationalHero() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [kPrimary, Color(0xFFFF85B3)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: [
          BoxShadow(color: kPrimary.withOpacity(0.35), blurRadius: 25, offset: const Offset(0, 12)),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: kWhite.withOpacity(0.2), shape: BoxShape.circle),
            child: const Icon(Icons.auto_awesome_rounded, color: kWhite, size: 28),
          ),
          const SizedBox(height: 24),
          Text(
            _advice!.motivationalMessage,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              fontStyle: FontStyle.italic,
              color: kWhite,
              height: 1.6,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            "- Coach AI",
            style: TextStyle(color: kWhite, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 1),
          ),
        ],
      ),
    );
  }

  Widget _buildCoachSection(String title, String text, Color softColor, Color iconColor, IconData icon, String badge) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 6)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(kCardRadius),
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: iconColor.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
                          child: Icon(icon, color: iconColor, size: 22),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          title,
                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: kTextDark),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: softColor.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        badge.toUpperCase(),
                        style: TextStyle(color: iconColor, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.6,
                    color: Color(0xFF424242),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHistorySection() {
    final l10n = AppLocalizations.of(context)!;
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      sliver: SliverList(
        delegate: SliverChildListDelegate([
          _buildSectionLabel(l10n.adviceHistory),
          const SizedBox(height: 24),
          ..._history.where((h) => h.id != _advice?.id).map((h) => _buildTimelineHistoryItem(h)),
        ]),
      ),
    );
  }

  Widget _buildTimelineHistoryItem(DailyCoachAdvice advice) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Column(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: kPrimary.withOpacity(0.5),
                    shape: BoxShape.circle,
                    border: Border.all(color: kWhite, width: 3),
                  ),
                ),
                Expanded(
                  child: Container(
                    width: 2,
                    color: kPrimary.withOpacity(0.1),
                    margin: const EdgeInsets.symmetric(vertical: 4),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: kWhite,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 15, offset: const Offset(0, 5)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          DateFormat('dd MMMM', Localizations.localeOf(context).languageCode).format(advice.date),
                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: kTextDark),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: kBackground, borderRadius: BorderRadius.circular(8)),
                          child: Text(
                            l10n.weekLabel(advice.pregnancyWeek).toUpperCase(),
                            style: const TextStyle(color: kPrimary, fontWeight: FontWeight.w900, fontSize: 9),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      advice.motivationalMessage,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14, color: kTextGrey, fontWeight: FontWeight.w600, height: 1.4),
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: () => _showHistoryDetails(advice),
                      child: Row(
                        children: [
                          Text(l10n.readFull, style: const TextStyle(color: kPrimary, fontWeight: FontWeight.w900, fontSize: 13)),
                          const SizedBox(width: 4),
                          const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: kPrimary),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showHistoryDetails(DailyCoachAdvice advice) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: const BoxDecoration(
          color: kBackground,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 16),
            Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.black.withOpacity(0.05), borderRadius: BorderRadius.circular(100))),
            const SizedBox(height: 24),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              DateFormat('dd MMMM, yyyy', Localizations.localeOf(context).languageCode).format(advice.date),
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: kTextDark),
                            ),
                            Text(
                              l10n.pastAdvice,
                              style: const TextStyle(color: kPrimary, fontWeight: FontWeight.w800, fontSize: 14, letterSpacing: 0.5),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(color: kPrimary, borderRadius: BorderRadius.circular(100)),
                          child: Text(l10n.weekLabel(advice.pregnancyWeek).toUpperCase(), style: const TextStyle(color: kWhite, fontWeight: FontWeight.w900, fontSize: 11)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),
                    _buildCoachSection(l10n.babyDevelopmentTitle, advice.babyDevelopment, kSoftLavender, kLavender, Icons.child_care_rounded, l10n.analysis),
                    _buildCoachSection(l10n.forMother, advice.motherTip, kSoftBlue, kBlue, Icons.pregnant_woman_rounded, l10n.care),
                    _buildCoachSection(l10n.foodTitle, advice.foodRecommendation, kSoftMint, kMint, Icons.restaurant_rounded, l10n.nutritionTitle),
                    _buildCoachSection(l10n.activityTitle, advice.activityAdvice, kSoftPeach, kPeach, Icons.fitness_center_rounded, l10n.movement),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              color: kWhite,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: kPrimary.withOpacity(0.05), blurRadius: 20)],
            ),
            child: const Icon(Icons.psychology_alt_rounded, size: 80, color: Color(0xFFF8DCE8)),
          ),
          const SizedBox(height: 40),
          Text(
            l10n.adviceMissing,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.allowAiAdvice,
            textAlign: TextAlign.center,
            style: const TextStyle(color: kTextGrey, fontSize: 16, height: 1.5, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 48),
          SizedBox(
            width: double.infinity,
            height: 64,
            child: ElevatedButton(
              onPressed: _loadTodayAdvice,
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimary,
                foregroundColor: kWhite,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                elevation: 8,
                shadowColor: kPrimary.withOpacity(0.4),
              ),
              child: Text(l10n.generateAdvice, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.5)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHealthDisclaimer() {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F2FD),
        borderRadius: BorderRadius.circular(kCardRadius - 4),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, color: Color(0xFF1976D2), size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.professionalGuidance,
                  style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF1976D2), fontSize: 11, letterSpacing: 1.2),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.aiCoachDisclaimer,
                  style: TextStyle(fontSize: 13, height: 1.5, color: Colors.blue.shade900, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
