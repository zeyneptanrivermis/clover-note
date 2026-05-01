import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mobile/core/theme/app_colors.dart';
import '../../../../features/notifications/presentation/pages/notifications_page.dart';
import '../../../../features/notifications/presentation/providers/notification_provider.dart';
import '../../../../features/calendar/presentation/pages/academic_calendar_page.dart';
import '../../../../features/profile/presentation/pages/profile_page.dart';
import '../../../../features/navigation/presentation/pages/main_wrapper.dart';
import '../../../../features/messaging/presentation/pages/conversations_page.dart';
import '../../../../features/messaging/presentation/providers/messaging_provider.dart';

enum AppBarAction { calendar, notifications, none }

class CustomAppBar extends ConsumerWidget implements PreferredSizeWidget {
  static const double barHeight = 68.0;
  final String title;
  final Widget? leading;
  final List<Widget>? actions;
  final AppBarAction selectedAction;
  final String? avatarUrl;

  const CustomAppBar({
    super.key,
    this.title = 'CloverNote',
    this.leading,
    this.actions,
    this.selectedAction = AppBarAction.none,
    this.avatarUrl,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final unreadCount = ref.watch(notificationControllerProvider).state.unreadCount;

    return SafeArea(
      child: Material(
        type: MaterialType.transparency,
        child: Container(
          height: 56,
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkShell.withValues(alpha: 0.94)
                      : AppColors.n0.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(
                    color: isDark
                        ? AppColors.n700
                        : AppColors.lightPrimary.withValues(alpha: 0.18),
                    width: 0.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.n950.withOpacity(0.05),
                      blurRadius: 15,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Automated Back Button or Logo
                    if (Navigator.of(context).canPop())
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.kuroGreen.withValues(alpha: 0.8)
                                : AppColors.lightPrimary.withValues(alpha: 0.06),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 16,
                            color: isDark ? AppColors.n0 : AppColors.lightPrimary,
                          ),
                        ),
                      )
                    else if (leading != null)
                      leading!
                    else
                      // Logo (LEFT)
                      GestureDetector(
                        onTap: () {
                          if (Navigator.of(context).canPop()) {
                            Navigator.popUntil(context, (route) => route.isFirst);
                          }
                          MainWrapper.globalKey.currentState?.switchToTab(0);
                        },
                        child: const Text(
                          'CloverNote',
                          style: TextStyle(
                            color: AppColors.brandPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.8,
                          ),
                        ),
                      ),
                    
                    const Spacer(),

                    // Actions (RIGHT)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (actions != null)
                          ...actions!
                        else ...[
                          _buildAppBarAction(
                            context,
                            icon: Icons.forum_outlined,
                            size: 22,
                            isSelected: false,
                            unreadCount: ref.watch(messagingProvider).totalUnread,
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const ConversationsPage(isSubPage: true),
                                ),
                              );
                            },
                            isDark: isDark,
                          ),
                          const SizedBox(width: 12),
                          _buildAppBarAction(
                            context,
                            icon: Icons.calendar_today_outlined,
                            size: 20,
                            isSelected:
                                selectedAction == AppBarAction.calendar,
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const AcademicCalendarPage(),
                                ),
                              );
                            },
                            isDark: isDark,
                          ),
                          const SizedBox(width: 12),
                          _buildAppBarAction(
                            context,
                            icon: Icons.notifications_outlined,
                            size: 22,
                            isSelected:
                                selectedAction == AppBarAction.notifications,
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const NotificationsPage(),
                                ),
                              );
                            },
                            isDark: isDark,
                            unreadCount: unreadCount,
                          ),
                          const SizedBox(width: 16),
                        ],
                        GestureDetector(
                          onTap: () {
                            if (Navigator.of(context).canPop()) {
                              Navigator.popUntil(
                                  context, (route) => route.isFirst);
                            }
                            MainWrapper.globalKey.currentState?.switchToTab(4);
                          },
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isDark
                                    ? AppColors.wineBottleGreen
                                    : AppColors.lightPrimary.withValues(alpha: 0.2),
                                width: 1,
                              ),
                              image: (avatarUrl != null &&
                                      avatarUrl!.isNotEmpty)
                                  ? DecorationImage(
                                      image: NetworkImage(avatarUrl!),
                                      fit: BoxFit.cover,
                                    )
                                  : null,
                            ),
                            child: (avatarUrl == null || avatarUrl!.isEmpty)
                                ? Icon(
                                    Icons.person,
                                    size: 18,
                                    color: isDark
                                        ? AppColors.n0.withValues(alpha: 0.4)
                                        : AppColors.lightPrimary.withValues(alpha: 0.5),
                                  )
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAppBarAction(
    BuildContext context, {
    required IconData icon,
    required double size,
    required VoidCallback onPressed,
    required bool isDark,
    bool isSelected = false,
    int unreadCount = 0,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark
                  ? AppColors.kuroGreen.withValues(alpha: 0.8)
                  : AppColors.lightPrimary.withValues(alpha: 0.1))
              : AppColors.transparent,
          shape: BoxShape.circle,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(
              icon,
              color: isDark
                  ? AppColors.n0.withValues(alpha: isSelected ? 1.0 : 0.45)
                  : (isSelected ? AppColors.brandPrimary : AppColors.n500),
              size: size,
            ),
            if (unreadCount > 0)
              Positioned(
                top: -5,
                right: -6,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  constraints: const BoxConstraints(minWidth: 16, minHeight: 14),
                  child: Text(
                    unreadCount > 99 ? '99+' : '+$unreadCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(68);
}










