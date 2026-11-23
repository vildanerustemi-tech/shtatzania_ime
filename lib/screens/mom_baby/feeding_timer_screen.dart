import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/models/baby_tracker_models.dart';
import 'package:shtatzania_ime_new/services/baby_tracker_service.dart';
import 'package:shtatzania_ime_new/theme/baby_theme.dart';
import 'package:shtatzania_ime_new/widgets/premium_widgets.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';

class FeedingTimerScreen extends StatefulWidget {
  const FeedingTimerScreen({super.key});

  @override
  State<FeedingTimerScreen> createState() => _FeedingTimerScreenState();
}

class _FeedingTimerScreenState extends State<FeedingTimerScreen> {
  final BabyTrackerService _service = BabyTrackerService();
  Timer? _timer;
  int _seconds = 0;
  bool _isRunning = false;
  String _side = 'left'; // 'left' or 'right'
  DateTime? _startTime;

  void _toggleTimer() {
    if (_isRunning) {
      _timer?.cancel();
    } else {
      _startTime ??= DateTime.now();
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          _seconds++;
        });
      });
    }
    setState(() {
      _isRunning = !_isRunning;
    });
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _seconds = 0;
      _isRunning = false;
      _startTime = null;
    });
  }

  Future<void> _saveSession() async {
    final l10n = AppLocalizations.of(context)!;
    if (_seconds < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.sessionTooShort)),
      );
      return;
    }

    final entry = FeedingEntry(
      id: '',
      type: 'breast',
      startTime: _startTime ?? DateTime.now(),
      endTime: DateTime.now(),
      side: _side,
      duration: Duration(seconds: _seconds),
    );

    await _service.addFeeding(entry);
    if (mounted) {
      Navigator.pop(context);
    }
  }

  String _formatTime(int totalSeconds) {
    int minutes = totalSeconds ~/ 60;
    int seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Theme(
      data: BabyTheme.theme,
      child: Scaffold(
        backgroundColor: BabyTheme.background,
        appBar: AppBar(
          title: Text(l10n.feedingTimer),
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Column(
          children: [
            const Spacer(),
            _buildTimerDisplay(l10n),
            const Spacer(),
            _buildSideSelector(l10n),
            const SizedBox(height: 48),
            _buildControls(l10n),
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  Widget _buildTimerDisplay(AppLocalizations l10n) {
    return Column(
      children: [
        ProgressRing(
          progress: (_seconds % 60) / 60,
          color: BabyTheme.primary,
          size: 220,
          strokeWidth: 12,
          centerWidget: Text(
            _formatTime(_seconds),
            style: const TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.w900,
              color: BabyTheme.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          _isRunning ? l10n.sessionOngoing : l10n.sessionStopped,
          style: TextStyle(
            color: _isRunning ? BabyTheme.primary : BabyTheme.textSecondary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildSideSelector(AppLocalizations l10n) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _SideButton(
          label: l10n.left.toUpperCase(),
          isSelected: _side == 'left',
          onTap: () => setState(() => _side = 'left'),
        ),
        const SizedBox(width: 24),
        _SideButton(
          label: l10n.right.toUpperCase(),
          isSelected: _side == 'right',
          onTap: () => setState(() => _side = 'right'),
        ),
      ],
    );
  }

  Widget _buildControls(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _resetTimer,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: Text(l10n.restart, style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(width: 16),
          FloatingActionButton.large(
            onPressed: _toggleTimer,
            backgroundColor: BabyTheme.primary,
            elevation: 4,
            child: Icon(
              _isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: Colors.white,
              size: 40,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: _seconds > 0 ? _saveSession : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: BabyTheme.primary,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                elevation: 0,
              ),
              child: Text(l10n.save, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}

class _SideButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SideButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? BabyTheme.primary : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? BabyTheme.primary : Colors.grey.shade200,
            width: 2,
          ),
          boxShadow: isSelected ? [
            BoxShadow(
              color: BabyTheme.primary.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ] : [],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : BabyTheme.textSecondary,
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }
}
