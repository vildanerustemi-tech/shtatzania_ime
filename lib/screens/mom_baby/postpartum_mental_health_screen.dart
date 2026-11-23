import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/models/baby_tracker_models.dart';
import 'package:shtatzania_ime_new/services/baby_tracker_service.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/widgets/premium_widgets.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:fl_chart/fl_chart.dart';

class PostpartumMentalHealthScreen extends StatefulWidget {
  const PostpartumMentalHealthScreen({super.key});

  @override
  State<PostpartumMentalHealthScreen> createState() =>
      _PostpartumMentalHealthScreenState();
}

class _PostpartumMentalHealthScreenState
    extends State<PostpartumMentalHealthScreen> {
  final BabyTrackerService _service = BabyTrackerService();

  bool get _english => Localizations.localeOf(context).languageCode == 'en';

  String _tr(String sq, String en) => _english ? en : sq;

  List<Map<String, dynamic>> get _questions {
    final sq = [
      {
        'q':
            'Kam qenë në gjendje të qesh dhe të shoh anën qesharake të gjërave',
        'options': [
          'Po, aq sa gjithmonë',
          'Jo mjaftueshëm tani',
          'Padyshim jo shumë tani',
          'Aspak',
        ],
        'reverse': false,
      },
      {
        'q': 'Kam parë me kënaqësi përpara për gjërat',
        'options': [
          'Po, aq sa gjithmonë',
          'Më pak se zakonisht',
          'Shumë më pak se zakonisht',
          'Pothuajse aspak',
        ],
        'reverse': false,
      },
      {
        'q': 'I kam vënë faj vetes pa nevojë kur gjërat shkonin keq',
        'options': [
          'Jo, kurrë',
          'Jo shumë shpesh',
          'Po, ndonjëherë',
          'Po, shumicën e kohës',
        ],
        'reverse': true,
      },
      {
        'q': 'Kam qenë e ankthshme ose e shqetësuar pa ndonjë arsye të mirë',
        'options': [
          'Jo, aspak',
          'Jo shumë',
          'Po, ndonjëherë',
          'Po, shumë shpesh',
        ],
        'reverse': true,
      },
      {
        'q':
            'Jam ndjerë e frikësuar ose në panik pa ndonjë arsye shumë të mirë',
        'options': [
          'Jo, aspak',
          'Jo shumë',
          'Po, ndonjëherë',
          'Po, shumë shpesh',
        ],
        'reverse': true,
      },
      {
        'q': 'Gjërat më kanë rënduar shumë',
        'options': [
          'Jo, i kam përballuar mirë',
          'Jo, shumicën e kohës i kam përballuar mirë',
          'Po, ndonjëherë nuk i kam përballuar aq mirë sa zakonisht',
          'Po, shumicën e kohës nuk i kam përballuar dot',
        ],
        'reverse': true,
      },
      {
        'q': 'Kam qenë aq e palumtur sa kam pasur vështirësi të fle',
        'options': [
          'Jo, aspak',
          'Jo shumë shpesh',
          'Po, ndonjëherë',
          'Po, shumicën e kohës',
        ],
        'reverse': true,
      },
      {
        'q': 'Jam ndjerë e trishtuar ose e mjerë',
        'options': [
          'Jo, aspak',
          'Jo shumë shpesh',
          'Po, mjaft shpesh',
          'Po, shumicën e kohës',
        ],
        'reverse': true,
      },
      {
        'q': 'Kam qenë aq e palumtur sa kam qarë',
        'options': [
          'Jo, aspak',
          'Vetëm ndonjëherë',
          'Po, mjaft shpesh',
          'Po, shumicën e kohës',
        ],
        'reverse': true,
      },
      {
        'q': 'Më ka shkuar mendja të lëndoj veten',
        'options': [
          'Kurrë',
          'Pothuajse kurrë',
          'Ndonjëherë',
          'Po, mjaft shpesh',
        ],
        'reverse': true,
      },
    ];
    final en = <Map<String, dynamic>>[
      {
        'q': 'I have been able to laugh and see the funny side of things',
        'options': [
          'As much as I always could',
          'Not quite so much now',
          'Definitely not so much now',
          'Not at all',
        ],
      },
      {
        'q': 'I have looked forward with enjoyment to things',
        'options': [
          'As much as I ever did',
          'Rather less than I used to',
          'Definitely less than I used to',
          'Hardly at all',
        ],
      },
      {
        'q': 'I have blamed myself unnecessarily when things went wrong',
        'options': [
          'No, never',
          'Not very often',
          'Yes, some of the time',
          'Yes, most of the time',
        ],
      },
      {
        'q': 'I have been anxious or worried for no good reason',
        'options': [
          'No, not at all',
          'Hardly ever',
          'Yes, sometimes',
          'Yes, very often',
        ],
      },
      {
        'q': 'I have felt scared or panicky for no very good reason',
        'options': [
          'No, not at all',
          'No, not much',
          'Yes, sometimes',
          'Yes, quite a lot',
        ],
      },
      {
        'q': 'Things have been getting on top of me',
        'options': [
          'No, I have been coping as well as ever',
          'No, most of the time I have coped quite well',
          'Yes, sometimes I have not been coping as well as usual',
          'Yes, most of the time I have not been able to cope at all',
        ],
      },
      {
        'q': 'I have been so unhappy that I have had difficulty sleeping',
        'options': [
          'No, not at all',
          'Not very often',
          'Yes, sometimes',
          'Yes, most of the time',
        ],
      },
      {
        'q': 'I have felt sad or miserable',
        'options': [
          'No, not at all',
          'Not very often',
          'Yes, quite often',
          'Yes, most of the time',
        ],
      },
      {
        'q': 'I have been so unhappy that I have been crying',
        'options': [
          'No, never',
          'Only occasionally',
          'Yes, quite often',
          'Yes, most of the time',
        ],
      },
      {
        'q': 'The thought of harming myself has occurred to me',
        'options': ['Never', 'Hardly ever', 'Sometimes', 'Yes, quite often'],
      },
    ];
    if (!_english) return List<Map<String, dynamic>>.from(sq);
    return List.generate(sq.length, (i) => {...sq[i], ...en[i]});
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: BabyTheme.theme,
      child: Scaffold(
        backgroundColor: BabyTheme.background,
        appBar: AppBar(
          title: Text(_tr('Shëndeti Mental', 'Mental Health')),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: StreamBuilder<List<EPDSEntry>>(
          stream: _service.getEPDSLogs(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final logs = snapshot.data ?? [];

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildIntroHero(),
                        const SizedBox(height: 32),
                        if (logs.isNotEmpty) ...[
                          SectionHeader(
                            title: _tr('Trendi i Humorit', 'Mood Trends'),
                          ),
                          const SizedBox(height: 16),
                          _buildTrendChart(logs),
                          const SizedBox(height: 32),
                        ],
                        SectionHeader(
                          title: _tr('Historia e Testimeve', 'Test History'),
                        ),
                        const SizedBox(height: 16),
                        if (logs.isEmpty)
                          _buildEmptyState()
                        else
                          ...logs.map((log) => _buildLogCard(log)),
                        const SizedBox(height: 24),
                        const BannerAdWidget(),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _startTest(),
          backgroundColor: BabyTheme.primary,
          label: Text(
            _tr('Fillo Testin EPDS', 'Start EPDS Test'),
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          icon: const Icon(Icons.psychology_rounded, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildIntroHero() {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: BabyTheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.favorite_rounded,
                  color: BabyTheme.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  _tr('Kujdesi për Veten', 'Taking Care of Yourself'),
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 20,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _tr(
              'Testi EPDS është një mjet profesional për të vlerësuar gjendjen tuaj emocionale pas lindjes. Është normale të ndjeheni e lodhur, por shëndeti juaj mental është prioritet.',
              'The EPDS is a screening questionnaire to help identify possible emotional difficulties after childbirth. Feeling tired can be common, but your mental health matters.',
            ),
            style: TextStyle(
              fontSize: 14,
              color: BabyTheme.textSecondary,
              height: 1.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrendChart(List<EPDSEntry> logs) {
    final reversedLogs = logs.reversed.toList();
    return PremiumCard(
      height: 220,
      padding: const EdgeInsets.fromLTRB(16, 32, 24, 16),
      child: Column(
        children: [
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (v, meta) {
                        if (v % 1 != 0) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            '${v.toInt() + 1}',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: BabyTheme.textSecondary,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: reversedLogs
                        .asMap()
                        .entries
                        .map(
                          (e) => FlSpot(
                            e.key.toDouble(),
                            e.value.totalScore.toDouble(),
                          ),
                        )
                        .toList(),
                    isCurved: true,
                    color: BabyTheme.primary,
                    barWidth: 5,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          BabyTheme.primary.withOpacity(0.2),
                          BabyTheme.primary.withOpacity(0.0),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.trending_down_rounded,
                color: BabyTheme.success,
                size: 16,
              ),
              const SizedBox(width: 4),
              Text(
                _tr(
                  'Vlerësimi i fundit tregon progres të mirë',
                  'View your scores over time',
                ),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: BabyTheme.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLogCard(EPDSEntry log) {
    final status = _getStatus(log.totalScore);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: PremiumCard(
        padding: const EdgeInsets.all(20),
        onTap: () => _showResult(log.totalScore, isHistory: true),
        child: Row(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 54,
                  height: 54,
                  child: CircularProgressIndicator(
                    value: log.totalScore / 30,
                    backgroundColor: Colors.grey.shade100,
                    color: status.color,
                    strokeWidth: 6,
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Text(
                  '${log.totalScore}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat(
                      'dd MMMM yyyy',
                      _english ? 'en' : 'sq',
                    ).format(log.date),
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    status.label,
                    style: TextStyle(
                      color: status.color,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: Colors.grey.shade300),
          ],
        ),
      ),
    );
  }

  _EPDSStatus _getStatus(int score) {
    if (score >= 13)
      return _EPDSStatus(
        _tr('Rrezik i Lartë', 'Higher Score'),
        Colors.redAccent,
      );
    if (score >= 10)
      return _EPDSStatus(
        _tr('Vëzhgim', 'Follow-up Recommended'),
        Colors.orangeAccent,
      );
    return _EPDSStatus(_tr('Gjendje Optimale', 'Lower Score'), Colors.green);
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 60),
          Icon(
            Icons.psychology_outlined,
            size: 100,
            color: Colors.grey.withOpacity(0.1),
          ),
          const SizedBox(height: 24),
          Text(
            _tr('Nuk ka testime të kryera', 'No tests completed'),
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  void _startTest() {
    List<int> responses = List.filled(10, -1);
    int currentQuestion = 0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => GlassCard(
          borderRadius: 32,
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 32,
            left: 24,
            right: 24,
            top: 32,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LinearProgressIndicator(
                value: (currentQuestion + 1) / 10,
                backgroundColor: Colors.grey.shade100,
                color: BabyTheme.primary,
                minHeight: 8,
                borderRadius: BorderRadius.circular(10),
              ),
              const SizedBox(height: 32),
              Text(
                _english
                    ? 'Question ${currentQuestion + 1} of 10'
                    : 'Pyetja ${currentQuestion + 1} nga 10',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  color: BabyTheme.primary,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _questions[currentQuestion]['q'],
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: BabyTheme.textPrimary,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 40),
              ...List.generate(4, (index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: PremiumCard(
                    padding: const EdgeInsets.symmetric(
                      vertical: 20,
                      horizontal: 24,
                    ),
                    color: responses[currentQuestion] == index
                        ? BabyTheme.primary.withOpacity(0.1)
                        : Colors.white,
                    shadow: responses[currentQuestion] == index ? [] : null,
                    onTap: () {
                      setModalState(() {
                        responses[currentQuestion] = index;
                        if (currentQuestion < 9) {
                          currentQuestion++;
                        } else {
                          int total = 0;
                          for (int i = 0; i < 10; i++) {
                            total += i < 2 ? 3 - responses[i] : responses[i];
                          }
                          _service.addEPDS(
                            EPDSEntry(
                              id: '',
                              date: DateTime.now(),
                              scores: responses,
                              totalScore: total,
                            ),
                          );
                          Navigator.pop(context);

                          _showResult(total);
                        }
                      });
                    },
                    child: Center(
                      child: Text(
                        _questions[currentQuestion]['options'][index],
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                );
              }),
              if (currentQuestion > 0)
                TextButton(
                  onPressed: () => setModalState(() => currentQuestion--),
                  child: Text(
                    _tr('Kthehu mbrapa', 'Go back'),
                    style: TextStyle(
                      color: BabyTheme.textSecondary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showResult(int total, {bool isHistory = false}) {
    final status = _getStatus(total);
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassCard(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: status.color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$total',
                  style: TextStyle(
                    fontSize: 56,
                    fontWeight: FontWeight.w900,
                    color: status.color,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                status.label,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: status.color,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                total >= 13
                    ? _tr(
                        'Rezultati juaj sugjeron se mund të jeni duke përjetuar depresion paslindjes. Ju lutem kontaktoni menjëherë mjekun tuaj ose një profesionist të shëndetit mendor.',
                        'Your score suggests you may be experiencing postpartum depression. Please contact a healthcare professional for an assessment.',
                      )
                    : total >= 10
                    ? _tr(
                        'Gjendja juaj kërkon vëmendje. Konsideroni të flisni me dikë të besuar ose mjekun dhe përsëritni testin pas dy javësh.',
                        'Your score suggests you may benefit from support. Consider speaking with a healthcare professional.',
                      )
                    : _tr(
                        'Gjendja juaj emocionale duket e qëndrueshme. Vazhdoni të kujdeseni për veten dhe kërkoni mbështetje nëse ndiheni e rënduar.',
                        'Your score is lower, but it does not rule out difficulties. Seek support if you are struggling.',
                      ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: BabyTheme.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: BabyTheme.primary,
                  minimumSize: const Size(double.infinity, 60),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: Text(
                  _tr('Kuptova', 'Got it'),
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EPDSStatus {
  final String label;
  final Color color;
  _EPDSStatus(this.label, this.color);
}
