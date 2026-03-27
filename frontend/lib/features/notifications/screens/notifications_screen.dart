import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:turf_booking_app/core/constants/app_colors.dart';

class _Notification {
  final String id, title, body, icon;
  final bool read;
  final DateTime time;
  const _Notification({required this.id, required this.title, required this.body, required this.icon, required this.read, required this.time});
}

final _notifs = [
  _Notification(id: '1', title: 'Booking Confirmed! 🎉', body: 'Your booking at Green Arena on Mon, 27 Mar at 18:00 is confirmed.', icon: '✅', read: false, time: DateTime.now().subtract(const Duration(minutes: 10))),
  _Notification(id: '2', title: 'Slot Reminder ⏰', body: 'Your football session at Champions Court starts in 2 hours!', icon: '⏰', read: false, time: DateTime.now().subtract(const Duration(hours: 2))),
  _Notification(id: '3', title: 'Special Offer 🔥', body: 'Get 20% off on all daytime slots this weekend. Use code SPORT20.', icon: '🔥', read: true, time: DateTime.now().subtract(const Duration(days: 1))),
  _Notification(id: '4', title: 'Payment Received 💰', body: 'Payment of ₹1,180 received for booking BK001.', icon: '💰', read: true, time: DateTime.now().subtract(const Duration(days: 2))),
  _Notification(id: '5', title: 'New Venue Nearby 📍', body: 'Striker Zone has opened near you. Check it out!', icon: '📍', read: true, time: DateTime.now().subtract(const Duration(days: 5))),
];

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List<_Notification> _notifications = List.from(_notifs);

  @override
  Widget build(BuildContext context) {
    final unread = _notifications.where((n) => !n.read).length;

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        leading: BackButton(onPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/');
          }
        }),
        title: const Text('Notifications'),
        actions: [
          if (unread > 0)
            TextButton(
              onPressed: () => setState(() => _notifications.forEach((n) {})),
              child: const Text('Mark all read', style: TextStyle(fontFamily: 'Poppins', fontSize: 13, color: AppColors.primary)),
            ),
        ],
      ),
      body: _notifications.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('🔔', style: TextStyle(fontSize: 56)),
                  SizedBox(height: 12),
                  Text('No Notifications', style: TextStyle(fontFamily: 'Poppins', fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                  SizedBox(height: 6),
                  Text("You're all caught up!", style: TextStyle(fontFamily: 'Poppins', fontSize: 14, color: AppColors.textSecondary)),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _notifications.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final n = _notifications[i];
                return Dismissible(
                  key: Key(n.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: AppColors.error.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.delete_rounded, color: AppColors.error),
                  ),
                  onDismissed: (_) => setState(() => _notifications.removeAt(i)),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: n.read ? AppColors.bgCard : AppColors.primary.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: n.read ? AppColors.border : AppColors.primary.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 44, height: 44,
                          decoration: BoxDecoration(
                            color: n.read ? AppColors.bgCardElevated : AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(n.icon, style: const TextStyle(fontSize: 20)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(n.title, style: TextStyle(fontFamily: 'Poppins', fontSize: 13, fontWeight: n.read ? FontWeight.w500 : FontWeight.w700, color: AppColors.textPrimary)),
                                  ),
                                  if (!n.read)
                                    Container(
                                      width: 8, height: 8,
                                      decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(n.body, style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppColors.textSecondary, height: 1.4), maxLines: 2, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 6),
                              Text(timeago.format(n.time), style: const TextStyle(fontFamily: 'Poppins', fontSize: 11, color: AppColors.textDisabled)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

