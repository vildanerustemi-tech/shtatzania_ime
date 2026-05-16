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

class _MusicScreenState extends State<MusicScreen> {
  late AudioPlayer _audioPlayer;
  PlayerState _playerState = PlayerState.stopped;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  bool _isLoading = false;
  int _currentIndex = 0;
  double _volume = 0.7;
  MusicCategory? _selectedCategory;

  final List<MusicTrack> _allTracks = [
    const MusicTrack(
      id: 'l1',
      title: 'Ninullë e Ëmbël',
      subtitle: 'Relaks i thellë për bebin',
      category: MusicCategory.lullaby,
      url: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
      isAsset: false,
    ),
    const MusicTrack(
      id: 's1',
      title: 'Zhurmë e Bardhë',
      subtitle: 'Ideale për gjumë të qetë',
      category: MusicCategory.sleep,
      url: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
      isAsset: false,
    ),
    const MusicTrack(
      id: 'n1',
      title: 'Shiu në Pyll',
      subtitle: 'Tingujt natyralë të shiut',
      category: MusicCategory.nature,
      url: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3',
      isAsset: false,
    ),
    const MusicTrack(
      id: 'p1',
      title: 'Piano e Butë',
      subtitle: 'Melodi qetësuese pianoje',
      category: MusicCategory.piano,
      url: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3',
      isAsset: false,
    ),
    const MusicTrack(
      id: 'l2',
      title: 'Gjumë të Ëmbël',
      subtitle: 'Ninullë tradicionale',
      category: MusicCategory.lullaby,
      url: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-8.mp3',
      isAsset: false,
    ),
    const MusicTrack(
      id: 'n2',
      title: 'Oqeani i Qetë',
      subtitle: 'Valët e detit në mbrëmje',
      category: MusicCategory.nature,
      url: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-10.mp3',
      isAsset: false,
    ),
  ];

  List<MusicTrack> get _filteredTracks => _selectedCategory == null
      ? _allTracks
      : _allTracks.where((t) => t.category == _selectedCategory).toList();

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _audioPlayer.setReleaseMode(ReleaseMode.stop);
    _audioPlayer.setVolume(_volume);

