import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tennis_score_app/core/di/providers.dart';
import 'package:tennis_score_app/core/utils/app_theme.dart';
import 'package:tennis_score_app/services/user/user_service.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final authService = ref.read(authServiceProvider);
    final userService = ref.read(userServiceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          // Profile tile
          if (user != null) ...[
            _ProfileTile(
              displayName: user.displayName ?? 'User',
              email: user.email ?? '',
              photoUrl: user.photoURL,
            ),
            const SizedBox(height: 24),
          ],

          // Notifications group
          _GroupHeader('Notifications'),
          _NotificationPrefsSection(userService: userService),
          const SizedBox(height: 24),

          // Account group
          _GroupHeader('Account'),
          _SettingsTile(
            icon: Icons.logout_rounded,
            label: 'Sign out',
            color: AppTheme.live,
            onTap: () async {
              await authService.signOut();
            },
          ),
          const SizedBox(height: 32),

          // App info
          Center(
            child: Text(
              'Tennis Live  ·  v1.0.0',
              style: TextStyle(
                color: AppTheme.textSecondary.withValues(alpha: 0.5),
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final String displayName;
  final String email;
  final String? photoUrl;

  const _ProfileTile({
    required this.displayName,
    required this.email,
    this.photoUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: AppTheme.surfaceAlt,
            backgroundImage: photoUrl != null ? NetworkImage(photoUrl!) : null,
            child: photoUrl == null
                ? Text(
                    displayName.substring(0, 1).toUpperCase(),
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  email,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  final String title;
  const _GroupHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppTheme.textSecondary,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  const _SettingsTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = AppTheme.textPrimary,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationPrefsSection extends ConsumerStatefulWidget {
  final UserService userService;
  const _NotificationPrefsSection({required this.userService});

  @override
  ConsumerState<_NotificationPrefsSection> createState() =>
      _NotificationPrefsSectionState();
}

class _NotificationPrefsSectionState
    extends ConsumerState<_NotificationPrefsSection> {
  NotificationPrefs? _prefs;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final p = await widget.userService.getNotificationPrefs();
      if (mounted) {
        setState(() {
          _prefs = p;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _update(NotificationPrefs p) async {
    setState(() => _prefs = p);
    await widget.userService.updateNotificationPrefs(p);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: CircularProgressIndicator(color: AppTheme.accent)),
      );
    }
    if (_prefs == null) {
      return const SizedBox.shrink();
    }

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _PrefToggle(
            label: 'Push notifications',
            value: _prefs!.pushEnabled,
            onChanged: (v) => _update(_prefs!.copyWith(pushEnabled: v)),
          ),
          const Divider(height: 1),
          _PrefToggle(
            label: 'Favourite player alerts',
            value: _prefs!.favouritePlayerAlerts,
            onChanged: (v) =>
                _update(_prefs!.copyWith(favouritePlayerAlerts: v)),
          ),
          const Divider(height: 1),
          _PrefToggle(
            label: 'Match start alerts',
            value: _prefs!.matchStartAlert,
            onChanged: (v) => _update(_prefs!.copyWith(matchStartAlert: v)),
          ),
          const Divider(height: 1),
          _PrefToggle(
            label: 'Set won alerts',
            value: _prefs!.setWonAlert,
            onChanged: (v) => _update(_prefs!.copyWith(setWonAlert: v)),
          ),
          const Divider(height: 1),
          _PrefToggle(
            label: 'Match won alerts',
            value: _prefs!.matchWonAlert,
            onChanged: (v) => _update(_prefs!.copyWith(matchWonAlert: v)),
          ),
          const Divider(height: 1),
          _PrefToggle(
            label: 'Email notifications',
            value: _prefs!.emailEnabled,
            onChanged: (v) => _update(_prefs!.copyWith(emailEnabled: v)),
          ),
        ],
      ),
    );
  }
}

class _PrefToggle extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _PrefToggle({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppTheme.accent,
            activeTrackColor: AppTheme.accent.withValues(alpha: 0.25),
            inactiveThumbColor: AppTheme.textSecondary,
            inactiveTrackColor: AppTheme.surfaceAlt,
          ),
        ],
      ),
    );
  }
}
