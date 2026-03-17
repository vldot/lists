import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ionicons/ionicons.dart';
import 'package:lists/variables.dart';
import 'package:lists/theme_provider.dart';

class ThemeSettingsPage extends StatelessWidget {
  const ThemeSettingsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: Consumer<ThemeProvider>(
          builder: (context, themeProvider, child) {
            return Column(
              children: [
                // Header
                Container(
                  height: 100,
                  padding: EdgeInsets.symmetric(
                      vertical: 24, horizontal: borderRadius * 2),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Theme",
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 28,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1,
                        ),
                      ),
                      IconButton(
                        icon: Icon(Ionicons.arrow_back_outline),
                        onPressed: () => Navigator.pop(context),
                      )
                    ],
                  ),
                ),

                // Theme options
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(borderRadius * 2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Choose your preferred theme",
                          style: TextStyle(
                            fontSize: 16,
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                          ),
                        ),
                        SizedBox(height: borderRadius * 2),

                        // Light Theme Option
                        _buildThemeOption(
                          context,
                          icon: Ionicons.sunny_outline,
                          title: "Light",
                          subtitle: "Light theme with bright colors",
                          themeOption: ThemeOption.light,
                          currentTheme: themeProvider.themeOption,
                          onTap: () => themeProvider.setTheme(ThemeOption.light),
                        ),

                        SizedBox(height: borderRadius),

                        // Dark Theme Option
                        _buildThemeOption(
                          context,
                          icon: Ionicons.moon_outline,
                          title: "Dark",
                          subtitle: "Dark theme with muted colors",
                          themeOption: ThemeOption.dark,
                          currentTheme: themeProvider.themeOption,
                          onTap: () => themeProvider.setTheme(ThemeOption.dark),
                        ),

                        SizedBox(height: borderRadius),

                        // System Theme Option
                        _buildThemeOption(
                          context,
                          icon: Ionicons.phone_portrait_outline,
                          title: "System",
                          subtitle: "Follow system theme setting",
                          themeOption: ThemeOption.system,
                          currentTheme: themeProvider.themeOption,
                          onTap: () => themeProvider.setTheme(ThemeOption.system),
                        ),

                        Spacer(),

                        // Current theme info
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(borderRadius),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surfaceVariant,
                            borderRadius: BorderRadius.circular(borderRadius),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Current Theme",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                themeProvider.themeDisplayName,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: Theme.of(context).colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildThemeOption(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String subtitle,
        required ThemeOption themeOption,
        required ThemeOption currentTheme,
        required VoidCallback onTap,
      }) {
    final isSelected = themeOption == currentTheme;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
          width: isSelected ? 2 : 1,
        ),
        color: isSelected
            ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
            : Theme.of(context).colorScheme.surfaceVariant,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          child: Padding(
            padding: EdgeInsets.all(borderRadius),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.secondary,
                    borderRadius: BorderRadius.circular(borderRadius / 2),
                  ),
                  child: Icon(
                    icon,
                    size: 24,
                    color: isSelected
                        ? Theme.of(context).colorScheme.onPrimary
                        : Theme.of(context).colorScheme.onSecondary,
                  ),
                ),
                SizedBox(width: borderRadius),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  Icon(
                    Ionicons.checkmark_circle,
                    color: Theme.of(context).colorScheme.primary,
                    size: 24,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}