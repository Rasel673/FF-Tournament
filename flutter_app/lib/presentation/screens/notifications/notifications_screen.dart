import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../providers/notification_provider.dart';
import '../../widgets/empty_state_view.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationProvider>().fetchNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    final notifP = context.watch<NotificationProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text(
          'NOTIFICATIONS',
          style: TextStyle(
            fontFamily: 'Rajdhani',
            fontWeight: FontWeight.w800,
            fontSize: 18,
            letterSpacing: 1.1,
          ),
        ),
      ),
      body: notifP.isLoading && notifP.notifications.isEmpty
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
              color: AppColors.primary,
              backgroundColor: AppColors.surface,
              onRefresh: () => notifP.fetchNotifications(),
              child: notifP.notifications.isEmpty
                  ? EmptyStateView(
                      icon: Icons.notifications_none,
                      title: 'No Notifications',
                      message: 'You have no new alerts. Room credentials and wallet updates will be displayed here.',
                      buttonText: 'Refresh',
                      onButtonPressed: () => notifP.fetchNotifications(),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      itemCount: notifP.notifications.length,
                      itemBuilder: (context, index) {
                        final notif = notifP.notifications[index];
                        final isUnread = !notif.isRead;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isUnread ? AppColors.surfaceLight : AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isUnread ? AppColors.primary.withOpacity(0.5) : AppColors.border.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: isUnread ? AppColors.primary.withOpacity(0.2) : AppColors.surfaceLight,
                                  shape: BoxShape.circle,
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: (notif.smallIcon != null && notif.smallIcon!.isNotEmpty)
                                    ? Image.network(
                                        notif.smallIcon!,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Icon(
                                          _getIcon(notif.type),
                                          color: isUnread ? AppColors.primary : AppColors.textSecondary,
                                          size: 20,
                                        ),
                                      )
                                    : Icon(
                                        _getIcon(notif.type),
                                        color: isUnread ? AppColors.primary : AppColors.textSecondary,
                                        size: 20,
                                      ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            notif.title,
                                            style: TextStyle(
                                              fontWeight: isUnread ? FontWeight.bold : FontWeight.w600,
                                              color: Colors.white,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          notif.timeAgo,
                                          style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      notif.message,
                                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.3),
                                    ),
                                    if (notif.largeImage != null && notif.largeImage!.isNotEmpty) ...[
                                      const SizedBox(height: 10),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: Image.network(
                                          notif.largeImage!,
                                          height: 110,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
    );
  }

  IconData _getIcon(String type) {
    switch (type.toLowerCase()) {
      case 'room_id':
      case 'tournament':
        return Icons.sports_esports;
      case 'wallet':
      case 'deposit':
      case 'withdraw':
        return Icons.account_balance_wallet;
      case 'moderator':
        return Icons.shield;
      default:
        return Icons.notifications;
    }
  }
}
