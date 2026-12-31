import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bar_gradient.dart';
import '../widgets/empty_state_widget.dart';

class NotificationsScreen extends StatefulWidget {
  final Student currentUser;
  const NotificationsScreen({super.key, required this.currentUser});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<AppNotification> _notifications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    final userId = widget.currentUser.id;
    if (userId == null) return;
    final items =
        await DatabaseHelper.instance.getNotificationsForUser(userId);
    await DatabaseHelper.instance.markAllNotificationsRead(userId);
    if (!mounted) return;
    setState(() {
      _notifications = items;
      _isLoading = false;
    });
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'accepted':
        return Icons.check_circle_rounded;
      case 'rejected':
        return Icons.cancel_rounded;
      case 'completed':
        return Icons.verified_rounded;
      case 'chat':
        return Icons.chat_bubble_rounded;
      default:
        return Icons.swap_horiz_rounded;
    }
  }

  Color _colorForType(String type) {
    switch (type) {
      case 'accepted':
        return AppColors.green;
      case 'rejected':
        return AppColors.red;
      case 'completed':
        return AppColors.blue;
      case 'chat':
        return AppColors.primaryLight;
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(flexibleSpace: const AppBarGradient(), title: const Text('Notifications'), actions: [if (_notifications.isNotEmpty) IconButton(tooltip: 'Clear all', icon: const Icon(Icons.delete_sweep_outlined), onPressed: () async { final id = widget.currentUser.id; if (id != null) await DatabaseHelper.instance.clearNotifications(id); if (mounted) setState(() => _notifications.clear()); })]),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _notifications.isEmpty
              ? const EmptyStateWidget(
                  icon: Icons.notifications_none_rounded,
                  title: 'No Notifications Yet',
                  subtitle:
                      'Updates about swap requests, chat messages, acceptances, and completions will show here.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _notifications.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final n = _notifications[i];
                    final badgeColor = _colorForType(n.type);
                    return InkWell(onTap: n.requestId == null ? null : () => Navigator.pop(context, n.requestId), borderRadius: BorderRadius.circular(18), child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.border),
                        boxShadow: AppShadows.card,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 21,
                            backgroundColor: badgeColor.withAlpha(28),
                            child: Icon(_iconForType(n.type),
                                color: badgeColor, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  n.text,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textDark,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  n.time,
                                  style: const TextStyle(
                                    color: AppColors.textGrey,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ));
                  },
                ),
    );
  }
}
