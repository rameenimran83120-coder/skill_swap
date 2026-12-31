import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';

class SettingsScreen extends StatelessWidget {
  final Student user;
  const SettingsScreen({super.key, required this.user});

  Future<void> _changePassword(BuildContext context) async {
    final old = TextEditingController();
    final next = TextEditingController();
    final confirm = TextEditingController();
    final form = GlobalKey<FormState>();
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Change password'),
      content: Form(key: form, child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextFormField(controller: old, obscureText: true, decoration: const InputDecoration(labelText: 'Current password'), validator: (v) => v == null || v.isEmpty ? 'Enter current password' : null),
        TextFormField(controller: next, obscureText: true, decoration: const InputDecoration(labelText: 'New password'), validator: (v) => v == null || !RegExp(r'^(?=.*[A-Za-z])(?=.*\d)(?=.*[^A-Za-z\d]).{8,}$').hasMatch(v) ? 'Use 8+ chars, a letter, number and symbol' : null),
        TextFormField(controller: confirm, obscureText: true, decoration: const InputDecoration(labelText: 'Confirm password'), validator: (v) => v != next.text ? 'Passwords do not match' : null),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')), ElevatedButton(onPressed: () { if (form.currentState!.validate()) Navigator.pop(ctx, true); }, child: const Text('Update'))],
    ));
    if (ok == true && user.id != null) {
      final changed = await DatabaseHelper.instance.changePassword(user.id!, old.text, next.text);
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(changed ? 'Password updated.' : 'Current password is incorrect.')));
    }
    old.dispose(); next.dispose(); confirm.dispose();
  }

  Future<void> _recoveryCode(BuildContext context) async {
    final c = TextEditingController();
    final answer = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(title: const Text('Set local recovery code'), content: TextField(controller: c, decoration: const InputDecoration(labelText: 'Choose a recovery answer/code')), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')), ElevatedButton(onPressed: () => Navigator.pop(ctx, c.text.trim()), child: const Text('Save'))]));
    if (answer != null && answer.isNotEmpty && user.id != null) {
      await DatabaseHelper.instance.setRecoveryAnswer(user.id!, answer);
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Recovery code saved on this device.')));
    }
    c.dispose();
  }

  Future<void> _logout(BuildContext context) async {
    final yes = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: const Text('Log out?'), content: const Text('Are you sure you want to log out?'), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Stay')), ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Log out'))]));
    if (yes != true) return;
    await DatabaseHelper.instance.logout();
    if (context.mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  Future<void> _delete(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete account permanently?'),
        content: const Text(
          'Your local profile, swaps, chats and notifications will be deleted from this device. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
    if (yes != true || user.id == null) return;
    await DatabaseHelper.instance.deleteAccount(user.id!);
    if (context.mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Settings'), flexibleSpace: const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(colors: [AppColors.primary, AppColors.primaryLight])))),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      const ListTile(title: Text('Account & Security', style: TextStyle(fontWeight: FontWeight.bold))),
      Card(child: Column(children: [ListTile(leading: const Icon(Icons.lock_outline), title: const Text('Change password'), subtitle: const Text('Update your account password'), onTap: () => _changePassword(context)), ListTile(leading: const Icon(Icons.key_outlined), title: const Text('Local recovery code'), subtitle: const Text('Set an answer for offline password recovery'), onTap: () => _recoveryCode(context))])),
      const SizedBox(height: 14), const ListTile(title: Text('App', style: TextStyle(fontWeight: FontWeight.bold))),
      const Card(child: Column(children: [ListTile(leading: Icon(Icons.info_outline), title: Text('About Skill Swap'), subtitle: Text('A student-to-student skill exchange app.')), ListTile(leading: Icon(Icons.verified_outlined), title: Text('Version'), subtitle: Text('5.0.0'))])),
      const SizedBox(height: 14), Card(child: Column(children: [ListTile(leading: const Icon(Icons.logout, color: Colors.orange), title: const Text('Log out'), onTap: () => _logout(context)), ListTile(leading: const Icon(Icons.delete_forever, color: Colors.red), title: const Text('Delete account', style: TextStyle(color: Colors.red)), subtitle: const Text('Permanently remove local data'), onTap: () => _delete(context))])),
      const SizedBox(height: 18), const Center(child: Text('Your data is stored locally on this device.', style: TextStyle(color: Colors.grey))),
    ]),
  );
}
