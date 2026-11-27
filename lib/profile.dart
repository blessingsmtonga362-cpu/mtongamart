import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'features/authentication/presentation/providers/auth_provider.dart';
import 'features/authentication/presentation/screens/forgot_password_screen.dart';
import 'features/authentication/presentation/screens/login_screen.dart';
import 'features/receipts/presentation/screens/receipt_history_screen.dart';

class Profile extends StatefulWidget {
  const Profile({super.key});
  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  late final AuthProvider _authProvider;
  @override
  void initState() {
    super.initState();
    _authProvider = AuthProvider();
  }

  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log out'),
        content: const Text('Are you sure you want to sign out of MtongaMart?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.red),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await _authProvider.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _authProvider,
    builder: (context, child) {
      final user = _authProvider.currentUser;
      if (!_authProvider.isAuthenticated || user == null) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.account_circle_outlined,
                  size: 64,
                  color: AppColors.muted,
                ),
                const SizedBox(height: 16),
                const Text(
                  'You are not signed in',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Sign in to view your profile, manage account settings, and track your orders.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: AppColors.muted),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  ),
                  child: const Text('Sign in'),
                ),
              ],
            ),
          ),
        );
      }

      final initial = user.name.trim().isEmpty
          ? 'U'
          : user.name.trim()[0].toUpperCase();
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: AppColors.green,
                child: Text(
                  initial,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      user.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          _profileRow(
            Icons.grid_view_outlined,
            'My orders',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => Theme(
                  data: AppTheme.receiptLight,
                  child: const ReceiptHistoryScreen(),
                ),
              ),
            ),
          ),
          _profileRow(
            Icons.person_outline,
            'Account settings',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()),
            ),
          ),
          _profileRow(
            Icons.logout,
            'Log out',
            destructive: true,
            onTap: _handleLogout,
            showLeadingArrow: true,
          ),
        ],
      );
    },
  );

  Widget _profileRow(
    IconData icon,
    String title, {
    VoidCallback? onTap,
    bool destructive = false,
    bool showLeadingArrow = false,
  }) => InkWell(
    onTap: onTap,
    child: Container(
      height: 56,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        children: [
          Icon(
            showLeadingArrow ? Icons.chevron_left : icon,
            size: 22,
            color: destructive ? AppColors.red : AppColors.muted,
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: destructive ? AppColors.red : AppColors.ink,
                fontSize: 16,
              ),
            ),
          ),
          Icon(
            Icons.chevron_right,
            size: 22,
            color: destructive ? AppColors.red : AppColors.muted,
          ),
        ],
      ),
    ),
  );
}
