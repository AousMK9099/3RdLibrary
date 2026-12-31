import 'package:flutter/material.dart';
import '../../../core/app_state.dart';
import '../../strings/strings.dart';
import '../../widgets/widgets.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  void _languageSheet(BuildContext context) {
    final state = AppScope.of(context);
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final e in const {'en': 'English', 'ar': 'العربية'}.entries)
              ListTile(
                title: Text(e.value),
                trailing: state.locale.languageCode == e.key
                    ? const Icon(Icons.check)
                    : null,
                onTap: () {
                  state.setLanguage(e.key);
                  Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );
  }

  void _changePhone(BuildContext context) {
    final state = AppScope.of(context);
    final c = TextEditingController(text: state.adminPhone);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.tr('change_phone')),
        content: TextField(
          controller: c,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(labelText: ctx.tr('new_phone')),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: Text(ctx.tr('cancel'))),
          FilledButton(
            onPressed: () {
              if (c.text.trim().isNotEmpty) state.changePhone(c.text);
              Navigator.pop(ctx);
            },
            child: Text(ctx.tr('save')),
          ),
        ],
      ),
    );
  }

  void _changePassword(BuildContext context) {
    final state = AppScope.of(context);
    final oldC = TextEditingController();
    final newC = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.tr('change_password')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: oldC,
              obscureText: true,
              decoration: InputDecoration(labelText: ctx.tr('old_password')),
            ),
            TextField(
              controller: newC,
              obscureText: true,
              decoration: InputDecoration(labelText: ctx.tr('new_password')),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: Text(ctx.tr('cancel'))),
          FilledButton(
            onPressed: () async {
              if (newC.text.isEmpty) return;
              final ok = await state.changePassword(oldC.text, newC.text);
              if (!ctx.mounted || !context.mounted) return;
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content:
                      Text(context.tr(ok ? 'saved' : 'wrong_password'))));
            },
            child: Text(ctx.tr('save')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final fill = cardFill(context);
    final sub = Theme.of(context)
        .textTheme
        .titleSmall
        ?.copyWith(fontWeight: FontWeight.bold);

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        PageTitle(context.tr('profile')),
        // name card
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: fill, borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: [
                const Icon(Icons.account_circle_outlined, size: 44),
                const SizedBox(width: 16),
                Text(context.tr('owner_name'),
                    style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
          ),
        ),
        // settings card
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Material(
            color: fill,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
             padding: const EdgeInsets.symmetric(vertical: 12),
             child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: Text(context.tr('settings'),
                      style: Theme.of(context).textTheme.headlineSmall),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(context.tr('preferences'), style: sub),
                ),
                ListTile(
                  leading: const Icon(Icons.language),
                  title: Text(context.tr('language')),
                  trailing: Text(state.isArabic ? 'العربية' : 'English',
                      style: Theme.of(context).textTheme.bodySmall),
                  onTap: () => _languageSheet(context),
                ),
                ListTile(
                  leading: const Icon(Icons.dark_mode_outlined),
                  title: Text(context.tr('dark_mode')),
                  trailing:
                      Switch(value: state.isDark, onChanged: state.setDark),
                  onTap: () => state.setDark(!state.isDark),
                ),
                const Divider(indent: 16, endIndent: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(context.tr('account_security'), style: sub),
                ),
                ListTile(
                  leading: const Icon(Icons.phone_outlined),
                  title: Text(context.tr('change_phone')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _changePhone(context),
                ),
                ListTile(
                  leading: const Icon(Icons.lock_outline),
                  title: Text(context.tr('change_password')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _changePassword(context),
                ),
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: Text(context.tr('logout')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: state.logout,
                ),
              ],
            ),
            ),
          ),
        ),
      ],
    );
  }
}
