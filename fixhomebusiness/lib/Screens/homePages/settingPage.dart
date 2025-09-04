import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:fixhomebusiness/Constant/appRoutes.dart';
import 'package:fixhomebusiness/Constant/sizeConfig.dart';
import 'package:fixhomebusiness/Constant/getLocation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fixhomebusiness/l10n/app_localizations.dart';
import 'package:fixhomebusiness/Screens/Utils/customAppBar.dart';
import 'package:fixhomebusiness/Screens/Utils/loadingInicator.dart';
import 'package:fixhomebusiness/Services/Providers/userProvider.dart';
import 'package:fixhomebusiness/Services/Providers/localeProvider.dart';
import 'package:fixhomebusiness/Services/Providers/themeProviders.dart';
import 'package:fixhomebusiness/Services/ServiceLogic/userServices.dart';
import 'package:fixhomebusiness/Services/ServiceLogic/socketService.dart';
import 'package:fixhomebusiness/Services/ServiceLogic/NotificationServices.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notificationsEnabled = true;
  bool _isLoading = false;

  final SocketService socketService = SocketService();

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final allowed = await NotificationService.areNotificationsEnabled();
    if (!mounted) return;

    setState(() {
      _notificationsEnabled = allowed;
    });
  }

  Future<void> _toggleNotification(bool value) async {
    await NotificationService.toggleNotifications(value);
    if (!mounted) return;

    setState(() => _notificationsEnabled = value);
    _showSnack(value ? "Notifications Enabled" : "Notifications Disabled");
  }

  

  Future<void> _toggleAvailable(int id, bool value) async {

    if (value) {
      final position = await LocationServices.getLocation(context);
      if (position != null) {
        socketService.registerBusiness(
          id: id,
          latitude: position.latitude,
          longitude: position.longitude,
        );
        _showSnack("You are now available for service.");
      } 
    } else {
      socketService.unregisterBusiness(id: id);
      _showSnack("You are unavailable for service.");
    }
  }

  void _showAlert({ required String message, required VoidCallback onTap}) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Permission Required"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: onTap,
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<BusinessUserProvider>(context);
    final user = userProvider.user;
    final loc = AppLocalizations.of(context)!;
    final themeProvider = Provider.of<ThemeProvider>(context);
    final localeProvider = Provider.of<LocaleProvider>(context);

    SizeConfig.init(context);

    return Scaffold(
      appBar: CustomAppBar(title: 'Settings'),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // User Info
              ListTile(
                leading: CircleAvatar(
                  child: Text(
                    (user?.name.isNotEmpty ?? false)
                        ? user!.name[0].toUpperCase()
                        : '?',
                  ),
                ),
                title: Text(user?.name ?? "Guest"),
                subtitle: Text(user?.email ?? ""),
                onTap: () => Navigator.pushNamed(context, Routes.profile),
              ),
          
              const Divider(height: 32),
          
              // Availability
              _buildSwitchTile(
                icon: Icons.work_outline,
                title: "Available for Service Now",
                value: userProvider.user!.isAvailable,
                onChanged: (value){
                   userProvider.user!.isAvailable = !userProvider.user!.isAvailable;
                   _toggleAvailable(user?.id ?? 0, value);
                },
              ),
          
              // Notifications
              _buildSwitchTile(
                icon: Icons.notifications_active,
                title: "Notifications",
                value: _notificationsEnabled,
                onChanged: _toggleNotification,
              ),
          
              // Change Location
              _buildListTile(
                icon: Icons.location_on,
                title: "Change My Location",
                onTap: () => _showAlert(
                  message:  'Are you sure you want to update your location to the current one?',
                  onTap: () async {
                      setState(() => _isLoading = true); 
                      Position? position = await LocationServices.getLocation(context);
                      await AuthService.changeLocation(
                        context: context,
                        id: userProvider.user!.id ?? 0,
                        position: position,
                        setLoading: (loading) {
                          setState(() => _isLoading = loading);
                        },
                      );
                    }
                )
              ),
          
              // Privacy & Security
              _buildListTile(icon: Icons.lock, title: loc.privacySecurity),
          
              // Theme
              _buildListTile(
                icon: Icons.dark_mode,
                title: loc.theme,
                subtitle: _themeLabel(themeProvider.themeMode),
                onTap: () => _showThemeDialog(themeProvider),
              ),
          
              // Language
              _buildListTile(
                icon: Icons.language,
                title: loc.language,
                subtitle: _getLanguageName(localeProvider.locale.languageCode),
                onTap: () => _showLanguageDialog(localeProvider, loc),
              ),
          
              // About
              _buildListTile(icon: Icons.info, title: loc.about),
            ],
          ),
          if(_isLoading) LoadingIndicatorWidget(),
        ],
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: Switch(value: value, onChanged: onChanged),
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required String title,
    String? subtitle,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle) : null,
      onTap: onTap,
    );
  }

  String _themeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      default:
        return 'System';
    }
  }

  Future<void> _showThemeDialog(ThemeProvider provider) async {
    final selected = await showDialog<ThemeMode>(
      context: context,
      builder: (_) => SimpleDialog(
        title: const Text('Select Theme'),
        children: [
          _dialogOption('Light', ThemeMode.light),
          _dialogOption('Dark', ThemeMode.dark),
          _dialogOption('System', ThemeMode.system),
        ],
      ),
    );
    if (selected != null) provider.setTheme(selected);
  }

  Future<void> _showLanguageDialog(
      LocaleProvider provider, AppLocalizations loc) async {
    final languages = {'en': 'English', 'kn': 'ಕನ್ನಡ', 'hi': 'हिन्दी'};

    final selected = await showDialog<String>(
      context: context,
      builder: (_) => SimpleDialog(
        title: Text(loc.language),
        children: [
          for (var entry in languages.entries)
            _dialogOption(entry.value, entry.key),
          _dialogOption('System Default', null),
        ],
      ),
    );

    provider.setLocale(Locale(selected ?? 'en'));
  }

  SimpleDialogOption _dialogOption(String label, dynamic value) {
    return SimpleDialogOption(
      child: Text(label),
      onPressed: () => Navigator.pop(context, value),
    );
  }

  String _getLanguageName(String? code) {
    switch (code) {
      case 'en':
        return 'English';
      case 'kn':
        return 'ಕನ್ನಡ';
      case 'hi':
        return 'हिन्दी';
      default:
        return 'System';
    }
  }
}
