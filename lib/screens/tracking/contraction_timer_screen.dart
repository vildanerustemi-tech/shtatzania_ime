import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';

class Contraction {
  final DateTime startTime;
  final DateTime endTime;
  final Duration duration;
  final Duration? interval;

  Contraction({
    required this.startTime,
    required this.endTime,
    required this.duration,
    this.interval,
  });
}

class ContractionTimerScreen extends StatefulWidget {
  const ContractionTimerScreen({super.key});

  @override
  State<ContractionTimerScreen> createState() => _ContractionTimerScreenState();
}

class _ContractionTimerScreenState extends State<ContractionTimerScreen> {
  final List<Contraction> _contractions = [];
  bool _isActive = false;
  DateTime? _startTime;
  Duration _currentDuration = Duration.zero;
  Timer? _timer;

  void _toggleContraction() {
    if (!_isActive) {
      _startContraction();
    } else {
      _stopContraction();
    }
  }

  void _startContraction() {
    setState(() {
      _isActive = true;
      _startTime = DateTime.now();
      _currentDuration = Duration.zero;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _currentDuration = DateTime.now().difference(_startTime!);
      });
    });
  }

  void _stopContraction() {
    _timer?.cancel();
    final endTime = DateTime.now();
    final duration = _currentDuration;

    Duration? interval;
    if (_contractions.isNotEmpty) {
      interval = _startTime!.difference(_contractions.first.startTime);
    }

    setState(() {
      _contractions.insert(0, Contraction(
        startTime: _startTime!,
        endTime: endTime,
        duration: duration,
        interval: interval,
      ));
      _isActive = false;
      _currentDuration = Duration.zero;
    });
  }

  void _reset() {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteHistoryConfirm),
        content: Text(l10n.contractionHistoryDeleted),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          TextButton(
            onPressed: () {
              setState(() => _contractions.clear());
              Navigator.pop(context);
            },
            child: Text(l10n.delete, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String minutes = twoDigits(d.inMinutes.remainder(60));
    String seconds = twoDigits(d.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F5),
      appBar: AppBar(
        title: Text(l10n.contractionTimerTitle),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF7A5C58),
        actions: [
          if (_contractions.isNotEmpty)
            IconButton(icon: const Icon(Icons.refresh), onPressed: _reset),
        ],
      ),
      body: Column(
        children: [
          _buildTimerDisplay(l10n),
          const BannerAdWidget(),
          Expanded(child: _buildContractionList(l10n)),
          _buildActionButton(l10n),
        ],
      ),
    );
  }

  Widget _buildTimerDisplay(AppLocalizations l10n) {
    return Container(
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      width: double.infinity,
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
            _isActive ? l10n.contractionOngoing : l10n.readyToStart,
            style: TextStyle(color: _isActive ? const Color(0xFFE8A0BF) : Colors.grey, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 16),
          Text(
            _formatDuration(_currentDuration),
            style: const TextStyle(fontSize: 64, fontWeight: FontWeight.bold, color: Color(0xFF7A5C58)),
          ),
          if (!_isActive && _contractions.isNotEmpty) ...[
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(l10n.average, _calculateAverageDuration()),
                _buildStatItem(l10n.frequency, _calculateFrequency()),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF7A5C58))),
      ],
    );
  }

  Widget _buildContractionList(AppLocalizations l10n) {
    if (_contractions.isEmpty) {
      return Center(child: Text(l10n.noContractionsYet, style: const TextStyle(color: Colors.grey)));
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      itemCount: _contractions.length,
      itemBuilder: (context, index) {
        final c = _contractions[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.6),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: const Color(0xFFE8A0BF).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.timer_outlined, color: Color(0xFFE8A0BF), size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(DateFormat('HH:mm').format(c.startTime), style: const TextStyle(fontWeight: FontWeight.bold)),
                    if (c.interval != null)
                      Text('${l10n.frequency}: ${_formatDuration(c.interval!)}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
              Text(_formatDuration(c.duration), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFE8A0BF))),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActionButton(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: GestureDetector(
        onTap: _toggleContraction,
        child: Container(
          height: 70,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: _isActive ? [Colors.redAccent, Colors.red] : [const Color(0xFFE8A0BF), const Color(0xFFC06C84)],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: (_isActive ? Colors.red : const Color(0xFFE8A0BF)).withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Center(
            child: Text(
              _isActive ? l10n.stopContraction.toUpperCase() : l10n.startContraction.toUpperCase(),
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.2),
            ),
          ),
        ),
      ),
    );
  }

  String _calculateAverageDuration() {
    if (_contractions.isEmpty) return "00:00";
    final total = _contractions.fold(Duration.zero, (prev, element) => prev + element.duration);
    return _formatDuration(Duration(seconds: total.inSeconds ~/ _contractions.length));
  }

  String _calculateFrequency() {
    if (_contractions.length < 2) return "--:--";
    final intervals = _contractions.where((c) => c.interval != null).map((c) => c.interval!);
    if (intervals.isEmpty) return "--:--";
    final total = intervals.fold(Duration.zero, (prev, element) => prev + element);
    return _formatDuration(Duration(seconds: total.inSeconds ~/ intervals.length));
  }
}
