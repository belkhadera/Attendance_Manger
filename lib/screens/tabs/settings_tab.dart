import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_theme_provider.dart';
import '../../providers/classrooms_provider.dart';
import '../../services/hive_service.dart';

class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<AppThemeProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            value: theme.isDark,
            onChanged: (v) => theme.toggleDarkMode(v),
            title: const Text('Dark mode'),
            secondary: const Icon(Icons.dark_mode),
          ),
          ListTile(
            leading: const Icon(Icons.refresh),
            title: const Text('Reset all data'),
            subtitle: const Text('Clear all classrooms and settings'),
            onTap: () async {
              final messenger = ScaffoldMessenger.of(context);
              final classrooms = context.read<ClassroomsProvider>();
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Reset data'),
                  content: const Text(
                    'This will permanently delete all data. Continue?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Reset'),
                    ),
                  ],
                ),
              );
              if (confirmed != true) return;
              await classrooms.resetAll();
              await HiveService.settingsBox.clear();
              if (!context.mounted) return;
              messenger.showSnackBar(
                const SnackBar(content: Text('All data cleared')),
              );
            },
          ),
          const Divider(),
          const AboutListTile(
            icon: Icon(Icons.info_outline),
            applicationName: 'Student Attendance Tracker',
            applicationVersion: '1.0.0',
            applicationLegalese: 'Offline attendance manager using Hive.',
          ),
        ],
      ),
    );
  }
}
