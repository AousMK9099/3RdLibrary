import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.onThemeModeChanged,
    required this.onLocaleChanged,
  });

  final ValueChanged<bool> onThemeModeChanged;
  final ValueChanged<Locale> onLocaleChanged;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final currentLocale = Localizations.localeOf(context);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        _ProfileSection(
          child: Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                foregroundColor: Theme.of(context).colorScheme.primary,
                child: const Icon(Icons.account_circle_outlined, size: 48),
              ),
              const SizedBox(width: 16),
              Text(
                strings.text('Name'),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _ProfileSection(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  strings.text('Settings'),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontSize: 25,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),

              _settingsHeading(context, strings.text('Preferences')),
              _settingsTile(
                context,
                icon: Icons.language,
                title: strings.text('Language'),
                value: strings.text(
                  currentLocale.languageCode == 'ar' ? 'Arabic' : 'English',
                ),
                onTap: _selectLanguage,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(Icons.dark_mode_outlined),
                title: Text(strings.text('Dark mode')),
                value: isDarkMode,
                onChanged: widget.onThemeModeChanged,
              ),
              const Divider(),
              _settingsHeading(context, strings.text('Account & Security')),
              _settingsTile(
                context,
                icon: Icons.phone_outlined,
                title: strings.text('Change phone number'),
                onTap: () => _showUnavailableMessage(
                  strings.text('Change phone number'),
                ),
              ),
              _settingsTile(
                context,
                icon: Icons.lock_outline,
                title: strings.text('Change password'),
                onTap: () => _showUnavailableMessage(
                  strings.text('Change password'),
                ),
              ),
              _settingsTile(
                context,
                icon: Icons.logout,
                title: strings.text('Log out'),
                onTap: _confirmLogOut,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _settingsHeading(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _settingsTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? value,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(title),
      trailing: value == null
          ? const Icon(Icons.chevron_right)
          : Text(value, style: Theme.of(context).textTheme.bodySmall),
      onTap: onTap,
    );
  }

  Future<void> _selectLanguage() async {
    final currentLocale = Localizations.localeOf(context);
    final selectedLocale = await showModalBottomSheet<Locale>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final locale in const [Locale('en'), Locale('ar')])
              ListTile(
                title: Text(
                  AppStrings.of(context).text(
                    locale.languageCode == 'ar' ? 'Arabic' : 'English',
                  ),
                ),
                trailing: currentLocale.languageCode == locale.languageCode
                    ? const Icon(Icons.check)
                    : null,
                onTap: () => Navigator.pop(context, locale),
              ),
          ],
        ),
      ),
    );

    if (selectedLocale != null) {
      widget.onLocaleChanged(selectedLocale);
    }
  }

  Future<void> _showUnavailableMessage(String action) {
    final strings = AppStrings.of(context);
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(action),
        content: Text(
          strings.text(
            'This feature will be available when account services are connected.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(strings.text('OK')),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogOut() async {
    final strings = AppStrings.of(context);
    final shouldLogOut = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.text('Log out')),
        content: Text(
          strings.text(
            'Logging out will be available when account services are connected.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(strings.text('Cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(strings.text('OK')),
          ),
        ],
      ),
    );

    if (shouldLogOut == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(strings.text('Account services are not connected.')),
        ),
      );
    }
  }
}

class _ProfileSection extends StatelessWidget {
  const _ProfileSection({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: child,
        ),
      ),
    );
  }
}
