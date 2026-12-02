import 'package:aplikasi_tokped/features/live/screen/reels_page.dart';
import 'package:aplikasi_tokped/features/notification/data/notification_controller.dart';
import 'package:aplikasi_tokped/features/profile/presentation/pages/profile_page.dart';
import 'package:flutter/material.dart';

import '../../../home/presentation/pages/home_page.dart';
import '../widgets/bottom_navbar.dart';

import 'package:aplikasi_tokped/features/notification/presentation/pages/notification_page.dart';

class NavigationMenu extends StatefulWidget {
  const NavigationMenu({super.key});

  @override
  State<NavigationMenu> createState() => _NavigationMenuState();
}

class _NavigationMenuState extends State<NavigationMenu> {
  //index halaman yg sedang aktif
  int _selectedIndex = 0;

  //simpen halaman yg pernah dibuka
  final Set<int> _visitedPages = {0};

  @override
  void initState(){
    super.initState();
    //ambil jumlah notifikasi belum dibaca
    NotificationController.instance.refreshUnreadCount();
  }

  //pindah halaman saat navbar ditekan
  void _changePage(int index) {
    if (index == _selectedIndex) {
      return;
    }

    final alreadyVisited = _visitedPages.contains(index);

    setState(() {
      _selectedIndex = index;
      _visitedPages.add(index);
    });
  

  if (index == 2 && alreadyVisited){
    NotificationController.instance.loadNotifications();
  }
}

  Widget _buildPage(int index) {
    if (!_visitedPages.contains(index)) {
      return const SizedBox.shrink();
    }

    switch (index) {
      case 0:
        return const HomePage();
      case 1:
        return ReelsPage(isSelected: _selectedIndex == 1);
      case 2:
        return const NotificationPage();
      case 3:
        return const ProfilePage();
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //konten pages
      body: IndexedStack(
        index: _selectedIndex,
        children: List.generate(4, _buildPage),
      ),

      //bottom navbar
      bottomNavigationBar: BottomNavbar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _changePage,
      ),
    );
  }
}