    _setupAudioListeners();
    _loadTrack(_filteredTracks[_currentIndex]);
  }

  void _setupAudioListeners() {
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) setState(() => _playerState = state);
    });

    _audioPlayer.onDurationChanged.listen((d) {
      if (mounted) setState(() => _duration = d);
    });

    _audioPlayer.onPositionChanged.listen((p) {
      if (mounted) setState(() => _position = p);
    });

    _audioPlayer.onPlayerComplete.listen((_) {
      if (mounted) _next();
    });
  }

  Future<void> _loadTrack(MusicTrack track) async {
    try {
      setState(() => _isLoading = true);
      await _audioPlayer.stop();
      Source source = track.isAsset ? AssetSource(track.url) : UrlSource(track.url);
      await _audioPlayer.setSource(source);
      if (mounted) setState(() => _isLoading = false);
    } catch (e) {
      debugPrint("Error loading audio: $e");
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nuk mund të ngarkohet muzika. Provojeni përsëri.')),
        );
      }
    }
  }

  Future<void> _togglePlay() async {
    if (_playerState == PlayerState.playing) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.resume();
    }
  }

  void _stop() async {
    await _audioPlayer.stop();
    setState(() {
      _position = Duration.zero;
    });
  }

  void _next() {
    if (_filteredTracks.isEmpty) return;
    setState(() {
      _currentIndex = (_currentIndex + 1) % _filteredTracks.length;
      _position = Duration.zero;
    });
    _loadTrack(_filteredTracks[_currentIndex]).then((_) => _audioPlayer.resume());
    AdService().showInterstitialIfReady();
  }

  void _previous() {
    if (_filteredTracks.isEmpty) return;
    setState(() {
      _currentIndex = (_currentIndex - 1 + _filteredTracks.length) % _filteredTracks.length;
      _position = Duration.zero;
    });
    _loadTrack(_filteredTracks[_currentIndex]).then((_) => _audioPlayer.resume());
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "$twoDigitMinutes:$twoDigitSeconds";
  }

  @override
  Widget build(BuildContext context) {
    final currentTrack = _filteredTracks.isNotEmpty ? _filteredTracks[_currentIndex] : null;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Muzikë Qetësuese'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  _buildCategoryFilter(),
                  const SizedBox(height: 30),
                  if (currentTrack != null) ...[
                    _buildPlayerCard(),
                    const SizedBox(height: 30),
                    _buildTrackInfo(currentTrack),
                    const SizedBox(height: 20),
                    _buildSlider(),
                    const SizedBox(height: 10),
                    _buildVolumeControl(),
                    const SizedBox(height: 30),
                    _buildControls(),
                  ] else
                    const Center(child: Text("Nuk ka këngë në këtë kategori")),
                  const SizedBox(height: 40),
                  _buildPlaylistView(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
          const BannerAdWidget(),
        ],
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          _categoryChip(null, 'Të gjitha'),
          _categoryChip(MusicCategory.lullaby, 'Lullaby'),
          _categoryChip(MusicCategory.sleep, 'Sleep'),
          _categoryChip(MusicCategory.nature, 'Nature'),
          _categoryChip(MusicCategory.piano, 'Piano'),
        ],
      ),
    );
  }

  Widget _categoryChip(MusicCategory? category, String label) {
    final isSelected = _selectedCategory == category;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _selectedCategory = category;
            _currentIndex = 0;
          });
          if (_filteredTracks.isNotEmpty) {
            _loadTrack(_filteredTracks[_currentIndex]);
          }
        },
        selectedColor: AppTheme.primaryColor,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : AppTheme.textSecondary,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        showCheckmark: false,
        elevation: 0,
      ),
    );
  }

  Widget _buildPlayerCard() {
    return Container(
      width: 260,
      height: 260,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(40),
        boxShadow: [AppTheme.softShadow],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.05),
              shape: BoxShape.circle,
            ),
          ),
          Icon(
            _selectedCategory == MusicCategory.nature ? Icons.nature_people_rounded :
            _selectedCategory == MusicCategory.piano ? Icons.piano_rounded :
            Icons.child_care_rounded,
            size: 100,
            color: AppTheme.primaryColor.withOpacity(0.4),
          ),
          if (_isLoading)
            const SizedBox(
              width: 140,
              height: 140,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
        ],
      ),
    );
  }

  Widget _buildTrackInfo(MusicTrack track) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        children: [
          Text(
            track.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            track.subtitle,
            textAlign: TextAlign.center,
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Column(
        children: [
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
              activeTrackColor: AppTheme.primaryColor,
              inactiveTrackColor: AppTheme.primaryColor.withOpacity(0.1),
              thumbColor: AppTheme.primaryColor,
            ),
            child: Slider(
              value: _position.inSeconds.toDouble(),
              max: _duration.inSeconds.toDouble() > 0 ? _duration.inSeconds.toDouble() : 1.0,
              onChanged: (value) async {
                await _audioPlayer.seek(Duration(seconds: value.toInt()));
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_formatDuration(_position), style: const TextStyle(fontSize: 12, color: AppTheme.textTertiary)),
                Text(_formatDuration(_duration), style: const TextStyle(fontSize: 12, color: AppTheme.textTertiary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVolumeControl() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 50),
      child: Row(
        children: [
          const Icon(Icons.volume_mute_rounded, size: 18, color: AppTheme.textTertiary),
          Expanded(
            child: Slider(
              value: _volume,
              onChanged: (val) {
                setState(() => _volume = val);
                _audioPlayer.setVolume(val);
              },
              activeColor: AppTheme.primaryColor.withOpacity(0.5),
              inactiveColor: AppTheme.primaryColor.withOpacity(0.1),
            ),
          ),
          const Icon(Icons.volume_up_rounded, size: 18, color: AppTheme.textTertiary),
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
          onPressed: _previous,
          color: AppTheme.textPrimary,
        ),
        const SizedBox(width: 20),
        IconButton(
          icon: const Icon(Icons.stop_rounded, size: 40),
          onPressed: _stop,
          color: AppTheme.textSecondary.withOpacity(0.5),
        ),
        const SizedBox(width: 20),
        GestureDetector(
          onTap: _togglePlay,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor,
              shape: BoxShape.circle,
              boxShadow: [AppTheme.primaryShadow],
            ),
            child: Icon(
              _playerState == PlayerState.playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: Colors.white,
              size: 40,
            ),
          ),
        ),
        const SizedBox(width: 20),
        IconButton(
          icon: const Icon(Icons.skip_next_rounded, size: 40),
          onPressed: _next,
          color: AppTheme.textPrimary,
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
          const Text(
            "KOLEKSIONI QETËSUES",
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppTheme.textTertiary,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 16),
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
                  color: isSelected ? AppTheme.primaryColor.withOpacity(0.05) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected ? AppTheme.primaryColor.withOpacity(0.2) : Colors.transparent,
                  ),
                ),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isSelected ? AppTheme.primaryColor : AppTheme.backgroundColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isSelected ? Icons.graphic_eq_rounded : Icons.music_note_rounded,
                      color: isSelected ? Colors.white : AppTheme.primaryColor,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    track.title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: isSelected ? AppTheme.primaryColor : AppTheme.textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    track.subtitle,
                    style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                  ),
                  onTap: () {
                    setState(() => _currentIndex = index);
                    _loadTrack(track).then((_) => _audioPlayer.resume());
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
