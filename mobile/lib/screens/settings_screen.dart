import 'package:flutter/material.dart';
import '../theme.dart';
import 'settings_pages.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          Colors.transparent, // Uses AppTheme.background from main wrapper
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding:
            const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 120),
        children: [
          _buildSettingsSection(
            title: 'Account',
            children: [
              _buildSettingsTile(
                icon: Icons.person_outline,
                title: 'Profile',
                subtitle: 'Manage your personal information',
                context: context,
                destination: const ProfileScreen(),
                isTop: true,
              ),
              _buildDivider(),
              _buildSettingsTile(
                icon: Icons.star_outline,
                title: 'Premium Subscription',
                subtitle: 'Upgrade to listen offline',
                iconColor: AppTheme.primary,
                context: context,
                destination: const PremiumSubscriptionScreen(),
                isBottom: true,
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSettingsSection(
            title: 'Playback',
            children: [
              _buildSettingsTile(
                icon: Icons.equalizer,
                title: 'Audio Quality',
                subtitle: 'High (320 kbps)',
                context: context,
                destination: const AudioQualityScreen(),
                isTop: true,
              ),
              _buildDivider(),
              _buildSettingsTile(
                icon: Icons.av_timer,
                title: 'Sleep Timer',
                subtitle: 'Off',
                context: context,
                destination: const SleepTimerScreen(),
                isBottom: true,
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSettingsSection(
            title: 'Storage',
            children: [
              _buildSettingsTile(
                icon: Icons.download_done,
                title: 'Downloads',
                subtitle: '1.2 GB used',
                context: context,
                destination: const DownloadsScreen(),
                isTop: true,
              ),
              _buildDivider(),
              _buildSettingsTile(
                icon: Icons.delete_outline,
                title: 'Clear Cache',
                subtitle: 'Free up space (234 MB)',
                context: context,
                destination: const ClearCacheScreen(),
                isBottom: true,
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSettingsSection(
            title: 'About',
            children: [
              _buildSettingsTile(
                icon: Icons.info_outline,
                title: 'Version',
                subtitle: '1.0.0 (Build 12)',
                context: context,
                destination: const VersionScreen(),
                isTop: true,
                isBottom: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection(
      {required String title, required List<Widget> children}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16, bottom: 8),
          child: Text(
            title.toUpperCase(),
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surface.withOpacity(0.6),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.only(left: 72, right: 16),
      child: Divider(
        height: 1,
        thickness: 1,
        color: Colors.white.withOpacity(0.05),
      ),
    );
  }

  Widget _buildSettingsTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required Widget destination,
    String? subtitle,
    Color? iconColor,
    bool isTop = false,
    bool isBottom = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => destination,
            ),
          );
        },
        borderRadius: BorderRadius.vertical(
          top: isTop ? const Radius.circular(24) : Radius.zero,
          bottom: isBottom ? const Radius.circular(24) : Radius.zero,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color:
                      (iconColor ?? AppTheme.secondaryAccent).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: iconColor ?? AppTheme.secondaryAccent,
                  size: 22,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppTheme.textSecondary,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
