import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lists/auto_backup.dart';
import 'package:lists/backup.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:ionicons/ionicons.dart';
import 'package:lists/variables.dart';
import 'package:provider/provider.dart';
import 'package:lists/recently_deleted_page.dart';
import 'package:lists/theme_settings_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({Key? key}) : super(key: key);

  Future<void> _launchUrl(_url) async {
    if (!await launchUrl(_url, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch $_url';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 100,
              padding: EdgeInsets.symmetric(
                  vertical: 24, horizontal: borderRadius * 2),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Settings",
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 28,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Ionicons.arrow_back_outline),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  )
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(borderRadius * 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Settings options
                    _buildButton(
                      context,
                      icon: Ionicons.trash_outline,
                      text: "Recently Deleted",
                      subtitle: "Recover deleted lists",
                      onPressed: () => _showRecentlyDeleted(context),
                    ),

                    Consumer<AutoBackup>(
                      builder: (context, backup, child) => _buildButton(
                        context,
                        icon: Ionicons.download_outline,
                        text: "Back up now",
                        subtitle: _backupStatus(backup),
                        onPressed: () => _backUp(context),
                      ),
                    ),

                    _buildButton(
                      context,
                      icon: Ionicons.push_outline,
                      text: "Restore",
                      subtitle: "Add lists from a backup file",
                      onPressed: () => _importData(context),
                    ),

                    _buildButton(
                      context,
                      icon: Ionicons.color_palette_outline,
                      text: "Theme",
                      subtitle: "Light or dark mode",
                      onPressed: () => _showThemeOptions(context),
                    ),

                    // Visual divider
                    Container(
                      margin: EdgeInsets.symmetric(vertical: borderRadius * 2),
                      height: 1,
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
                    ),

                    // About section
                    _buildSectionTitle("About"),

                    _buildButton(
                      context,
                      icon: Ionicons.logo_github,
                      text: "Source Code",
                      subtitle: "View on GitHub",
                      onPressed: () => _launchUrl(Uri.parse("https://github.com/vldot")),
                    ),

                    _buildButton(
                      context,
                      icon: Ionicons.cafe_outline,
                      text: "Support My Work",
                      subtitle: "Buy me a coffee",
                      onPressed: () => _launchUrl(Uri.parse("https://ko-fi.com/vldot")),
                    ),

                    SizedBox(height: borderRadius * 2),

                    // License info
                    _buildSectionTitle("License"),
                    _buildInfoText(
                        context,
                        "This app is licensed under GPL v3.0. You are free to use, modify, and distribute this software."
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showRecentlyDeleted(BuildContext context) {
    // Navigate to Recently Deleted page
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => RecentlyDeletedPage()),
    );

    // Uncomment this when you create the RecentlyDeletedPage:
    /*
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => RecentlyDeletedPage()),
    );
    */
  }

  String _backupStatus(AutoBackup backup) {
    if (backup.lastFailed) return "Last attempt failed";
    final last = backup.lastBackup;
    if (last == null) return "Saved automatically to Documents/Lists";
    return "Last backup: ${DateFormat('d MMM, h:mm a').format(last)}";
  }

  Future<void> _backUp(BuildContext context) async {
    final backup = context.read<AutoBackup>();
    final messenger = ScaffoldMessenger.of(context);
    final saved = await backup.backUp();
    messenger.showSnackBar(SnackBar(
      content: Text(saved
          ? "Saved to Documents/Lists"
          : backup.lastFailed
              ? "Backup failed"
              : "Nothing to back up"),
    ));
  }

  Future<void> _importData(BuildContext context) async {
    final myLists = context.read<MyLists>();
    final messenger = ScaffoldMessenger.of(context);
    String message;
    try {
      // No type filter: file providers often mislabel .json files
      final file = await openFile();
      if (file == null) return;
      final added = myLists.importBackup(await readBackupFile(file));
      message = added == 0
          ? "Nothing new to import"
          : "Imported $added ${added == 1 ? 'list' : 'lists'}";
    } on FormatException {
      message = "This isn't a valid Lists backup";
    } catch (e) {
      message = "Import failed";
    }
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  void _showThemeOptions(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ThemeSettingsPage()),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: borderRadius),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: Colors.blue,
        ),
      ),
    );
  }

  Widget _buildInfoText(BuildContext context, String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: borderRadius),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 16,
          height: 1.5,
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8),
        ),
        textAlign: TextAlign.start,
      ),
    );
  }

  Widget _buildButton(BuildContext context, {
    required IconData icon,
    required String text,
    String? subtitle,
    required VoidCallback onPressed,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: borderRadius / 4),
      child: SizedBox(
        width: double.infinity,
        child: TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            padding: EdgeInsets.all(borderRadius),
            backgroundColor: Theme.of(context).colorScheme.secondary,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius)),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20),
              SizedBox(width: borderRadius),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      text,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context).colorScheme.onSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              Icon(
                Ionicons.chevron_forward_outline,
                size: 16,
                color: Theme.of(context).colorScheme.onSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}