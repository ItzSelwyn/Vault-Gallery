import 'package:flutter/material.dart';
import '../../core/security/password_service.dart';
import '../home/home_screen.dart';
import '../../core/security/app_lock_service.dart';


class LockScreen extends StatefulWidget {
  const LockScreen({super.key});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  final TextEditingController _passwordController = TextEditingController();
  bool _isProcessingChange = false;

  Future<void> _unlock() async {
  final input = _passwordController.text.trim();
  if (input.isEmpty) return;

  final hasPassword = await PasswordService.hasPassword();

  if (!hasPassword) {
    // First-time setup
    await PasswordService.savePassword(input);
    AppLockService.unlock();

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  } else {
    final isValid = await PasswordService.verifyPassword(input);

    if (isValid) {
      AppLockService.unlock();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Incorrect password')),
      );
    }
  }
}

  Future<void> _showChangePasswordFlow() async {
    final hasPassword = await PasswordService.hasPassword();

    if (!hasPassword) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No password set yet')),
      );
      return;
    }

    // Step 1: ask for current password
    final currentController = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Verify current password'),
          content: TextField(
            controller: currentController,
            obscureText: true,
            decoration: const InputDecoration(hintText: 'Current password'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final input = currentController.text.trim();
                if (input.isEmpty) return;
                final valid = await PasswordService.verifyPassword(input);
                if (valid) {
                  Navigator.of(ctx).pop(true);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Current password is incorrect')),
                  );
                }
              },
              child: const Text('Verify'),
            ),
          ],
        );
      },
    );

    if (ok != true) return;

    // Step 2: ask for new password + confirm
    final newController = TextEditingController();
    final confirmController = TextEditingController();

    final changed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Change password'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: newController,
                obscureText: true,
                decoration: const InputDecoration(hintText: 'New password'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: confirmController,
                obscureText: true,
                decoration: const InputDecoration(hintText: 'Confirm password'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final a = newController.text.trim();
                final b = confirmController.text.trim();
                if (a.isEmpty || b.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please fill both fields')),
                  );
                  return;
                }
                if (a != b) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Passwords do not match')),
                  );
                  return;
                }

                // save new password
                await PasswordService.savePassword(a);
                Navigator.of(ctx).pop(true);
              },
              child: const Text('Change'),
            ),
          ],
        );
      },
    );

    if (changed == true) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password changed successfully')),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock, size: 64),
            const SizedBox(height: 16),
            const Text(
              'Vault Gallery',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                hintText: 'Enter password',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _unlock,
                child: const Text('Unlock'),
              ),
            ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: _showChangePasswordFlow,
                  child: const Text('Change password'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
