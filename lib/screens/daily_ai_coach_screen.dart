import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/models/daily_coach_model.dart';
import 'package:shtatzania_ime_new/services/daily_coach_service.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/widgets/premium_widgets.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';

class DailyAICoachScreen extends StatefulWidget {
  final int week;

  const DailyAICoachScreen({super.key, required this.week});

  @override
  State<DailyAICoachScreen> createState() => _DailyAICoachScreenState();
}

class _DailyAICoachScreenState extends State<DailyAICoachScreen> {
  final DailyCoachService _service = DailyCoachService();
  DailyCoachAdvice? _advice;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadTodayAdvice();
  }

  Future<void> _loadTodayAdvice() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final result = await _service.getTodayAdvice(widget.week);
      if (mounted) {
        setState(() {
          _advice = result;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = "Ndodhi një gabim gjatë ngarkimit të këshillës ditore.";
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _toggleFavorite() async {
    if (_advice == null) return;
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
          const SnackBar(content: Text("Dështoi përditësimi i të preferuarave.")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          SliverToBoxAdapter(
            child: _isLoading 
              ? _buildLoadingState()
              : _error != null 
                ? _buildErrorState()
                : _buildContent(),
          ),
        ],
      ),
      bottomNavigationBar: const BannerAdWidget(),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 180,
      pinned: true,
      backgroundColor: const Color(0xFFFFE4E8),
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          "Këshilltari AI",
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            color: Color(0xFFFF85A1),
            fontSize: 24,
          ),
        ),
        background: Stack(
          children: [
            Positioned(
              right: -20,
              top: 40,
              child: Opacity(
                opacity: 0.1,
                child: Icon(Icons.auto_awesome_rounded, size: 200, color: BabyTheme.primary),
              ),
            ),
          ],
        ),
      ),
      actions: [
        if (_advice != null)
          IconButton(
            onPressed: _toggleFavorite,
            icon: Icon(
              _advice!.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: const Color(0xFFFF85A1),
            ),
          ),
        IconButton(
          onPressed: _loadTodayAdvice,
          icon: const Icon(Icons.refresh_rounded, color: Color(0xFFFF85A1)),
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 100),
      child: Column(
        children: [
          const CircularProgressIndicator(color: Color(0xFFFF85A1)),
          const SizedBox(height: 20),
          Text(
            "AI Coach po përgatit këshillat për ty...",
            style: TextStyle(
              color: BabyTheme.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 100, horizontal: 40),
      child: Column(
        children: [
          const Icon(Icons.error_outline_rounded, size: 60, color: Colors.redAccent),
          const SizedBox(height: 16),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _loadTodayAdvice,
            style: ElevatedButton.styleFrom(
              backgroundColor: BabyTheme.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text("Provo përsëri", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_advice == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCoachSection(
            "👶 Zhvillimi i bebit",
            _advice!.babyDevelopment,
            const Color(0xFFF3E5F5),
            const Color(0xFF9C27B0),
            "assets/icon/3d/baby.png",
          ),
          _buildCoachSection(
            "🤰 Këshillë për nënën",
            _advice!.motherTip,
            const Color(0xFFE3F2FD),
            const Color(0xFF2196F3),
            "assets/icon/3d/reminder.png",
          ),
          _buildCoachSection(
            "🥗 Ushqimi",
            _advice!.foodRecommendation,
            const Color(0xFFE8F5E9),
            const Color(0xFF4CAF50),
            "assets/icon/3d/food.png",
          ),
          _buildCoachSection(
            "💧 Aktiviteti",
            _advice!.activityAdvice,
            const Color(0xFFFFF3E0),
            const Color(0xFFFF9800),
            "assets/icon/3d/exercise.png",
          ),
          
          const SizedBox(height: 24),
          GlassCard(
            borderRadius: 24,
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(Icons.favorite_rounded, color: Color(0xFFFF85A1), size: 32),
                const SizedBox(height: 12),
                Text(
                  _advice!.motivationalMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    fontStyle: FontStyle.italic,
                    color: Color(0xFF4A4A4A),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
          const Center(
            child: Text(
              "Këshilltari AI i Ditës nuk zëvendëson këshillat mjekësore.\nNë raste shqetësimesh, konsultohuni me mjekun tuaj.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildCoachSection(String title, String text, Color bgColor, Color iconColor, String iconAsset) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: bgColor.withOpacity(0.4),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: bgColor.withOpacity(0.6), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.6),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: Image.asset(
                    iconAsset,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: iconColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    text,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.5,
                      color: Color(0xFF2D2D2D),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
