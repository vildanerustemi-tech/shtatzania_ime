import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';
import 'package:shtatzania_ime_new/models/music_track.dart';

class MusicScreen extends StatefulWidget {
  const MusicScreen({super.key});

  @override
  State<MusicScreen> createState() => _MusicScreenState();
}

class _MusicScreenState extends State<MusicScreen> with TickerProviderStateMixin {
  late AudioPlayer _audioPlayer;
  PlayerState _playerState = PlayerState.stopped;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  bool _isLoading = false;
  bool _isDragging = false;
  int _currentIndex = 0;
  double _volume = 0.5;
  MusicCategory? _selectedCategory;

  late AnimationController _playPauseController;
  late AnimationController _diskRotateController;
  Timer? _timer;
  int _remainingMinutes = 0;

  // Stream subscriptions for cleanup
  StreamSubscription? _stateSubscription;
  StreamSubscription? _durationSubscription;
  StreamSubscription? _positionSubscription;
  StreamSubscription? _completeSubscription;
  StreamSubscription? _bufferSubscription;

  final List<MusicTrack> _allTracks = [
    const MusicTrack(
      id: 'amb1',
      title: 'Ambient Relax',
      subtitle: 'Qetësi absolute për nënën',
      category: MusicCategory.sleep,
      url: 'https://cdn.pixabay.com/audio/2022/05/27/audio_1808d304ad.mp3',
      isAsset: false,
    ),
    const MusicTrack(
      id: 'pno1',
      title: 'Piano e Re',
      subtitle: 'Melodi qetësuese premium',
      category: MusicCategory.piano,
      url: 'https://cdn.pixabay.com/audio/2022/11/22/audio_febc50ca91.mp3',
      isAsset: false,
    ),
    const MusicTrack(
      id: 'lul1',
      title: 'Ninullë Premium',
      subtitle: 'Tinguj ëmbëlsie për bebin',
      category: MusicCategory.lullaby,
      url: 'https://cdn.pixabay.com/audio/2022/01/21/audio_31742c51eb.mp3',
      isAsset: false,
    ),
    const MusicTrack(
      id: 'nat1',
      title: 'Pylli në Mëngjes',
      subtitle: 'Tinguj natyralë relaksues',
      category: MusicCategory.nature,
      url: 'https://cdn.pixabay.com/audio/2021/11/25/audio_91b131f496.mp3',
      isAsset: false,
    ),
    const MusicTrack(
      id: 'med1',
      title: 'Meditim i Thellë',
      subtitle: 'Lidhja shpirtërore me bebin',
      category: MusicCategory.sleep,
      url: 'https://cdn.pixabay.com/audio/2022/03/10/audio_c330f89053.mp3',
      isAsset: false,
    ),
    const MusicTrack(
      id: 'pno2',
      title: 'Muzikë Qiellore',
      subtitle: 'Piano e lehtë dhe moderne',
      category: MusicCategory.piano,
      url: 'https://cdn.pixabay.com/audio/2022/08/02/audio_884ca9cbc1.mp3',
      isAsset: false,
    ),
  ];

  List<MusicTrack> get _filteredTracks => _selectedCategory == null
      ? _allTracks
      : _allTracks.where((t) => t.category == _selectedCategory).toList();

