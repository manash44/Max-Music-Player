import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../theme.dart';

void showNotificationsPopup(BuildContext context) {
  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss',
    barrierColor: Colors.black.withOpacity(0.6),
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (context, animation, secondaryAnimation) => const SizedBox(),
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      return ScaleTransition(
        scale: Tween<double>(begin: 0.9, end: 1.0).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutCirc),
        ),
        child: FadeTransition(
          opacity: animation,
          child: const AlertDialog(
            backgroundColor: Colors.transparent,
            contentPadding: EdgeInsets.zero,
            insetPadding: EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            content: _NotificationsPanel(),
          ),
        ),
      );
    },
  );
}

class _NotificationsPanel extends StatelessWidget {
  const _NotificationsPanel();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          width: double.infinity,
          height: 600.h,
          decoration: BoxDecoration(
            color: AppTheme.surface.withOpacity(0.85),
            borderRadius: BorderRadius.circular(32),
            border:
                Border.all(color: Colors.white.withOpacity(0.1), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 40,
                offset: const Offset(0, 20),
              )
            ],
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: EdgeInsets.fromLTRB(24.w, 24.h, 16.w, 16.h),
                decoration: BoxDecoration(
                  border: Border(
                      bottom:
                          BorderSide(color: Colors.white.withOpacity(0.05))),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(10.w),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.notifications_active_rounded,
                              color: AppTheme.primary, size: 24.sp),
                        ),
                        SizedBox(width: 16.w),
                        Text(
                          'Notifications',
                          style: TextStyle(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: Icon(Icons.close_rounded,
                          color: AppTheme.textSecondary, size: 28.sp),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Notification List
              Expanded(
                child: ListView(
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  children: [
                    _buildNotificationItem(
                      icon: Icons.new_releases_rounded,
                      color: AppTheme.secondaryAccent,
                      title: "New Album Release!",
                      message:
                          "Discover the latest tracks from The Weeknd, out now on your home screen.",
                      time: "2 mins ago",
                      isUnread: true,
                    ),
                    _buildNotificationItem(
                      icon: Icons.cloud_download_rounded,
                      color: Colors.greenAccent,
                      title: "Download Complete",
                      message:
                          "The playlist 'Chill Vibes 2026' has been successfully saved for offline listening.",
                      time: "1 hour ago",
                      isUnread: true,
                    ),
                    _buildNotificationItem(
                      icon: Icons.star_rounded,
                      color: Colors.amber,
                      title: "Premium Offer",
                      message:
                          "Get 3 months of MAX Premium for free! Tap here to redeem your code.",
                      time: "1 day ago",
                      isUnread: false,
                    ),
                    _buildNotificationItem(
                      icon: Icons.security_update_good_rounded,
                      color: AppTheme.primary,
                      title: "System Update",
                      message:
                          "MAX Player has been updated to Version 1.0.0 (Build 12). Enjoy the overhauled UI!",
                      time: "2 days ago",
                      isUnread: false,
                    ),
                  ],
                ),
              ),

              // Footer Actions
              Container(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
                decoration: BoxDecoration(
                  border: Border(
                      top: BorderSide(color: Colors.white.withOpacity(0.05))),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () {},
                      child: Text("Mark all read",
                          style: TextStyle(
                              color: AppTheme.textSecondary, fontSize: 14.sp)),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary.withOpacity(0.15),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        padding: EdgeInsets.symmetric(
                            horizontal: 24.w, vertical: 12.h),
                      ),
                      onPressed: () {},
                      child: Text("Clear All",
                          style: TextStyle(
                              color: AppTheme.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 14.sp)),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationItem({
    required IconData icon,
    required Color color,
    required String title,
    required String message,
    required String time,
    required bool isUnread,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {},
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
          color: isUnread
              ? AppTheme.primary.withOpacity(0.05)
              : Colors.transparent,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: color, size: 24.sp),
                  ),
                  if (isUnread)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        width: 12.w,
                        height: 12.w,
                        decoration: BoxDecoration(
                          color: AppTheme.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppTheme.surface, width: 2),
                        ),
                      ),
                    )
                ],
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight:
                                  isUnread ? FontWeight.w800 : FontWeight.w600,
                              color: AppTheme.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          time,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: isUnread
                                ? AppTheme.primary
                                : AppTheme.textSecondary,
                            fontWeight:
                                isUnread ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      message,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppTheme.textSecondary,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
