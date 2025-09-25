import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Data model for a notification item
class NotificationItem {
  final String title;
  final String body;
  final String timeAgo;
  final IconData icon;
  final Color iconColor;

  NotificationItem({
    required this.title,
    required this.body,
    required this.timeAgo,
    required this.icon,
    required this.iconColor,
  });
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  // Dummy data for notifications
  final List<NotificationItem> _notifications = [
    NotificationItem(
      title: "Status Update: Pothole Report",
      body: "Your report for the pothole on Elm Street is now 'In Review'.",
      timeAgo: "5m ago",
      icon: Icons.check_circle_outline,
      iconColor: Colors.orange,
    ),
    NotificationItem(
      title: "New Community Alert",
      body: "A new water logging issue has been reported near the city park.",
      timeAgo: "1h ago",
      icon: Icons.warning_amber_rounded,
      iconColor: Colors.blue,
    ),
    NotificationItem(
      title: "Report Resolved",
      body: "The streetlight outage you reported has been marked as 'Resolved'. Thank you!",
      timeAgo: "1d ago",
      icon: Icons.task_alt,
      iconColor: Colors.green,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FA),
        elevation: 0,
        title: Text(
          "Notifications",
          style: GoogleFonts.montserrat(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
      ),
      backgroundColor: const Color(0xFFF8F9FA),
      body: _notifications.isEmpty
          ? _buildEmptyState()
          : _buildNotificationsList(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_none, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 20),
          Text(
            'You have no new notifications.',
            style: GoogleFonts.montserrat(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationsList() {
    return ListView.separated(
      padding: const EdgeInsets.all(16.0),
      itemCount: _notifications.length,
      itemBuilder: (context, index) {
        return _buildNotificationTile(_notifications[index]);
      },
      separatorBuilder: (context, index) => const SizedBox(height: 12),
    );
  }

  Widget _buildNotificationTile(NotificationItem notification) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: notification.iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(notification.icon, color: notification.iconColor, size: 24),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notification.title,
                  style: GoogleFonts.montserrat(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  notification.body,
                  style: GoogleFonts.openSans(
                    fontSize: 14,
                    color: Colors.black54,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            notification.timeAgo,
            style: GoogleFonts.openSans(
              fontSize: 12,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }
}

