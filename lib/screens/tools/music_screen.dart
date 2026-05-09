import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';

class MusicScreen extends StatefulWidget {
  const MusicScreen({super.key});

  @override
  State<MusicScreen> createState() => _MusicScreenState();
}

class _MusicScreenState extends State<MusicScreen> {
  late AudioPlayer _audioPlayer;
  PlayerState _playerState = PlayerState.stopped;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  bool _isLoading = true;

  // Curated playlist of calming music
  final List<Map<String, String>> _playlist = [
    {
      'title': 'Melodi Qetësuese',
      'subtitle': 'Për një gjumë të qetë',
      'url': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
    },
    {
      'title': 'Lullaby e Ëmbël',
      'subtitle': 'Harmoni për beben',
      'url': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
    },
  ];
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _setupListeners();
    _prepareAudio();
  }

  void _setupListeners() {
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _playerState = state;
          if (state == PlayerState.playing || state == PlayerState.paused) {
            _isLoading = false;
          }
        });
      }
    });

    _audioPlayer.onDurationChanged.listen((d) {
      if (mounted) setState(() => _duration = d);
    });

    _audioPlayer.onPositionChanged.listen((p) {
      if (mounted) setState(() => _position = p);
    });

    _audioPlayer.onPlayerComplete.listen((_) {
      if (mounted) {
        _next();
      }
    });
  }

  Future<void> _prepareAudio() async {
    try {
      setState(() => _isLoading = true);
      await _audioPlayer.setSource(UrlSource(_playlist[_currentIndex]['url']!));
      if (mounted) setState(() => _isLoading = false);
    } catch (e) {
      debugPrint("Audio load error: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    // Intended design: stop music when leaving the page
    _audioPlayer.stop();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _togglePlay() async {
    if (_playerState == PlayerState.playing) {
      await _audioPlayer.pause();
    } else {
      try {
        if (_playerState == PlayerState.stopped || _playerState == PlayerState.completed) {
          setState(() => _isLoading = true);
        }
        await _audioPlayer.play(UrlSource(_playlist[_currentIndex]['url']!));
      } catch (e) {
        debugPrint("Play error: $e");
      }
    }
  }

  void _next() {
    _currentIndex = (_currentIndex + 1) % _playlist.length;
    _position = Duration.zero;
    _prepareAudio().then((_) => _audioPlayer.play(UrlSource(_playlist[_currentIndex]['url']!)));
    AdService().showInterstitialIfReady();
  }

  void _previous() {
    _currentIndex = (_currentIndex - 1 + _playlist.length) % _playlist.length;
    _position = Duration.zero;
    _prepareAudio().then((_) => _audioPlayer.play(UrlSource(_playlist[_currentIndex]['url']!)));
    AdService().showInterstitialIfReady();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Muzikë për bebe'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(30.0),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    _buildArtwork(),
                    const SizedBox(height: 50),
                    Text(
                      _playlist[_currentIndex]['title']!,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.textPrimary,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _playlist[_currentIndex]['subtitle']!,
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 60),
                    _buildProgressSlider(),
                    const SizedBox(height: 40),
                    _buildControls(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
          const SafeArea(child: BannerAdWidget()),
        ],
      ),
    );
  }

  Widget _buildArtwork() {
    return Container(
      width: 280,
      height: 280,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.15),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.music_note_rounded,
            size: 130,
            color: AppTheme.primaryColor.withOpacity(_playerState == PlayerState.playing ? 1.0 : 0.5),
          ),
          if (_isLoading)
            const SizedBox(
              width: 260,
              height: 260,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProgressSlider() {
    return Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            activeTrackColor: AppTheme.primaryColor,
            inactiveTrackColor: AppTheme.primaryColor.withOpacity(0.1),
            thumbColor: AppTheme.primaryColor,
            overlayColor: AppTheme.primaryColor.withOpacity(0.2),
          ),
          child: Slider(
            min: 0,
            max: _duration.inSeconds.toDouble() > 0 ? _duration.inSeconds.toDouble() : 1.0,
            value: _position.inSeconds.toDouble().clamp(0, _duration.inSeconds.toDouble() > 0 ? _duration.inSeconds.toDouble() : 1.0),
            onChanged: (value) {
              _audioPlayer.seek(Duration(seconds: value.toInt()));
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_formatDuration(_position), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              Text(_formatDuration(_duration), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.skip_previous_rounded, size: 50),
          onPressed: _previous,
          color: AppTheme.textPrimary,
        ),
        const SizedBox(width: 24),
        GestureDetector(
          onTap: _togglePlay,
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.primaryColor,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withOpacity(0.4),
                  blurRadius: 25,
                  offset: const Offset(0, 10),
                ),
              ],
              gradient: const LinearGradient(
                colors: [AppTheme.primaryColor, Color(0xFFF4C2D7)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Center(
              child: _isLoading
                ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 3)
                : Icon(
                    _playerState == PlayerState.playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    size: 60,
                    color: Colors.white,
                  ),
            ),
          ),
        ),
        const SizedBox(width: 24),
        IconButton(
          icon: const Icon(Icons.skip_next_rounded, size: 50),
          onPressed: _next,
          color: AppTheme.textPrimary,
        ),
      ],
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String minutes = twoDigits(duration.inMinutes.remainder(60));
    String seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }
}
