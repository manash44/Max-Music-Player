import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/song_model.dart';
import '../services/download_service.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';
import 'package:on_audio_query/on_audio_query.dart' as audio_query;
import 'package:permission_handler/permission_handler.dart';

class MusicProvider with ChangeNotifier {
  final AudioPlayer _audioPlayer = AudioPlayer();

  List<SongModel> _offlineLibrary = [];
  List<SongModel> _deviceLibrary = [];
  final List<SongModel> _currentPlaylist = [];
  List<SongModel> _onlinePlaylist = [];
  SongModel? _currentSong;
  bool _isPlaying = false;
  Duration _currentPosition = Duration.zero;
  Duration _totalDuration = Duration.zero;

  // YouTube extractor for streaming
  final YoutubeExplode _yt = YoutubeExplode();

  List<SongModel> get offlineLibrary => _offlineLibrary;
  List<SongModel> get deviceLibrary => _deviceLibrary;
  List<SongModel> get currentPlaylist => _currentPlaylist;
  List<SongModel> get onlinePlaylist => _onlinePlaylist;
  SongModel? get currentSong => _currentSong;
  bool get isPlaying => _isPlaying;
  Duration get currentPosition => _currentPosition;
  Duration get totalDuration => _totalDuration;

  MusicProvider() {
    _initAudioPlayer();
    _loadOfflineLibrary();
    _loadOnlinePlaylist();
  }

  final audio_query.OnAudioQuery _audioQuery = audio_query.OnAudioQuery();

  Future<void> scanDeviceAudio() async {
    // Android 13+ requires audio permission specifically.
    // Older Androids require storage permission.
    bool hasPermission = false;

    // Try requesting both
    if (await Permission.audio.request().isGranted) {
      hasPermission = true;
    } else if (await Permission.storage.request().isGranted) {
      hasPermission = true;
    } else {
      // Fallback
      hasPermission = await _audioQuery.permissionsRequest();
    }

    if (!hasPermission) {
      print("System rejected audio or storage permissions.");
      return;
    }

    List<audio_query.SongModel> songs = await _audioQuery.querySongs(
      sortType: null,
      orderType: audio_query.OrderType.ASC_OR_SMALLER,
      uriType: audio_query.UriType.EXTERNAL,
      ignoreCase: true,
    );

    _deviceLibrary = songs.map((s) {
      return SongModel(
        id: s.id.toString(),
        title: s.title,
        url: s.data, // local path
        thumbnail: '', // Needs local placeholder
        duration:
            '${(s.duration ?? 0) ~/ 60000}:${(((s.duration ?? 0) % 60000) ~/ 1000).toString().padLeft(2, '0')}',
        isOffline: true,
      );
    }).toList();
    notifyListeners();
  }

  void _initAudioPlayer() {
    _audioPlayer.playerStateStream.listen((state) {
      _isPlaying = state.playing;
      notifyListeners();
    });

    _audioPlayer.positionStream.listen((position) {
      _currentPosition = position;
      notifyListeners();
    });

    _audioPlayer.durationStream.listen((duration) {
      if (duration != null) {
        _totalDuration = duration;
        notifyListeners();
      }
    });
  }

  Future<void> _loadOfflineLibrary() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString('offline_library');
    if (data != null) {
      final List<dynamic> jsonList = jsonDecode(data);
      _offlineLibrary = jsonList.map((e) => SongModel.fromJson(e)).toList();
      notifyListeners();
    }
  }

  Future<void> _loadOnlinePlaylist() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString('online_playlist');
    if (data != null) {
      final List<dynamic> jsonList = jsonDecode(data);
      _onlinePlaylist = jsonList.map((e) => SongModel.fromJson(e)).toList();
      notifyListeners();
    }
  }

  Future<void> saveToOnlinePlaylist(SongModel song) async {
    // Avoid exact duplicates
    if (!_onlinePlaylist.any((s) => s.id == song.id)) {
      _onlinePlaylist.insert(0, song); // Add to top

      final prefs = await SharedPreferences.getInstance();
      final String encodedData =
          jsonEncode(_onlinePlaylist.map((e) => e.toJson()).toList());
      await prefs.setString('online_playlist', encodedData);

      notifyListeners();
    }
  }

  Future<void> saveToOffline(SongModel song) async {
    // 1. Download file via service
    final String? localPath =
        await DownloadService.downloadAudio(song.url, song.title);

    if (localPath != null) {
      // 2. Clone the song model and update url to be localPath and set isOffline=true
      final downloadedSong = SongModel(
        id: song.id,
        title: song.title,
        url: localPath,
        thumbnail: song.thumbnail,
        duration: song.duration,
        isOffline: true,
      );

      // 3. Save to state and SharedPrefs
      _offlineLibrary.add(downloadedSong);

      final prefs = await SharedPreferences.getInstance();
      final String encodedData =
          jsonEncode(_offlineLibrary.map((e) => e.toJson()).toList());
      await prefs.setString('offline_library', encodedData);

      notifyListeners();
    } else {
      print("Download failed, not added to library.");
    }
  }

  Future<void> playSong(SongModel song) async {
    _currentSong = song;
    notifyListeners();

    if (song.isOffline) {
      // Local play
      final mediaItem = MediaItem(
        id: song.id,
        album: "MAX player",
        title: song.title,
        artUri: Uri.parse(song.thumbnail.startsWith('http')
            ? song.thumbnail
            : "https://via.placeholder.com/150"),
      );

      // Handle correct URI creation for local paths or content URIs
      final uri = (song.url.startsWith('http') || song.url.startsWith('content://'))
          ? Uri.parse(song.url)
          : Uri.file(song.url);

      final audioSource = AudioSource.uri(
        uri,
        tag: mediaItem,
      );

      await _audioPlayer.setAudioSource(audioSource);
      _audioPlayer.play();
    } else {
      // YouTube Streaming logic
      try {
        final videoId = VideoId(song.url);
        final manifest = await _yt.videos.streamsClient.getManifest(videoId);
        final streamInfo = manifest.audioOnly.withHighestBitrate();
        
        final mediaItem = MediaItem(
          id: song.id,
          album: "MAX player",
          title: song.title,
          artUri: Uri.parse(song.thumbnail.startsWith('http')
              ? song.thumbnail
              : "https://via.placeholder.com/150"),
        );

        final audioSource = AudioSource.uri(
          Uri.parse(streamInfo.url.toString()),
          tag: mediaItem,
        );

        await _audioPlayer.setAudioSource(audioSource);
        _audioPlayer.play();
      } catch (e) {
        print("Error playing youtube stream: \$e");
      }
    }
  }

  void togglePlayPause() {
    if (_isPlaying) {
      _audioPlayer.pause();
    } else {
      _audioPlayer.play();
    }
  }

  void seek(Duration position) {
    _audioPlayer.seek(position);
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _yt.close();
    super.dispose();
  }
}
