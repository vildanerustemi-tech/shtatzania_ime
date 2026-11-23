import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';
import 'package:shtatzania_ime_new/models/who_guideline.dart';
import 'package:shtatzania_ime_new/screens/tools/who_guideline_detail_screen.dart';
import 'package:shtatzania_ime_new/viewmodels/who_viewmodel.dart';
import 'package:shtatzania_ime_new/models/health_event.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';

class WhoGuidelinesScreen extends StatelessWidget {
  const WhoGuidelinesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const WhoGuidelinesContent();
  }
}

class WhoGuidelinesContent extends StatefulWidget {
  const WhoGuidelinesContent({super.key});

  @override
  State<WhoGuidelinesContent> createState() => _WhoGuidelinesContentState();
}

class _WhoGuidelinesContentState extends State<WhoGuidelinesContent> {
  final WhoViewModel _viewModel = WhoViewModel();
  String? _selectedCategoryKey;
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  final List<String> _categoryKeys = [
    'categoryAll',
    'categoryNutrition',
    'categoryPhysicalActivity',
    'categoryClinicalCare',
    'categoryMentalHealth',
    'categorySupplements',
    'categorySafety',
    'categoryMind',
    'categoryPreparation',
    'categoryActivity'
  ];

  @override
  void initState() {
    super.initState();
    _selectedCategoryKey = _categoryKeys[0];
    _viewModel.init();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  String _getCategoryName(BuildContext context, String key) {
    final l10n = AppLocalizations.of(context)!;
    switch (key) {
      case 'categoryAll': return l10n.categoryAll;
      case 'categoryNutrition': return l10n.categoryNutrition;
      case 'categoryPhysicalActivity': return l10n.categoryPhysicalActivity;
      case 'categoryClinicalCare': return l10n.categoryClinicalCare;
      case 'categoryMentalHealth': return l10n.categoryMentalHealth;
      case 'categorySupplements': return l10n.categorySupplements;
      case 'categorySafety': return l10n.categorySafety;
      case 'categoryMind': return l10n.categoryMind;
      case 'categoryPreparation': return l10n.categoryPreparation;
      case 'categoryActivity': return l10n.categoryActivity;
      default: return l10n.categoryAll;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          if (_viewModel.isLoading && _viewModel.guidelines.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (_viewModel.errorMessage != null && _viewModel.guidelines.isEmpty) {
            return _buildErrorState(l10n);
          }

          final filteredGuidelines = _viewModel.getFilteredGuidelines(
            _selectedCategoryKey!,
            _searchController.text,
          );

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildAppBar(l10n),
              SliverToBoxAdapter(
                child: _buildDynamicHeroBanner(_viewModel.todayEvent, l10n),
              ),
              SliverToBoxAdapter(child: _buildCategoryFilters()),
              if (filteredGuidelines.isEmpty)
                SliverFillRemaining(child: _buildEmptyState(l10n))
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _buildGuidelineCard(filteredGuidelines[index], l10n),
                      childCount: filteredGuidelines.length,
                    ),
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          );
        },
      ),
      bottomSheet: _buildPersistentDisclaimer(l10n),
    );
  }

  Widget _buildAppBar(AppLocalizations l10n) {
    return SliverAppBar(
      expandedHeight: 0,
      floating: true,
      pinned: true,
      elevation: 0,
      backgroundColor: AppTheme.backgroundColor,
      surfaceTintColor: Colors.transparent,
      title: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _isSearching
            ? TextField(
                key: const ValueKey('searching'),
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(fontSize: 16),
                decoration: InputDecoration(
                  hintText: l10n.searchGuidelinesHint,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  hintStyle: TextStyle(color: AppTheme.textTertiary),
                ),
                onChanged: (val) => setState(() {}),
              )
            : Text(
                l10n.whoGuidelines,
                key: const ValueKey('title'),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                  color: AppTheme.textPrimary,
                  letterSpacing: -0.5,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: Icon(_isSearching ? Icons.close : Icons.search_rounded, color: AppTheme.textSecondary),
          onPressed: () => setState(() {
            _isSearching = !_isSearching;
            if (!_isSearching) _searchController.clear();
          }),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildDynamicHeroBanner(HealthEvent? event, AppLocalizations l10n) {
    if (event == null) return const SizedBox();
    final locale = Localizations.localeOf(context).languageCode;

    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryColor,
            AppTheme.primaryColor.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${l10n.today}, ${DateFormat('d MMMM', locale).format(DateTime.now())}",
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      event.getTitle(context),
                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 24),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            event.getDescription(context),
            style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            event.getContent(context),
            style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 13, height: 1.4),
          ),
          if (event.source != null) ...[
            const SizedBox(height: 12),
            Text(
              "${l10n.source}: ${event.source}",
              style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 10, fontStyle: FontStyle.italic),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCategoryFilters() {
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _categoryKeys.length,
        itemBuilder: (context, index) {
          final key = _categoryKeys[index];
          final isSelected = _selectedCategoryKey == key;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(_getCategoryName(context, key)),
              selected: isSelected,
              onSelected: (val) => setState(() => _selectedCategoryKey = key),
              backgroundColor: Colors.white,
              selectedColor: AppTheme.primaryColor,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppTheme.textSecondary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                fontSize: 13,
              ),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              side: BorderSide(color: isSelected ? AppTheme.primaryColor : AppTheme.backgroundColor, width: 1),
              elevation: isSelected ? 4 : 0,
              pressElevation: 0,
            ),
          );
        },
      ),
    );
  }

  Widget _buildGuidelineCard(WhoGuideline guideline, AppLocalizations l10n) {
    final Color catColor = WhoGuideline.getCategoryColor(guideline.category);
    final String categoryLabel = WhoGuideline.getLocalizedCategory(context, guideline.category);

    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final title = isEn ? guideline.titleEn : guideline.titleSq;
    final content = isEn ? guideline.contentEn : guideline.contentSq;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: AppTheme.softCardDecoration,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => WhoGuidelineDetailScreen(
                  guideline: guideline,
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: catColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          categoryLabel,
                          style: TextStyle(color: catColor, fontSize: 10, fontWeight: FontWeight.w800),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      children: [
                        Icon(Icons.timer_outlined, size: 14, color: AppTheme.textTertiary),
                        const SizedBox(width: 4),
                        Text(
                          l10n.minRead(guideline.estimatedReadTime),
                          style: TextStyle(color: AppTheme.textTertiary, fontSize: 11),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  title,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Text(
                  content,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, color: AppTheme.textSecondary, height: 1.4),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const CircleAvatar(
                            radius: 12,
                            backgroundColor: AppTheme.backgroundColor,
                            child: Icon(Icons.check_circle_rounded, size: 14, color: AppTheme.primaryColor),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              l10n.recommendedByWho,
                              style: TextStyle(color: AppTheme.textSecondary, fontSize: 11, fontWeight: FontWeight.w600),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (guideline.importance == GuidelineImportance.critical) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.amber.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          l10n.critical,
                          style: const TextStyle(color: Colors.amber, fontSize: 9, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.search_off_rounded, size: 64, color: AppTheme.primaryColor.withOpacity(0.3)),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.noResultsFound,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.tryOtherKeywords,
              style: const TextStyle(color: AppTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(AppLocalizations l10n) {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 60, color: Colors.redAccent),
            const SizedBox(height: 16),
            Text(_viewModel.errorMessage ?? l10n.errorUnknown("Unknown"), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _viewModel.init(),
              child: Text(l10n.retry),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildPersistentDisclaimer(AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        border: Border(top: BorderSide(color: AppTheme.backgroundColor)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, size: 16, color: AppTheme.textTertiary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n.educationalDisclaimer,
              style: TextStyle(fontSize: 10, color: AppTheme.textTertiary, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }
}
