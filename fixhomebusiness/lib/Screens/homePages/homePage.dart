import 'package:flutter/material.dart';
import 'package:fixhomebusiness/l10n/app_localizations.dart';
import 'package:fixhomebusiness/Screens/homePages/homeScreen.dart';
import 'package:fixhomebusiness/Screens/homePages/historyPage.dart';
import 'package:fixhomebusiness/Screens/homePages/settingPage.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
     HomeScreen(),
     HistoryScreen(),
     SettingsPage()
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home),
            label: loc.appTitle, 
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.history),
            label: loc.history, 
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings),
            label: loc.settingsTitle, 
          ),
        ],
      ),
    );
  }
}
