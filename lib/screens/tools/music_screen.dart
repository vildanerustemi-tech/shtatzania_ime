import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';
import 'dart:ui';

class MusicScreen extends StatefulWidget {
  const MusicScreen({super.key});

  @override
  State<MusicScreen> createState() => _MusicScreenState();
}

class _MusicScreenState extends State<MusicScreen>
    with SingleTickerProviderStateMixin {
  late AudioPlayer _audioPlayer;

  PlayerState _playerState = PlayerState.stopped;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  bool _isLoading = false;
  late AnimationController _pulseController;

  double _volume = 0.25; // LULLABY SAFE VOLUME
  int _currentIndex = 0;

  // 🎵 LULLABY PLAYLIST (LOCAL ASSETS - RECOMMENDED)
  final List<Map<String, String>> _playlist = [
    {
      'title': 'Lullaby e Butë',
      'subtitle': 'Gjumi i qetë për beben',
      'url': 'audio/lullaby_1.mp3',
    },
    {
      'title': 'Piano Relaksuese',
      'subtitle': 'Qetësi dhe harmoni',
      'url': 'audio/piano_soft.mp3',
    },
    {
      'title': 'Zhurmë e Bardhë',
      'subtitle': 'Relaks i thellë',
      'url': 'audio/white_noise.mp3',
    },
  ];

  @override
  void initState() {
    super.initState();

    _audioPlayer = AudioPlayer();
    _audioPlayer.setReleaseMode(ReleaseMode.loop);
    _audioPlayer.setVolume(_volume);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _setupListeners();
    _loadTrack();
  }

  void _setupListeners() {
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() => _playerState = state);
      }
    });

    _audioPlayer.onDurationChanged.listen((d) {
      if (mounted) setState(() => _duration = d);
    });

    _audioPlayer.onPositionChanged.listen((p) {
      if (mounted) setState(() => _position = p);
    });

    _audioPlayer.onPlayerComplete.listen((_) {
      _next();
    });
  }

  Future<void> _loadTrack() async {
    try {
      setState(() => _isLoading = true);

      await _audioPlayer.stop();

      await _audioPlayer.setSource(
        AssetSource(_playlist[_currentIndex]['url']!),
      );

      await _audioPlayer.setVolume(_volume);

      if (mounted) setState(() => _isLoading = false);
    } catch (e) {
      debugPrint("Audio load error: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _togglePlay() async {
    try {
      if (_playerState == PlayerState.playing) {
        await _audioPlayer.pause();
      } else {
        await _audioPlayer.setVolume(_volume);
        await _audioPlayer.resume();
      }
    } catch (e) {
      debugPrint("Play error: $e");
    }
  }

  void _next() {
    _currentIndex = (_currentIndex + 1) % _playlist.length;
    _position = Duration.zero;
    _loadTrack();
    AdService().showInterstitialIfReady();
  }

  void _previous() {
    _currentIndex = (_currentIndex - 1 + _playlist.length) %
        _playlist.length;
    _position = Duration.zero;
    _loadTrack();
    AdService().showInterstitialIfReady();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _audioPlayer.stop();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                children: [
                  const SizedBox(height: 100),

                  _buildArtwork(),
                  const SizedBox(height: 40),

                  _buildTitle(),

                  const SizedBox(height: 40),

                  _buildProgress(),

                  const SizedBox(height: 40),

                  _buildControls(),
                ],
              ),
            ),
          ),
          const SafeArea(child: BannerAdWidget()),
        ],
      ),
    );
  }

  Widget _buildArtwork() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final pulse = _playerState == PlayerState.playing
            ? _pulseController.value
            : 0.0;

        return Container(
          width: 240,
          height: 240,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppTheme.primaryColor.withOpacity(0.08 + pulse * 0.05),
          ),
          child: Center(
            child: Icon(
              Icons.spa_rounded,
              size: 90,
              color: AppTheme.primaryColor.withOpacity(0.5),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTitle() {
    return Column(
      children: [
        Text(
          _playlist[_currentIndex]['title']!,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _playlist[_currentIndex]['subtitle']!,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildProgress() {
    return Column(
      children: [
        Slider(
          value: _position.inSeconds
              .clamp(0, _duration.inSeconds)
              .toDouble(),
          max: _duration.inSeconds.toDouble().clamp(1, 9999),
          onChanged: (value) {
            _audioPlayer.seek(Duration(seconds: value.toInt()));
          },
        ),
      ],
    );
  }

  Widget _buildControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.skip_previous_rounded, size: 40),
          onPressed: _previous,
        ),
        const SizedBox(width: 20),

        GestureDetector(
          onTap: _togglePlay,
          child: Container(
            width: 80,
            height: 80,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.pinkAccent,
            ),
            child: Icon(
              _playerState == PlayerState.playing
                  ? Icons.pause
                  : Icons.play_arrow,
              color: Colors.white,
              size: 40,
            ),
          ),
        ),

        const SizedBox(width: 20),
        IconButton(
          icon: const Icon(Icons.skip_next_rounded, size: 40),
          onPressed: _next,
        ),
      ],
    );
  }
}