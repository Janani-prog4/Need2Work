// lib/main_page.dart
import 'package:flutter/material.dart';
import 'package:grama_sevai/home_page.dart';
import 'package:grama_sevai/profile_page.dart';
import 'package:grama_sevai/updates_page.dart';

class MainPage extends StatefulWidget {
  final Map<String, dynamic> userData;

  const MainPage({super.key, required this.userData});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    // Intha list la thaan namma app-oda main pages irukku
    _pages = [
      // 1. Home Page (Unified Home Screen)
      UnifiedHomeScreen(userData: widget.userData),

      // 2. Updates Page (Active Jobs & Notifications)
      UpdatesPage(userData: widget.userData),

      // 3. Profile Page (Settings & Logout)
      const ProfilePage(),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex], // Select panna page-a inga kaattum
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed, // Moonu items mela iruntha ithu nallathu
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Colors.grey.shade600,
        showUnselectedLabels: true, // Labels eppovum theriyum (User ku easy ah irukum)
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications_outlined),
            activeIcon: Icon(Icons.notifications),
            label: 'Updates',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
