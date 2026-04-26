import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/music_provider.dart';
import '../theme.dart';
import 'player_screen.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Library'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {},
          )
        ],
      ),
      body: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            TabBar(
              indicatorColor: AppTheme.primary,
              labelColor: AppTheme.primary,
              unselectedLabelColor: AppTheme.textSecondary,
              tabs: const [
                Tab(text: "Downloaded"),
                Tab(text: "Device Audio"),
              ],
            ),
            const Expanded(
              child: TabBarView(
                children: [
                  _DownloadedTab(),
                  _DeviceAudioTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DownloadedTab extends StatelessWidget {
  const _DownloadedTab();

  @override
  Widget build(BuildContext context) {
    final musicProvider = Provider.of<MusicProvider>(context);
    final offlineLibrary = musicProvider.offlineLibrary;

    if (offlineLibrary.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_download_outlined,
                size: 60, color: AppTheme.textSecondary),
            const SizedBox(height: 16),
            const Text(
              "No downloaded tracks yet.",
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      itemCount: offlineLibrary.length,
      itemBuilder: (context, index) {
        final song = offlineLibrary[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.02)),
          ),
          child: ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: song.thumbnail.startsWith('http')
                  ? Image.network(
                      song.thumbnail,
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                      errorBuilder: (c, e, s) => Container(
                        width: 50,
                        height: 50,
                        color: AppTheme.background,
                        child: const Icon(Icons.music_note, color: AppTheme.secondary),
                      ),
                    )
                  : Container(
                      width: 50,
                      height: 50,
                      color: AppTheme.background,
                      child: const Icon(Icons.music_note, color: AppTheme.secondary),
                    ),
            ),
            title: Text(
              song.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: AppTheme.textPrimary, fontWeight: FontWeight.bold),
            ),
            subtitle: Text("Offline • ${song.duration}",
                style: const TextStyle(color: AppTheme.textSecondary)),
            trailing:
                const Icon(Icons.play_circle_fill, color: AppTheme.primary),
            onTap: () {
              musicProvider.playSong(song);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PlayerScreen()),
              );
            },
          ),
        );
      },
    );
  }
}

class _DeviceAudioTab extends StatelessWidget {
  const _DeviceAudioTab();

  @override
  Widget build(BuildContext context) {
    final musicProvider = Provider.of<MusicProvider>(context);
    final deviceLibrary = musicProvider.deviceLibrary;

    if (deviceLibrary.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.folder_off_outlined,
                size: 60, color: AppTheme.textSecondary),
            const SizedBox(height: 16),
            const Text(
              "No device audio found.",
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => musicProvider.scanDeviceAudio(),
              style:
                  ElevatedButton.styleFrom(backgroundColor: AppTheme.secondary),
              child: const Text("Scan Again"),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      itemCount: deviceLibrary.length,
      itemBuilder: (context, index) {
        final song = deviceLibrary[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.02)),
          ),
          child: ListTile(
            leading: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child:
                  const Icon(Icons.audiotrack, color: AppTheme.secondaryAccent),
            ),
            title: Text(
              song.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: AppTheme.textPrimary, fontWeight: FontWeight.bold),
            ),
            subtitle: Text(song.duration,
                style: const TextStyle(color: AppTheme.textSecondary)),
            trailing:
                const Icon(Icons.play_circle_outline, color: AppTheme.primary),
            onTap: () {
              musicProvider.playSong(song);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PlayerScreen()),
              );
            },
          ),
        );
      },
    );
  }
}
