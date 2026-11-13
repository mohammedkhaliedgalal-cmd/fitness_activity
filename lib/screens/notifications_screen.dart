
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  static const String _storageKey = 'fitness_notifications';

  bool _isLoading = true;

  List<Map<String, dynamic>> notifications = [];

  final List<Map<String, dynamic>> _defaultNotifications = [
    {
      'icon': 'fitness',
      'title': 'Workout Reminder',
      'message': 'It is time for your daily workout.',
      'time': '10 min ago',
      'unread': true,
    },
    {
      'icon': 'favorite',
      'title': 'New Activity',
      'message': 'Your friend liked your workout.',
      'time': '1 hour ago',
      'unread': true,
    },
    {
      'icon': 'achievement',
      'title': 'New Achievement',
      'message': 'You completed a new fitness goal.',
      'time': '3 hours ago',
      'unread': false,
    },
    {
      'icon': 'people',
      'title': 'New Friend',
      'message': 'Someone started following you.',
      'time': 'Yesterday',
      'unread': false,
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  IconData _getIcon(String? name) {
    switch (name) {
      case 'fitness':
        return Icons.fitness_center;
      case 'favorite':
        return Icons.favorite_outline;
      case 'achievement':
        return Icons.emoji_events_outlined;
      case 'people':
        return Icons.people_outline;
      default:
        return Icons.notifications_outlined;
    }
  }

  Future<void> _loadNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedData = prefs.getString(_storageKey);

      if (savedData != null) {
        final decoded = jsonDecode(savedData) as List<dynamic>;

        notifications = decoded.map((item) {
          final notification =
              Map<String, dynamic>.from(item as Map);

          notification['unread'] =
              notification['unread'] == true;

          return notification;
        }).toList();
      } else {
        notifications = _defaultNotifications
            .map((item) => Map<String, dynamic>.from(item))
            .toList();

        await _saveNotifications();
      }
    } catch (e) {
      notifications = _defaultNotifications
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _saveNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        _storageKey,
        jsonEncode(notifications),
      );
    } catch (e) {
      debugPrint('Could not save notifications: $e');
    }
  }

  Future<void> openNotification(int index) async {
    if (index < 0 || index >= notifications.length) return;

    setState(() {
      notifications[index]['unread'] = false;
    });

    await _saveNotifications();

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            notifications[index]['title'] as String,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          content: Text(
            notifications[index]['message'] as String,
            softWrap: true,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  Future<void> markAllAsRead() async {
    setState(() {
      for (final notification in notifications) {
        notification['unread'] = false;
      }
    });

    await _saveNotifications();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('All notifications marked as read'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor =
        isDark ? const Color(0xFF121212) : const Color(0xFFF7F8FA);
    final cardColor =
        isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final primaryTextColor = isDark ? Colors.white : Colors.black;
    final secondaryTextColor =
        isDark ? Colors.white70 : Colors.grey;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Notifications',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: cardColor,
        foregroundColor: primaryTextColor,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : notifications.isEmpty
              ? Center(
                  child: Text(
                    'No notifications yet',
                    style: TextStyle(color: secondaryTextColor),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      Center(
                        child: Container(
                          width: 220,
                          height: 130,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.asset(
                              'assets/images/Notifications.jpg',
                              width: double.infinity,
                              height: double.infinity,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                return Center(
                                  child: Icon(
                                    Icons.notifications_outlined,
                                    size: 50,
                                    color: secondaryTextColor,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 25),
                      Text(
                        'Notifications',
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                          color: primaryTextColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Stay updated with your workouts and fitness activities.',
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: secondaryTextColor,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 25),
                      for (int i = 0; i < notifications.length; i++) ...[
                        _notificationItem(
                          index: i,
                          icon: _getIcon(
                            notifications[i]['icon'] as String?,
                          ),
                          title: notifications[i]['title'] as String,
                          message: notifications[i]['message'] as String,
                          time: notifications[i]['time'] as String,
                          unread: notifications[i]['unread'] as bool,
                          cardColor: cardColor,
                          primaryTextColor: primaryTextColor,
                          secondaryTextColor: secondaryTextColor,
                          isDark: isDark,
                        ),
                        if (i != notifications.length - 1)
                          const SizedBox(height: 12),
                      ],
                      const SizedBox(height: 25),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: OutlinedButton(
                          onPressed: markAllAsRead,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: primaryTextColor,
                            side: BorderSide(color: primaryTextColor),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          child: const Text(
                            'MARK ALL AS READ',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
    );
  }

  Widget _notificationItem({
    required int index,
    required IconData icon,
    required String title,
    required String message,
    required String time,
    required bool unread,
    required Color cardColor,
    required Color primaryTextColor,
    required Color secondaryTextColor,
    required bool isDark,
  }) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: () => openNotification(index),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white10
                      : const Color(0xFFF0F1F3),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  icon,
                  size: 25,
                  color: primaryTextColor,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight:
                            unread ? FontWeight.bold : FontWeight.w600,
                        color: primaryTextColor,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      message,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: secondaryTextColor,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      time,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: secondaryTextColor,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (unread)
                Container(
                  width: 9,
                  height: 9,
                  margin: const EdgeInsets.only(top: 5),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.blue,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
