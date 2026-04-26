import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../theme.dart';
import '../providers/music_provider.dart';
import 'player_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(24.w),
        child: Column(
          children: [
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 60.w,
                    backgroundImage:
                        const NetworkImage('https://i.pravatar.cc/150?img=11'),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: EdgeInsets.all(8.w),
                      decoration: const BoxDecoration(
                        color: AppTheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.camera_alt,
                          size: 20.sp, color: Colors.white),
                    ),
                  )
                ],
              ),
            ),
            SizedBox(height: 32.h),
            _buildTextField('Full Name', 'John Doe'),
            SizedBox(height: 16.h),
            _buildTextField('Email Address', 'john.doe@example.com'),
            SizedBox(height: 16.h),
            _buildTextField('Phone Number', '+1 234 567 8900'),
            SizedBox(height: 48.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  backgroundColor: AppTheme.primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Profile updated successfully')));
                },
                child: Text('Save Changes',
                    style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String label, String placeholder) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13.sp,
                fontWeight: FontWeight.w600)),
        SizedBox(height: 8.h),
        TextField(
          controller: TextEditingController(text: placeholder),
          style: const TextStyle(color: AppTheme.textPrimary),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppTheme.surface,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none),
            contentPadding:
                EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          ),
        ),
      ],
    );
  }
}

class PremiumSubscriptionScreen extends StatelessWidget {
  const PremiumSubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Premium')),
      body: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.workspace_premium,
                size: 100.sp, color: AppTheme.primary),
            SizedBox(height: 24.h),
            Text("MAX Premium",
                style: TextStyle(
                    fontSize: 32.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            SizedBox(height: 8.h),
            Text("Unlock the ultimate listening experience",
                style:
                    TextStyle(fontSize: 16.sp, color: AppTheme.textSecondary)),
            SizedBox(height: 48.h),
            _buildFeatureRow("Unlimited offline downloads"),
            _buildFeatureRow("Extreme high-quality audio (320kbps)"),
            _buildFeatureRow("Ad-free streaming"),
            _buildFeatureRow("Exclusive advanced equalizers"),
            SizedBox(height: 48.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 18.h),
                  backgroundColor: AppTheme.primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () {},
                child: Text('Upgrade for \$9.99/mo',
                    style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureRow(String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.2), shape: BoxShape.circle),
            child: Icon(Icons.check, size: 20.sp, color: Colors.green),
          ),
          SizedBox(width: 16.w),
          Expanded(
              child: Text(text,
                  style:
                      TextStyle(fontSize: 15.sp, color: AppTheme.textPrimary))),
        ],
      ),
    );
  }
}

class AudioQualityScreen extends StatefulWidget {
  const AudioQualityScreen({super.key});

  @override
  State<AudioQualityScreen> createState() => _AudioQualityScreenState();
}

class _AudioQualityScreenState extends State<AudioQualityScreen> {
  String selectedQuality = 'high';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Audio Quality')),
      body: ListView(
        padding: EdgeInsets.all(16.w),
        children: [
          _buildQualityOption(
              'normal', 'Normal Quality', 'Best for saving data (96 kbps)'),
          _buildQualityOption(
              'high', 'High Quality', 'Standard listening (160 kbps)'),
          _buildQualityOption('extreme', 'Extreme Quality',
              'Lossless fidelity (320 kbps, uses more data)'),
        ],
      ),
    );
  }

  Widget _buildQualityOption(String value, String title, String subtitle) {
    bool isSelected = selectedQuality == value;
    return GestureDetector(
      onTap: () => setState(() => selectedQuality = value),
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        decoration: BoxDecoration(
          color:
              isSelected ? AppTheme.primary.withOpacity(0.1) : AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: isSelected
                  ? AppTheme.primary
                  : Colors.white.withOpacity(0.05)),
        ),
        child: ListTile(
          title: Text(title,
              style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 16.sp)),
          subtitle: Text(subtitle,
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 13.sp)),
          trailing: Radio<String>(
            value: value,
            groupValue: selectedQuality,
            activeColor: AppTheme.primary,
            onChanged: (val) => setState(() => selectedQuality = val!),
          ),
        ),
      ),
    );
  }
}

class SleepTimerScreen extends StatefulWidget {
  const SleepTimerScreen({super.key});

  @override
  State<SleepTimerScreen> createState() => _SleepTimerScreenState();
}

