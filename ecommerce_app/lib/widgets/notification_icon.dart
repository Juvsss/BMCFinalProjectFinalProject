import 'package:badges/badges.dart' as badges;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:ecommerce_app/screens/notifications_screen.dart';

class NotificationIcon extends StatefulWidget {
  const NotificationIcon({super.key});

  @override
  State<NotificationIcon> createState() => _NotificationIconState();
}

class _NotificationIconState extends State<NotificationIcon> {
  bool _showBadge = true;
  int _lastNotificationCount = 0;

  @override
  Widget build(BuildContext context) {
    final User? user = FirebaseAuth.instance.currentUser;

    if (user == null) return const SizedBox();

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('notifications')
          .where('userId', isEqualTo: user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? [];
        bool hasNotifications = docs.isNotEmpty;

        if (hasNotifications && docs.length > _lastNotificationCount) {
          _showBadge = true;
        }
        _lastNotificationCount = docs.length;

        final showBadge = hasNotifications && _showBadge;

        return badges.Badge(
          showBadge: showBadge,
          position: badges.BadgePosition.topEnd(top: -2, end: -2),
          badgeStyle: const badges.BadgeStyle(
            badgeColor: Colors.red,
          ),
          child: IconButton(
            icon: const Icon(Icons.notifications_outlined),
            tooltip: 'Notifications',
            onPressed: () {
              setState(() {
                _showBadge = false;
              });

              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const NotificationsScreen(),
                ),
              );
            },
          ),
        );
      },
    );
  }
}