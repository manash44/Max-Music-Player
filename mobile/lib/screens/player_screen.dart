import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../providers/music_provider.dart';
import '../theme.dart';

class PlayerScreen extends StatelessWidget {
  const PlayerScreen({super.key});

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "${duration.inHours > 0 ? '${twoDigits(duration.inHours)}:' : ''}$twoDigitMinutes:$twoDigitSeconds";
  }

  @override
  Widget build(BuildContext context) {
    final musicProvider = Provider.of<MusicProvider>(context);
    final song = musicProvider.currentSong;

    if (song == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Now Playing')),
        body: const Center(
          child: Text(
            'No track active',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 18),
          ),
        ),
      );
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Now Playing',
            style: TextStyle(fontWeight: FontWeight.w600)),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_border),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {},
          ),
        ],
      ),
      body: Stack(
        children: [
          // Dynamic Background Blur Effect
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: NetworkImage(song.thumbnail),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                  AppTheme.background
                      .withOpacity(0.9), // Deep Navy dark overlay
                  BlendMode.darken,
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
              child: Container(
                color:
                    AppTheme.background.withOpacity(0.6), // Glassmorphism layer
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 32.0, vertical: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Massive Main Album Art with Heavy Shadows
                  Hero(
                    tag: 'thumbnail_${song.id}',
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.5),
                            blurRadius: 40,
                            offset: const Offset(0, 20),
                          ),
                          BoxShadow(
                            color: AppTheme.primary.withOpacity(0.15),
                            blurRadius: 30,
                            spreadRadius: -10,
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(32),
                        child: song.thumbnail.startsWith('http')
                            ? Image.network(
                                song.thumbnail,
                                width: double.infinity,
                                height: 320,
                                fit: BoxFit.cover,
                                errorBuilder: (c, e, s) => Container(
                                  width: double.infinity,
                                  height: 320,
                                  color: AppTheme.surface,
                                  child: const Icon(Icons.music_note,
                                      size: 100, color: Colors.white),
                                ),
                              )
                            : Container(
                                width: double.infinity,
                                height: 320,
                                color: AppTheme.surface,
                                child: const Icon(Icons.music_note,
                                    size: 100, color: Colors.white),
                              ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 48),

                  // Song Title & Data
                  Text(
                    song.title,
                    style: TextStyle(
                      fontSize: 26.sp,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.surface.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: Text(
                      song.isOffline
                          ? "Offline High-Res Audio"
                          : "YouTube Cloud Stream",
                      style: TextStyle(
                        fontSize: 14,
                        color: song.isOffline
                            ? AppTheme.primary
                            : AppTheme.secondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),

                  const SizedBox(height: 36),

                  // Modern Progress Slider
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 6.0,
                      activeTrackColor: AppTheme.primary,
                      inactiveTrackColor: Colors.white.withOpacity(0.1),
                      thumbColor: Colors.white,
                      overlayColor: AppTheme.primary.withOpacity(0.2),
                      thumbShape:
                          const RoundSliderThumbShape(enabledThumbRadius: 8),
                      overlayShape:
                          const RoundSliderOverlayShape(overlayRadius: 20),
                    ),
                    child: Slider(
                      min: 0,
                      max: musicProvider.totalDuration.inMilliseconds
                                  .toDouble() >
                              0
                          ? musicProvider.totalDuration.inMilliseconds
                              .toDouble()
                          : 1.0,
                      value: musicProvider.currentPosition.inMilliseconds
                          .toDouble()
                          .clamp(
                              0.0,
                              musicProvider.totalDuration.inMilliseconds
                                          .toDouble() >
                                      0
                                  ? musicProvider.totalDuration.inMilliseconds
                                      .toDouble()
                                  : 1.0),
                      onChanged: (value) {
                        musicProvider
                            .seek(Duration(milliseconds: value.toInt()));
                      },
                    ),
                  ),

                  // Timestamps
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_formatDuration(musicProvider.currentPosition),
                            style: const TextStyle(
                                color: Colors.white70,
                                fontWeight: FontWeight.w600)),
                        Text(_formatDuration(musicProvider.totalDuration),
                            style: const TextStyle(
                                color: Colors.white70,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Playback Controls UI
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.shuffle, size: 28),
                        color: Colors.white54,
                        onPressed: () {},
                      ),
                      IconButton(
                        icon: const Icon(Icons.skip_previous_rounded, size: 42),
                        color: Colors.white,
                        onPressed: () {},
                      ),

                      // Giant Play Button
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppTheme.redBlueGradient,
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primary.withOpacity(0.6),
                              blurRadius: 30,
                              spreadRadius: 2,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: IconButton(
                          icon: Icon(
                            musicProvider.isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            size: 48,
                            color: Colors.white,
                          ),
                          onPressed: () {
                            musicProvider.togglePlayPause();
                          },
                        ),
                      ),

                      IconButton(
                        icon: const Icon(Icons.skip_next_rounded, size: 42),
                        color: Colors.white,
                        onPressed: () {},
                      ),
                      IconButton(
                        icon: const Icon(Icons.repeat, size: 28),
                        color: Colors.white54,
                        onPressed: () {},
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