class _SleepTimerScreenState extends State<SleepTimerScreen> {
  int selectedMinutes = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sleep Timer')),
      body: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          children: [
            Icon(Icons.bedtime, size: 80.sp, color: AppTheme.secondaryAccent),
            SizedBox(height: 24.h),
            Text("Stop playback after:",
                style: TextStyle(color: AppTheme.textPrimary, fontSize: 18.sp)),
            SizedBox(height: 32.h),
            _buildTimerBadge(0, "Off"),
            _buildTimerBadge(15, "15 Minutes"),
            _buildTimerBadge(30, "30 Minutes"),
            _buildTimerBadge(45, "45 Minutes"),
            _buildTimerBadge(60, "1 Hour"),
          ],
        ),
      ),
    );
  }

  Widget _buildTimerBadge(int minutes, String label) {
    bool isSelected = selectedMinutes == minutes;
    return GestureDetector(
      onTap: () => setState(() => selectedMinutes = minutes),
      child: Container(
        width: double.infinity,
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 24.w),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.secondary : AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                    color: Colors.white)),
            if (isSelected) Icon(Icons.check, color: Colors.white, size: 20.sp),
          ],
        ),
      ),
    );
  }
}

class DownloadsScreen extends StatelessWidget {
  const DownloadsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final musicProvider = Provider.of<MusicProvider>(context);
    final offlineLibrary = musicProvider.offlineLibrary;

    return Scaffold(
      appBar: AppBar(title: const Text('Downloads')),
      body: offlineLibrary.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.download_done,
                      size: 80.sp,
                      color: AppTheme.textSecondary.withOpacity(0.5)),
                  SizedBox(height: 16.h),
                  Text("No downloaded tracks.",
                      style: TextStyle(
                          color: AppTheme.textSecondary, fontSize: 16.sp)),
                ],
              ),
            )
          : ListView.builder(
              padding: EdgeInsets.all(16.w),
              itemCount: offlineLibrary.length,
              itemBuilder: (context, index) {
                final song = offlineLibrary[index];
                return Container(
                  margin: EdgeInsets.only(bottom: 12.h),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withOpacity(0.02)),
                  ),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        song.thumbnail.isNotEmpty
                            ? song.thumbnail
                            : "https://via.placeholder.com/150",
                        width: 50.w,
                        height: 50.w,
                        fit: BoxFit.cover,
                        errorBuilder: (c, e, s) => Container(
                          width: 50.w,
                          height: 50.w,
                          color: AppTheme.background,
                          child: Icon(Icons.music_note,
                              color: AppTheme.secondary, size: 24.sp),
                        ),
                      ),
                    ),
                    title: Text(
                      song.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 15.sp),
                    ),
                    subtitle: Text("Local • ${song.duration}",
                        style: TextStyle(
                            color: AppTheme.textSecondary, fontSize: 13.sp)),
                    trailing: Icon(Icons.check_circle,
                        color: Colors.green, size: 24.sp),
                    onTap: () {
                      musicProvider.playSong(song);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const PlayerScreen()));
                    },
                  ),
                );
              },
            ),
    );
  }
}

class ClearCacheScreen extends StatelessWidget {
  const ClearCacheScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Clear Cache')),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(32.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(32.w),
                decoration: BoxDecoration(
                    color: AppTheme.surface, shape: BoxShape.circle),
                child: Icon(Icons.delete_sweep,
                    size: 80.sp, color: AppTheme.primary),
              ),
              SizedBox(height: 32.h),
              Text("234 MB",
                  style: TextStyle(
                      fontSize: 48.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
              Text("Cache memory used",
                  style: TextStyle(
                      fontSize: 16.sp, color: AppTheme.textSecondary)),
              SizedBox(height: 48.h),
              Text(
                "Clearing the cache will remove temporary files like stream chunks and thumbnails. Your downloaded songs and playlists will NOT be affected.",
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 14.sp,
                    color: AppTheme.textSecondary,
                    height: 1.5),
              ),
              SizedBox(height: 48.h),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    backgroundColor: AppTheme.primaryDark,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Cache cleared natively (0 MB)')));
                  },
                  child: Text('Clear Cache Now',
                      style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class VersionScreen extends StatelessWidget {
  const VersionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About MAX Player')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120.w,
              height: 120.w,
              decoration: BoxDecoration(
                gradient: AppTheme.redBlueGradient,
                borderRadius: BorderRadius.circular(32),
                boxShadow: AppTheme.glowShadow,
              ),
              child: Icon(Icons.play_arrow_rounded,
                  color: Colors.white, size: 80.sp),
            ),
            SizedBox(height: 32.h),
            Text("MAX player",
                style: TextStyle(
                    fontSize: 28.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            SizedBox(height: 8.h),
            Text("Version 1.0.0 (Build 12)",
                style:
                    TextStyle(fontSize: 16.sp, color: AppTheme.textSecondary)),
            SizedBox(height: 48.h),
            Text("Developed by Manash",
                style: TextStyle(fontSize: 14.sp, color: AppTheme.primary)),
            SizedBox(height: 8.h),
            Text("Premium Next-Gen Audio Experience",
                style:
                    TextStyle(fontSize: 14.sp, color: AppTheme.textSecondary)),
          ],
        ),
      ),
    );
  }
}