  @override
  void initState() {
    super.initState();
    _initAudioPlayer();

    _playPauseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _diskRotateController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 25),
    );

    _setupAudioListeners();
    // Load first track without autoplay
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_filteredTracks.isNotEmpty) {
        _loadTrack(_filteredTracks[_currentIndex], autoPlay: false);
      }
    });
  }

  void _initAudioPlayer() {
    _audioPlayer = AudioPlayer();
    _audioPlayer.setReleaseMode(ReleaseMode.stop);
    _audioPlayer.setVolume(_volume);
  }

  void _setupAudioListeners() {
    _stateSubscription = _audioPlayer.onPlayerStateChanged.listen((state) {
      if (!mounted) return;
      setState(() => _playerState = state);

      if (state == PlayerState.playing) {
        _playPauseController.forward();
        if (!_diskRotateController.isAnimating) {
          _diskRotateController.repeat();
        }
      } else {
        _playPauseController.reverse();
        _diskRotateController.stop();
      }
    });

    _durationSubscription = _audioPlayer.onDurationChanged.listen((d) {
      if (mounted && d != Duration.zero) {
        setState(() => _duration = d);
      }
    });

    _positionSubscription = _audioPlayer.onPositionChanged.listen((p) {
      if (mounted && !_isDragging) {
        setState(() => _position = p);
      }
    });

    _completeSubscription = _audioPlayer.onPlayerComplete.listen((_) {
      if (mounted && !_isLoading) {
        // Only skip if the track actually finished (near the end)
        // and ignore completion events that happen right at the start (duration zero or near start)
        if (_duration > Duration.zero && _position.inSeconds >= _duration.inSeconds - 2) {
           _next();
        } else {
          debugPrint("Completion event ignored - likely early trigger or duration unknown.");
        }
      }
    });
  }

  Future<void> _loadTrack(MusicTrack track, {bool autoPlay = true}) async {
    // Avoid multiple concurrent loads
    if (_isLoading) return;

    try {
      setState(() {
        _isLoading = true;
        _position = Duration.zero;
        _duration = Duration.zero;
      });

      // Stop and Reset
      await _audioPlayer.stop();

      Source source = track.isAsset ? AssetSource(track.url) : UrlSource(track.url);

      // Set the source - this will start buffering for remote files
      await _audioPlayer.setSource(source);

      // For remote files, we might want to wait for duration to be non-zero
      // but audioplayers handles it asynchronously.

      if (autoPlay && mounted) {
        await _audioPlayer.resume();
      }
    } catch (e) {
      debugPrint("Error loading track: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.musicErrorLoading)),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _togglePlay() async {
    if (_isLoading) return;

    try {
      if (_playerState == PlayerState.playing) {
        await _audioPlayer.pause();
      } else {
        // If it was stopped/completed, resume might not work if source is gone
        // But with ReleaseMode.stop it should be fine.
        await _audioPlayer.resume();
      }
    } catch (e) {
      debugPrint("Toggle play error: $e");
    }
  }

  void _next() {
    if (_filteredTracks.isEmpty || _isLoading) return;

    int newIndex = (_currentIndex + 1) % _filteredTracks.length;
    setState(() => _currentIndex = newIndex);
    _loadTrack(_filteredTracks[newIndex]);
    AdService().showInterstitialIfReady();
  }

  void _previous() {
    if (_filteredTracks.isEmpty || _isLoading) return;

    // If we are more than 3 seconds into the track, just restart it
    if (_position.inSeconds > 3) {
      _audioPlayer.seek(Duration.zero);
      return;
    }

    int newIndex = (_currentIndex - 1 + _filteredTracks.length) % _filteredTracks.length;
    setState(() => _currentIndex = newIndex);
    _loadTrack(_filteredTracks[newIndex]);
  }

  void _startSleepTimer(int minutes) {
    _timer?.cancel();
    setState(() => _remainingMinutes = minutes);
    _timer = Timer.periodic(const Duration(minutes: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingMinutes > 1) {
        setState(() => _remainingMinutes--);
      } else {
        _audioPlayer.pause(); // Use pause instead of stop for smoother end
        timer.cancel();
        setState(() => _remainingMinutes = 0);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.musicTimerFinished),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _stateSubscription?.cancel();
    _durationSubscription?.cancel();
    _positionSubscription?.cancel();
    _completeSubscription?.cancel();
    _bufferSubscription?.cancel();
    _audioPlayer.dispose();
    _playPauseController.dispose();
    _diskRotateController.dispose();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String minutes = twoDigits(duration.inMinutes.remainder(60));
    String seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    final currentTrack = _filteredTracks.isNotEmpty ? _filteredTracks[_currentIndex] : null;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.primaryColor.withOpacity(0.08),
              AppTheme.backgroundColor,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      _buildCategoryFilter(),
                      const SizedBox(height: 24),
                      if (currentTrack != null) ...[
                        _buildMainPlayer(currentTrack),
                        const SizedBox(height: 32),
                        _buildSleepTimerOptions(),
                      ] else
                        Padding(
                          padding: const EdgeInsets.only(top: 100),
                          child: Center(child: Text(AppLocalizations.of(context)!.musicNoMelodies)),
                        ),
                      const SizedBox(height: 32),
                      _buildPlaylistView(),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
              const BannerAdWidget(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 22, color: AppTheme.textPrimary),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  AppLocalizations.of(context)!.musicRelaxingTitle,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                    letterSpacing: -0.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (_remainingMinutes > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      AppLocalizations.of(context)!.musicClosingIn(_remainingMinutes),
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          _categoryChip(null, AppLocalizations.of(context)!.musicCatAll),
          _categoryChip(MusicCategory.piano, AppLocalizations.of(context)!.musicCatPiano),
          _categoryChip(MusicCategory.sleep, AppLocalizations.of(context)!.musicCatSleep),
          _categoryChip(MusicCategory.nature, AppLocalizations.of(context)!.musicCatNature),
          _categoryChip(MusicCategory.lullaby, AppLocalizations.of(context)!.musicCatLullaby),
        ],
      ),
    );
  }

  Widget _categoryChip(MusicCategory? category, String label) {
    final isSelected = _selectedCategory == category;
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: GestureDetector(
        onTap: () {
          if (_isLoading) return;
          setState(() {
            _selectedCategory = category;
            _currentIndex = 0;
          });
          if (_filteredTracks.isNotEmpty) {
            _loadTrack(_filteredTracks[_currentIndex]);
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primaryColor : Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: isSelected ? [
              BoxShadow(
                color: AppTheme.primaryColor.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 4),
              )
            ] : [AppTheme.softShadow],
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : AppTheme.textSecondary,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
              fontSize: 14,
            ),
            maxLines: 1,
          ),
        ),
      ),
    );
  }

  Widget _buildMainPlayer(MusicTrack track) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            // Outer glow
            Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.primaryColor.withOpacity(0.15),
                    AppTheme.primaryColor.withOpacity(0.0),
                  ],
                ),
              ),
            ),
            // Rotating disk
            RotationTransition(
              turns: _diskRotateController,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryColor.withOpacity(0.1),
                      blurRadius: 20,
                      spreadRadius: 2,
                    )
                  ],
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.white, Color(0xFFF8F9FA)],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.primaryColor.withOpacity(0.05),
                      border: Border.all(color: AppTheme.primaryColor.withOpacity(0.1), width: 1),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.music_note_rounded,
                        size: 70,
                        color: AppTheme.primaryColor.withOpacity(0.8),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Loading indicator
            if (_isLoading)
              const SizedBox(
                width: 210,
                height: 210,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
                ),
              ),
          ],
        ),
        const SizedBox(height: 32),
        _buildTrackInfo(track),
        const SizedBox(height: 24),
        _buildSlider(),
        const SizedBox(height: 24),
        _buildControls(),
        const SizedBox(height: 24),
        _buildVolumeControl(),
      ],
    );
  }

  String _trackTitle(MusicTrack track) {
    final l10n = AppLocalizations.of(context)!;
    switch (track.id) {
      case 'amb1': return l10n.musicTrack1Title;
      case 'pno1': return l10n.musicTrack2Title;
      case 'lul1': return l10n.musicTrack3Title;
      case 'nat1': return l10n.musicTrack4Title;
      case 'med1': return l10n.musicTrack5Title;
      case 'pno2': return l10n.musicTrack6Title;
      default: return track.title;
    }
  }

  String _trackSubtitle(MusicTrack track) {
    final l10n = AppLocalizations.of(context)!;
    switch (track.id) {
      case 'amb1': return l10n.musicTrack1Sub;
      case 'pno1': return l10n.musicTrack2Sub;
      case 'lul1': return l10n.musicTrack3Sub;
      case 'nat1': return l10n.musicTrack4Sub;
      case 'med1': return l10n.musicTrack5Sub;
      case 'pno2': return l10n.musicTrack6Sub;
      default: return track.subtitle;
    }
  }

  Widget _buildTrackInfo(MusicTrack track) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        children: [
          Text(
            _trackTitle(track),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: AppTheme.textPrimary,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _trackSubtitle(track),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 15,
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlider() {
    double currentPos = _position.inSeconds.toDouble();
    double totalDur = _duration.inSeconds.toDouble();

    // Safety check for slider values
    if (totalDur <= 0) totalDur = 1.0;
    if (currentPos > totalDur) currentPos = totalDur;
    if (currentPos < 0) currentPos = 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Column(
        children: [
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
              activeTrackColor: AppTheme.primaryColor,
              inactiveTrackColor: AppTheme.primaryColor.withOpacity(0.1),
              thumbColor: AppTheme.primaryColor,
              overlayColor: AppTheme.primaryColor.withOpacity(0.2),
            ),
            child: Slider(
              value: currentPos,
              max: totalDur,
              onChanged: (value) {
                setState(() {
                  _isDragging = true;
                  _position = Duration(seconds: value.toInt());
                });
              },
              onChangeEnd: (value) async {
                await _audioPlayer.seek(Duration(seconds: value.toInt()));
                setState(() => _isDragging = false);
                if (_playerState != PlayerState.playing) {
                  await _audioPlayer.resume();
                }
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatDuration(_position),
                  style: const TextStyle(fontSize: 12, color: AppTheme.textTertiary, fontWeight: FontWeight.w700)
                ),
                Text(
                  _formatDuration(_duration),
                  style: const TextStyle(fontSize: 12, color: AppTheme.textTertiary, fontWeight: FontWeight.w700)
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVolumeControl() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 60),
      child: Row(
        children: [
          Icon(Icons.volume_mute_rounded, size: 18, color: AppTheme.textTertiary.withOpacity(0.6)),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 2,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 4),
                activeTrackColor: AppTheme.primaryColor.withOpacity(0.4),
                inactiveTrackColor: AppTheme.primaryColor.withOpacity(0.05),
                thumbColor: AppTheme.primaryColor.withOpacity(0.6),
              ),
              child: Slider(
                value: _volume,
                onChanged: (val) {
                  setState(() => _volume = val);
                  _audioPlayer.setVolume(val);
                },
              ),
            ),
          ),
          Icon(Icons.volume_up_rounded, size: 18, color: AppTheme.textTertiary.withOpacity(0.6)),
        ],
      ),
    );
  }

  Widget _buildControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.skip_previous_rounded, size: 40),
          onPressed: _isLoading ? null : _previous,
          color: AppTheme.textPrimary,
          padding: EdgeInsets.zero,
        ),
        const SizedBox(width: 24),
        GestureDetector(
          onTap: _togglePlay,
          child: Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                )
              ],
            ),
            child: Center(
              child: _isLoading
                ? const SizedBox(width: 30, height: 30, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                : AnimatedIcon(
                    icon: AnimatedIcons.play_pause,
                    progress: _playPauseController,
                    color: Colors.white,
                    size: 36,
                  ),
            ),
          ),
        ),
        const SizedBox(width: 24),
        IconButton(
          icon: const Icon(Icons.skip_next_rounded, size: 40),
          onPressed: _isLoading ? null : _next,
          color: AppTheme.textPrimary,
          padding: EdgeInsets.zero,
        ),
      ],
    );
  }

  Widget _buildSleepTimerOptions() {
    return Column(
      children: [
        Text(
          AppLocalizations.of(context)!.musicSleepTimer,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: AppTheme.textTertiary.withOpacity(0.8),
            letterSpacing: 1.2
          ),
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [15, 30, 45, 60].map((mins) {
              final isCurrent = _remainingMinutes == mins;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: InkWell(
                  onTap: () => _startSleepTimer(mins),
                  borderRadius: BorderRadius.circular(15),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: isCurrent ? AppTheme.primaryColor : Colors.white,
                      border: Border.all(
                        color: isCurrent ? AppTheme.primaryColor : AppTheme.textTertiary.withOpacity(0.1)
                      ),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: isCurrent ? [
                        BoxShadow(color: AppTheme.primaryColor.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 2))
                      ] : [],
                    ),
                    child: Text(
                      "$mins m",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isCurrent ? Colors.white : AppTheme.textSecondary,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildPlaylistView() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  AppLocalizations.of(context)!.musicPremiumCollection,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.textPrimary,
                    letterSpacing: 0.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  AppLocalizations.of(context)!.musicMelodiesCount(_filteredTracks.length),
                  style: const TextStyle(fontSize: 11, color: AppTheme.primaryColor, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _filteredTracks.length,
            itemBuilder: (context, index) {
              final track = _filteredTracks[index];
              final isSelected = _currentIndex == index;
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : Colors.white.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isSelected ? AppTheme.primaryColor.withOpacity(0.2) : Colors.transparent,
                    width: 1.5,
                  ),
                  boxShadow: isSelected ? [
                    BoxShadow(
                      color: AppTheme.primaryColor.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ] : [],
                ),
                child: Material(
                  type: MaterialType.transparency,
                  borderRadius: BorderRadius.circular(18),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isSelected ? AppTheme.primaryColor : AppTheme.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isSelected ? Icons.equalizer_rounded : Icons.play_arrow_rounded,
                      color: isSelected ? Colors.white : AppTheme.primaryColor,
                      size: 24,
                    ),
                  ),
                  title: Text(
                    _trackTitle(track),
                    style: TextStyle(
                      fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
                      fontSize: 15,
                      color: isSelected ? AppTheme.primaryColor : AppTheme.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    _trackSubtitle(track),
                    style: TextStyle(
                      fontSize: 12,
                      color: isSelected ? AppTheme.primaryColor.withOpacity(0.7) : AppTheme.textSecondary,
                      fontWeight: FontWeight.w500
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: isSelected ?
                    const Icon(Icons.volume_up_rounded, color: AppTheme.primaryColor, size: 20) :
                    Icon(Icons.arrow_forward_ios_rounded, size: 12, color: AppTheme.textTertiary.withOpacity(0.5)),
                  onTap: () {
                    if (_isLoading) return;
                    if (isSelected) {
                      _togglePlay();
                    } else {
                      setState(() => _currentIndex = index);
                      _loadTrack(track);
                    }
                  },
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
