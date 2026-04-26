import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../providers/music_provider.dart';
import '../models/song_model.dart';
import 'player_screen.dart';
import '../theme.dart';

class LinkImportScreen extends StatefulWidget {
  const LinkImportScreen({super.key});

  @override
  State<LinkImportScreen> createState() => _LinkImportScreenState();
}

class _LinkImportScreenState extends State<LinkImportScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _urlController = TextEditingController();
  String? _videoId;
  String? _activeUrl;
  bool _isLoading = false;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnimation =
        CurvedAnimation(parent: _fadeController, curve: Curves.easeOutCubic);
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  void _processUrl() {
    setState(() {
      _activeUrl = _urlController.text.trim();
      if (_activeUrl!.isNotEmpty) {
        _videoId = YoutubePlayer.convertUrlToId(_activeUrl!);
        _fadeController.reset();
        _fadeController.forward();
      } else {
        _activeUrl = null;
        _videoId = null;
      }
    });
  }

  void _playStream() async {
    if (_videoId != null) {
      final song = SongModel(
        id: _videoId!,
        title: "YouTube Audio • Stream",
        url: _activeUrl!,
        thumbnail: "https://img.youtube.com/vi/$_videoId/hqdefault.jpg",
        duration: "Live",
        isOffline: false,
      );

      final provider = Provider.of<MusicProvider>(context, listen: false);
      // Wait for playlist save then instantly launch player
      await provider.saveToOnlinePlaylist(song);
      provider.playSong(song);

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PlayerScreen()),
        );
      }
    } else {
      _showSnackBar('Streaming is currently only supported for YouTube links.',
          isError: true);
    }
  }

  void _downloadAudio() async {
    if (_activeUrl != null) {
      setState(() => _isLoading = true);
      final isYouTube = _videoId != null;

      final song = SongModel(
        id: isYouTube
            ? _videoId!
            : DateTime.now().millisecondsSinceEpoch.toString(),
        title: isYouTube ? "YouTube Track" : "Imported Cloud Track",
        url: _activeUrl!,
        thumbnail: isYouTube
            ? "https://img.youtube.com/vi/$_videoId/hqdefault.jpg"
            : "",
        duration: "Unknown",
        isOffline: true,
      );

      await Provider.of<MusicProvider>(context, listen: false)
          .saveToOffline(song);

      if (mounted) {
        setState(() => _isLoading = false);
        _showSnackBar('Download complete! Added to offline library.',
            isError: false);
      }
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(isError ? Icons.error_outline : Icons.check_circle_outline,
                color: Colors.white, size: 24.sp),
            SizedBox(width: 12.w),
            Expanded(
                child: Text(message,
                    style: TextStyle(color: Colors.white, fontSize: 14.sp))),
          ],
        ),
        backgroundColor: isError ? AppTheme.primaryDark : AppTheme.secondary,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(bottom: 120.h, left: 16.w, right: 16.w),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 10,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent, // Uses AppTheme.background wrapper
      body: CustomScrollView(
        slivers: [
          // Dynamic App Bar
          SliverAppBar(
            expandedHeight: 140.h,
            floating: true,
            pinned: true,
            backgroundColor: AppTheme.background,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: EdgeInsets.only(left: 24.w, bottom: 16.h),
              title: Text(
                'Add & Play',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w800,
                  fontSize: 28.sp,
                  letterSpacing: -0.5,
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.secondary.withOpacity(0.15),
                      AppTheme.background,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Positioned(
                  right: -20,
                  top: -20,
                  child: Icon(Icons.cloud_sync,
                      size: 140.sp, color: AppTheme.primary.withOpacity(0.05)),
                ),
              ),
            ),
          ),

          // Main Content
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: _buildCloudPlayerBlock(),
            ),
          ),

          // Header for Playlist
          SliverPadding(
            padding: EdgeInsets.fromLTRB(24.w, 40.h, 24.w, 16.h),
            sliver: SliverToBoxAdapter(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Stream History',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.textPrimary,
                      letterSpacing: 0.5,
                    ),
                  ),
                  Icon(Icons.history_toggle_off,
                      color: AppTheme.textSecondary, size: 24.sp),
                ],
              ),
            ),
          ),

          // Online Playlist
          _buildOnlinePlaylist(),

          SliverToBoxAdapter(child: SizedBox(height: 120.h)),
        ],
      ),
    );
  }

  Widget _buildCloudPlayerBlock() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 8.h),
      child: Container(
        padding: EdgeInsets.all(24.w),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppTheme.surface,
              AppTheme.surface.withOpacity(0.5),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primary.withOpacity(0.05),
              blurRadius: 30,
              offset: const Offset(0, 15),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 5),
            )
          ],
          border: Border.all(color: Colors.white.withOpacity(0.08), width: 1.5),
        ),
        child: Column(
          children: [
            // Preview Window
            if (_activeUrl != null)
              _buildActivePreview()
            else
              _buildEmptyPreview(),

            // Link Input Field Segment
            Container(
              decoration: BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: TextField(
                controller: _urlController,
                style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 16.sp),
                decoration: InputDecoration(
                  hintText: 'Paste YouTube URL...',
                  hintStyle: TextStyle(
                      color: AppTheme.textSecondary.withOpacity(0.7),
                      fontSize: 15.sp),
                  prefixIcon: Icon(Icons.link_rounded,
                      color: AppTheme.secondary, size: 24.sp),
                  suffixIcon: _urlController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear,
                              color: AppTheme.textSecondary, size: 20.sp),
                          onPressed: () {
                            _urlController.clear();
                            _processUrl();
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide.none),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
                ),
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _processUrl(),
              ),
            ),

            if (_activeUrl == null) ...[
              SizedBox(height: 16.h),
              SizedBox(
                width: double.infinity,
                height: 54.h,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    elevation: 8,
                    shadowColor: AppTheme.primary.withOpacity(0.5),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: _urlController.text.isEmpty ? null : _processUrl,
                  child: Text("Process Link",
                      style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                ),
              )
            ],

            // Action Controls
            if (_activeUrl != null) ...[
              SizedBox(height: 24.h),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Container(
                      height: 56.h,
                      decoration: BoxDecoration(
                        gradient: AppTheme.redBlueGradient,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: AppTheme.glowShadow,
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: _playStream,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.play_arrow_rounded,
                                  size: 28.sp, color: Colors.white),
                              SizedBox(width: 8.w),
                              Text('Stream Now',
                                  style: TextStyle(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 56.h,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                              color: AppTheme.secondaryAccent.withOpacity(0.5),
                              width: 1.5),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                          backgroundColor: AppTheme.surface.withOpacity(0.5),
                        ),
                        onPressed: _isLoading ? null : _downloadAudio,
                        icon: _isLoading
                            ? SizedBox(
                                width: 20.sp,
                                height: 20.sp,
                                child: const CircularProgressIndicator(
                                    color: AppTheme.secondaryAccent,
                                    strokeWidth: 2))
                            : Icon(Icons.download_rounded,
                                size: 20.sp, color: AppTheme.secondaryAccent),
                        label: Text(_isLoading ? 'Saving...' : 'Save',
                            style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.secondaryAccent)),
                      ),
                    ),
                  ),
                ],
              )
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyPreview() {
    return Container(
      height: 180.h,
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 24.h),
      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.primary.withOpacity(0.2), width: 1),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: -20,
            right: -10,
            child:
                Icon(Icons.graphic_eq, size: 100.sp, color: AppTheme.surface),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                        color: AppTheme.primary.withOpacity(0.2),
                        blurRadius: 20)
                  ],
                ),
                child: Icon(Icons.cloud_upload_rounded,
                    size: 40.sp, color: AppTheme.secondary),
              ),
              SizedBox(height: 16.h),
              Text(
                "Ready to Stream",
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                "Paste a compatible platform link below",
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActivePreview() {
    return Hero(
      tag: 'thumbnail_${_videoId ?? "generic"}',
      child: Container(
        height: 200.h,
        width: double.infinity,
        margin: EdgeInsets.only(bottom: 24.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primary.withOpacity(0.4),
              blurRadius: 30,
              offset: const Offset(0, 15),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (_videoId != null)
                Image.network(
                  "https://img.youtube.com/vi/$_videoId/hqdefault.jpg",
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      Container(color: AppTheme.surface),
                )
              else
                Container(color: AppTheme.surface),

              // Gradient Overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      AppTheme.background.withOpacity(0.9),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.3, 1.0],
                  ),
                ),
              ),

              // Glass Play Button
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(50),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.2),
                        border: Border.all(
                            color: Colors.white.withOpacity(0.4), width: 1.5),
                      ),
                      child: Icon(Icons.play_arrow_rounded,
                          color: Colors.white, size: 48.sp),
                    ),
                  ),
                ),
              ),

              // Track ID indicator
              Positioned(
                left: 16.w,
                bottom: 16.h,
                child: Row(
                  children: [
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                          color: AppTheme.primary,
                          borderRadius: BorderRadius.circular(4)),
                      child: Text("LIVE",
                          style: TextStyle(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                    ),
                    SizedBox(width: 8.w),
                    Text("Stream Detected",
                        style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white)),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOnlinePlaylist() {
    final musicProvider = Provider.of<MusicProvider>(context);
    final history = musicProvider.onlinePlaylist;

    if (history.isEmpty) {
      return SliverToBoxAdapter(
        child: Center(
          child: Padding(
            padding: EdgeInsets.only(top: 40.h, bottom: 40.h),
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.all(24.w),
                  decoration: BoxDecoration(
                    color: AppTheme.surface.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.history_rounded,
                      size: 60.sp,
                      color: AppTheme.textSecondary.withOpacity(0.3)),
                ),
                SizedBox(height: 24.h),
                Text("No Stream History",
                    style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold)),
                SizedBox(height: 8.h),
                Text("Your recent cloud tracks will appear here.",
                    style: TextStyle(
                        color: AppTheme.textSecondary, fontSize: 14.sp)),
              ],
            ),
          ),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final song = history[index];
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 8.h),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  musicProvider.playSong(song);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PlayerScreen()),
                  );
                },
                child: Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.04)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: Row(
                    children: [
                      // Thumbnail
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Image.network(
                              song.thumbnail,
                              width: 70.w,
                              height: 70.w,
                              fit: BoxFit.cover,
                              errorBuilder: (c, e, s) => Container(
                                width: 70.w,
                                height: 70.w,
                                color: AppTheme.background,
                                child: Icon(Icons.music_note,
                                    color: AppTheme.secondaryAccent),
                              ),
                            ),
                            Container(
                              width: 70.w,
                              height: 70.w,
                              color: Colors.black.withOpacity(0.3),
                            ),
                            Icon(Icons.play_arrow_rounded,
                                color: Colors.white, size: 32.sp),
                          ],
                        ),
                      ),
                      SizedBox(width: 16.w),

                      // Song Details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              song.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16.sp),
                            ),
                            SizedBox(height: 6.h),
                            Row(
                              children: [
                                Icon(Icons.cloud_done,
                                    color: AppTheme.secondary, size: 14.sp),
                                SizedBox(width: 6.w),
                                Text(
                                  "Cloud Stream",
                                  style: TextStyle(
                                      color: AppTheme.textSecondary,
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Action Icon
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8.w),
                        child: Icon(Icons.more_vert_rounded,
                            color: AppTheme.textSecondary, size: 24.sp),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
        childCount: history.length,
      ),
    );
  }
}
