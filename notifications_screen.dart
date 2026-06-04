import 'package:flutter/material.dart';
import '../services/notifications_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<Map<String, dynamic>> _notifications = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    final notifications = await NotificationsService.getNotifications();
    if (mounted) {
      setState(() {
        _notifications = notifications;
        _loading = false;
      });
    }
  }

  IconData _getIcon(String? type) {
    switch (type) {
      case 'book': return Icons.book;
      case 'event': return Icons.event;
      case 'chat': return Icons.chat;
      case 'club': return Icons.groups;
      default: return Icons.notifications;
    }
  }

  Color _getIconColor(String? type) {
    switch (type) {
      case 'book': return Colors.blue;
      case 'event': return Colors.orange;
      case 'chat': return Colors.green;
      case 'club': return Colors.purple;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        centerTitle: true,
        actions: [
          if (_notifications.any((n) => n['is_read'] == false))
            TextButton(
              onPressed: () async {
                await NotificationsService.markAllAsRead();
                _loadNotifications();
              },
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _notifications.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.notifications_none,
                size: 64,
                color: theme.colorScheme.outline),
            const SizedBox(height: 16),
            const Text('No notifications yet'),
          ],
        ),
      )
          : ListView.builder(
        itemCount: _notifications.length,
        itemBuilder: (ctx, i) {
          final notif = _notifications[i];
          final isUnread = notif['is_read'] == false;

          return Container(
            color: isUnread
                ? theme.colorScheme.primaryContainer
                .withOpacity(0.3)
                : null,
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: _getIconColor(notif['type'])
                    .withOpacity(0.1),
                child: Icon(
                  _getIcon(notif['type']),
                  color: _getIconColor(notif['type']),
                ),
              ),
              title: Text(
                notif['title'] ?? '',
                style: TextStyle(
                  fontWeight: isUnread
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              ),
              subtitle: Text(notif['body'] ?? ''),
              trailing: isUnread
                  ? Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  shape: BoxShape.circle,
                ),
              )
                  : null,
              onTap: () async {
                await NotificationsService.markAsRead(
                    notif['id']);
                _loadNotifications();
              },
            ),
          );
        },
      ),
    );
  }
}