import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../../auth/presentation/bloc/auth_bloc.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;
    final initials = user != null
        ? user.fullName
            .trim()
            .split(' ')
            .where((s) => s.isNotEmpty)
            .take(2)
            .map((s) => s[0].toUpperCase())
            .join()
        : '?';

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Avatar
          Center(
            child: CircleAvatar(
              radius: 48,
              backgroundColor: AppColors.primary,
              child: Text(
                initials,
                style: AppTextStyles.h1.copyWith(color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (user != null) ...[
            Center(
              child: Text(user.fullName, style: AppTextStyles.h3),
            ),
            const SizedBox(height: 4),
            Center(
              child: Text(
                user.email,
                style: AppTextStyles.bodySmall
                    .copyWith(color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: OutlinedButton(
                onPressed: () =>
                    AppSnackbar.showInfo(context, 'Edit profile coming soon'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('Edit Profile'),
              ),
            ),
          ],
          const SizedBox(height: 28),
          // Account section
          const _SectionHeader(title: 'Account'),
          _SettingsTile(
            icon: Icons.person_outline,
            label: 'Personal Information',
            onTap: () =>
                AppSnackbar.showInfo(context, 'Coming soon'),
          ),
          _SettingsTile(
            icon: Icons.lock_outline,
            label: 'Change Password',
            onTap: () =>
                AppSnackbar.showInfo(context, 'Coming soon'),
          ),
          const SizedBox(height: 20),
          // Preferences section
          const _SectionHeader(title: 'Preferences'),
          _ToggleTile(
            icon: Icons.dark_mode_outlined,
            label: 'Dark Mode',
            value: true,
            onChanged: (_) =>
                AppSnackbar.showInfo(context, 'Theme toggle coming soon'),
          ),
          _ToggleTile(
            icon: Icons.notifications_outlined,
            label: 'Notifications',
            value: false,
            onChanged: (_) =>
                AppSnackbar.showInfo(context, 'Notifications coming soon'),
          ),
          const SizedBox(height: 20),
          // Data section
          const _SectionHeader(title: 'Data'),
          _SettingsTile(
            icon: Icons.download_outlined,
            label: 'Export Tasks',
            onTap: () =>
                AppSnackbar.showInfo(context, 'Export coming soon'),
          ),
          const Divider(height: 40, color: AppColors.border),
          // Sign out
          AppButton(
            text: 'Sign Out',
            variant: AppButtonVariant.danger,
            icon: Icons.logout,
            onPressed: () => _showSignOutDialog(context),
          ),
        ],
      ),
    );
  }

  void _showSignOutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Sign out?'),
        content: const Text('You will need to sign in again.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AuthBloc>().add(const AuthLogoutRequested());
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        title.toUpperCase(),
        style: AppTextStyles.caption.copyWith(
          color: AppColors.textMuted,
          letterSpacing: 1.2,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors.textSecondary),
      title: Text(label, style: AppTextStyles.body),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted),
      onTap: onTap,
    );
  }
}

class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors.textSecondary),
      title: Text(label, style: AppTextStyles.body),
      trailing: Switch(
        value: value,
        activeThumbColor: AppColors.primary,
        activeTrackColor: AppColors.primaryLight,
        onChanged: onChanged,
      ),
    );
  }
}
