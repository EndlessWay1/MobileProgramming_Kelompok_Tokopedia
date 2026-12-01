import 'package:flutter/material.dart';
import 'package:aplikasi_tokped/features/notification/data/notification_controller.dart';

class BottomNavbar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  const BottomNavbar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  Widget _buildNotificationIcon({required bool isSelected}){
    return ListenableBuilder(
      listenable: NotificationController.instance, 
      builder: (context, _){
        final count = NotificationController.instance.unreadCount;
        return Badge(
          isLabelVisible: count > 0,
          label: Text(count > 99 ? '99+' : '$count'),
          backgroundColor: const Color(0xFFE53935),
          child: Icon(
            isSelected
              ? Icons.notifications
              : Icons.notifications_none_outlined,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
      backgroundColor: Colors.white,
      indicatorColor: const Color.fromARGB(255, 241, 245, 242),

      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,

      destinations: [
        const NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.video_collection_outlined),
          selectedIcon: Icon(Icons.video_collection),
          label: 'Feed',
        ),
        NavigationDestination(
          icon: _buildNotificationIcon(isSelected: false),
          selectedIcon: _buildNotificationIcon(isSelected: true),
          label: 'Notification',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Profile',
        ),
      ],
    );
  }
}
