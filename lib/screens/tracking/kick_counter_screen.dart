import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';

class KickSession {
  final DateTime date;
  final DateTime startTime;
  final Duration duration;
  final int count;

  KickSession({
    required this.date,
    required this.startTime,
    required this.duration,
    required this.count,
  });

  Map<String, dynamic> toJson() => {
    'date': date.toIso8601String(),
    'startTime': startTime.toIso8601String(),
    'duration': duration.inSeconds,
    'count': count,
  };

  factory KickSession.fromJson(Map<String, dynamic> json) => KickSession(
    date: DateTime.parse(json['date']),
    startTime: DateTime.parse(json['startTime']),
    duration: Duration(seconds: json['duration']),
    count: json['count'],
  );
}

class KickCounterScreen extends StatefulWidget {
  const KickCounterScreen({super.key});

  @override
  State<KickCounterScreen> createState() => _KickCounterScreenState();
}

class _KickCounterScreenState extends State<KickCounterScreen> {
  int _count = 0;
  DateTime? _startTime;
  Duration _elapsedTime = Duration.zero;
  Timer? _timer;
  List<KickSession> _history = [];
  bool _isSessionActive = false;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final String? historyJson = prefs.getString('kick_history');
    if (historyJson != null) {
      final List<dynamic> decoded = jsonDecode(historyJson);
      setState(() {
        _history = decoded.map((item) => KickSession.fromJson(item)).toList();
        _history.sort((a, b) => b.date.compareTo(a.date));
      });
    }
  }

  void _saveHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(_history.map((s) => s.toJson()).toList());
    await prefs.setString('kick_history', encoded);
  }

  void _startSession() {
    setState(() {
      _isSessionActive = true;
      _startTime = DateTime.now();
      _count = 0;
      _elapsedTime = Duration.zero;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _elapsedTime = DateTime.now().difference(_startTime!);
      });
    });
  }

  void _addKick() {
    if (!_isSessionActive) {
      _startSession();
    }
    setState(() {
      _count++;
    });
  }

  void _resetCounter() {
    setState(() {
      _count = 0;
    });
  }

  void _finishSession() {
    if (!_isSessionActive) return;

    final session = KickSession(
      date: DateTime.now(),
      startTime: _startTime!,
      duration: _elapsedTime,
      count: _count,
    );

    setState(() {
      _history.insert(0, session);
      _isSessionActive = false;
      _timer?.cancel();
      _count = 0;
      _elapsedTime = Duration.zero;
    });
    _saveHistory();
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "${twoDigits(duration.inHours)}:$twoDigitMinutes:$twoDigitSeconds";
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = l10n.localeName;

    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F5),
      appBar: AppBar(
        title: Text(l10n.kicks),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF7A5C58),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            _buildCounterCard(l10n),
            const SizedBox(height: 24),
            _buildActionButtons(l10n),
            const SizedBox(height: 24),
            const BannerAdWidget(),
            const SizedBox(height: 24),
            _buildHistorySection(l10n, locale),
          ],
        ),
      ),
    );
  }

  Widget _buildCounterCard(AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE8A0BF).withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            l10n.kickCount,
            style: const TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 12),
          Text(
            '$_count',
            style: const TextStyle(fontSize: 80, fontWeight: FontWeight.bold, color: Color(0xFFE8A0BF)),
          ),
          const SizedBox(height: 24),
          if (_isSessionActive) ...[
            const Divider(),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSessionStat(l10n.kickStartTime, DateFormat('HH:mm').format(_startTime!)),
                _buildSessionStat(l10n.kickDuration, _formatDuration(_elapsedTime)),
              ],
            ),
          ] else
            Text(
              l10n.kickTapToStart,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Colors.grey, fontStyle: FontStyle.italic),
            ),
        ],
      ),
    );
  }

  Widget _buildSessionStat(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF7A5C58))),
      ],
    );
  }

  Widget _buildActionButtons(AppLocalizations l10n) {
    return Column(
      children: [
        ElevatedButton(
          onPressed: _addKick,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFE8A0BF),
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 64),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            elevation: 0,
          ),
          child: Text(l10n.kickAddKick, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _resetCounter,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 56),
                  side: const BorderSide(color: Color(0xFFE8A0BF)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
                child: Text(l10n.kickReset, style: const TextStyle(color: Color(0xFFE8A0BF))),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: _isSessionActive ? _finishSession : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7A5C58),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 56),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  elevation: 0,
                ),
                child: Text(l10n.kickFinishSession),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHistorySection(AppLocalizations l10n, String locale) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.kickPreviousSessions,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF7A5C58)),
        ),
        const SizedBox(height: 16),
        if (_history.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Text(l10n.kickNoSessionsYet, style: const TextStyle(color: Colors.grey)),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _history.length,
            itemBuilder: (context, index) {
              final session = _history[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE8A0BF).withOpacity(0.1)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8A0BF).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.child_care, color: Color(0xFFE8A0BF)),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            DateFormat('dd MMMM, HH:mm', locale).format(session.date),
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF7A5C58)),
                          ),
                          Text(
                            '${l10n.kickDuration}: ${_formatDuration(session.duration)}',
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${session.count}',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFFE8A0BF)),
                        ),
                        Text(l10n.kickCountLabel, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}
