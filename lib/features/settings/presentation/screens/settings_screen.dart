import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sumeya_hotel_app/core/config/supabase_config.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/routing/app_routes.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/core/widgets/sumeya_primary_button.dart';
import 'package:sumeya_hotel_app/data/models/auth_user.dart';
import 'package:sumeya_hotel_app/features/authentication/presentation/providers/authentication_provider.dart';
import 'package:sumeya_hotel_app/features/profile/presentation/providers/profile_provider.dart';
import 'package:sumeya_hotel_app/features/settings/presentation/providers/settings_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Module 14: Settings and General Features (frontend-only, local state).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authenticationProvider).user;
    final settings = ref.watch(settingsProvider);
    final profilePrefs = ref.watch(profilePreferencesProvider);
    final profileNotifier = ref.read(profilePreferencesProvider.notifier);
    final settingsNotifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle('Application Settings'),
                  const SizedBox(height: AppSpacing.sm),
                  _SettingsCard(children: [
                    _ActionTile(
                      icon: Icons.person_outline_rounded,
                      title: 'Profile Settings',
                      subtitle: user == null ? 'Sign in to manage your profile' : 'Edit your personal information',
                      onTap: () => context.push(AppRoutes.profile),
                    ),
                    const Divider(height: 1),
                    _ActionTile(
                      icon: Icons.manage_accounts_outlined,
                      title: 'Account Settings',
                      subtitle: user == null ? 'No signed-in account' : 'Signed in as ${user.email}',
                      onTap: () => _showAccountInfo(context, ref),
                    ),
                    const Divider(height: 1),
                    _ActionTile(
                      icon: Icons.notifications_outlined,
                      title: 'Notification Preferences',
                      subtitle: 'Booking, service, and promotional alerts',
                      onTap: () => _showNotificationPreferences(context, ref),
                    ),
                    const Divider(height: 1),
                    _LanguageTile(
                      value: profilePrefs.language,
                      onChanged: profileNotifier.setLanguage,
                    ),
                    const Divider(height: 1),
                    _ThemeTile(
                      mode: settings.themeMode,
                      onChanged: settingsNotifier.setThemeMode,
                    ),
                  ]),
                  const SizedBox(height: AppSpacing.lg),
                  _sectionTitle('Appearance'),
                  const SizedBox(height: AppSpacing.sm),
                  _SettingsCard(children: [
                    RadioGroup<ThemeMode>(
                      groupValue: settings.themeMode,
                      onChanged: (v) {
                        if (v != null) settingsNotifier.setThemeMode(v);
                      },
                      child: Column(
                        children: [
                          _RadioTile<ThemeMode>(
                            icon: Icons.light_mode_outlined,
                            title: 'Light mode',
                            subtitle: 'Bright Sumeya Hotel theme',
                            value: ThemeMode.light,
                          ),
                          const Divider(height: 1),
                          _RadioTile<ThemeMode>(
                            icon: Icons.dark_mode_outlined,
                            title: 'Dark mode',
                            subtitle: 'Low-light theme for evening use',
                            value: ThemeMode.dark,
                          ),
                          const Divider(height: 1),
                          _RadioTile<ThemeMode>(
                            icon: Icons.brightness_auto_outlined,
                            title: 'System default',
                            subtitle: 'Follow device appearance setting',
                            value: ThemeMode.system,
                          ),
                        ],
                      ),
                    ),
                  ]),
                  const SizedBox(height: AppSpacing.lg),
                  _sectionTitle('Security'),
                  const SizedBox(height: AppSpacing.sm),
                  _SettingsCard(children: [
                    _ActionTile(
                      icon: Icons.lock_outline_rounded,
                      title: 'Change Password',
                      subtitle: 'Update your password (local demo)',
                      onTap: () => _showChangePassword(context),
                    ),
                    const Divider(height: 1),
                    _ActionTile(
                      icon: Icons.privacy_tip_outlined,
                      title: 'Privacy Information',
                      subtitle: 'How guest information is handled',
                      onTap: () => _showInfoSheet(
                        context,
                        title: 'Privacy Information',
                        icon: Icons.privacy_tip_outlined,
                        content: _privacyText,
                      ),
                    ),
                    const Divider(height: 1),
                    _ActionTile(
                      icon: Icons.description_outlined,
                      title: 'Terms and Conditions',
                      subtitle: 'Booking and app usage terms',
                      onTap: () => _showInfoSheet(
                        context,
                        title: 'Terms and Conditions',
                        icon: Icons.description_outlined,
                        content: _termsText,
                      ),
                    ),
                    const Divider(height: 1),
                    _ActionTile(
                      icon: Icons.logout_rounded,
                      title: 'Sign Out',
                      subtitle: 'Sign out of this device',
                      titleColor: AppColors.crimson,
                      iconColor: AppColors.crimson,
                      onTap: () => _confirmLogout(context, ref),
                    ),
                  ]),
                  const SizedBox(height: AppSpacing.lg),
                  _sectionTitle('General'),
                  const SizedBox(height: AppSpacing.sm),
                  _SettingsCard(children: [
                    _ActionTile(
                      icon: Icons.info_outline_rounded,
                      title: 'About This App',
                      subtitle: 'Sumeya Hotel mobile application',
                      onTap: () => _showAbout(context),
                    ),
                  ]),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static Widget _sectionTitle(String title) {
    return Text(title, style: AppTypography.headlineMedium());
  }

  static void _showAccountInfo(BuildContext context, WidgetRef ref) {
    final user = ref.read(authenticationProvider).user;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Account Settings', style: AppTypography.titleLarge()),
        content: user == null
            ? Text('No account is signed in. Sign in to manage account details.', style: AppTypography.bodyMedium())
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _infoLine('Name', user.name),
                  _infoLine('Email', user.email),
                  _infoLine('Phone', user.phone),
                  _infoLine('Role', user.role.label),
                  const SizedBox(height: AppSpacing.sm),
                  Text('Profile and account details are managed from your profile.', style: AppTypography.bodyMedium(color: AppColors.textMuted)),
                ],
              ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Close')),
          if (user != null)
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                context.push(AppRoutes.profile);
              },
              style: ElevatedButton.styleFrom(minimumSize: const Size(0, 40), backgroundColor: AppColors.emerald),
              child: const Text('Open Profile'),
            ),
        ],
      ),
    );
  }

  static void _showNotificationPreferences(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusXl)),
      ),
      builder: (sheetContext) => Consumer(
        builder: (context, ref, _) {
          final prefs = ref.watch(profilePreferencesProvider);
          final notifier = ref.read(profilePreferencesProvider.notifier);
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Notification Preferences', style: AppTypography.headlineMedium()),
                const SizedBox(height: AppSpacing.sm),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Booking notifications'),
                  subtitle: const Text('Confirmation and stay reminders'),
                  value: prefs.bookingNotifications,
                  onChanged: notifier.setBookingNotifications,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Service notifications'),
                  subtitle: const Text('Hotel service request updates'),
                  value: prefs.serviceNotifications,
                  onChanged: notifier.setServiceNotifications,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Promotional notifications'),
                  subtitle: const Text('Offers and seasonal packages'),
                  value: prefs.promotionalNotifications,
                  onChanged: notifier.setPromotionalNotifications,
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.emerald),
                    child: const Text('Done'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  static void _showChangePassword(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final newController = TextEditingController();
    final confirmController = TextEditingController();
    var obscure = true;
    var loading = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusXl)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (innerContext, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            top: AppSpacing.lg,
            bottom: MediaQuery.viewInsetsOf(innerContext).bottom + AppSpacing.lg,
          ),
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Change Password', style: AppTypography.headlineMedium()),
                  const SizedBox(height: 4),
                  Text('Enter a new password for your account.', style: AppTypography.bodyMedium()),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: newController,
                    obscureText: obscure,
                    decoration: InputDecoration(
                      labelText: 'New password',
                      prefixIcon: const Icon(Icons.lock_reset_rounded),
                      suffixIcon: IconButton(
                        icon: Icon(obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                        onPressed: () => setSheetState(() => obscure = !obscure),
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Required';
                      if (v.length < 8) return 'Use at least 8 characters';
                      if (!v.contains(RegExp(r'[A-Z]')) || !v.contains(RegExp(r'[0-9]'))) {
                        return 'Use an uppercase letter and a number';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextFormField(
                    controller: confirmController,
                    obscureText: obscure,
                    decoration: const InputDecoration(labelText: 'Confirm new password', prefixIcon: Icon(Icons.lock_outline_rounded)),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Required';
                      if (v != newController.text) return 'Passwords do not match';
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SumeyaPrimaryButton(
                    label: loading ? 'Updating...' : 'Update Password',
                    backgroundColor: AppColors.emerald,
                    onPressed: loading
                        ? null
                        : () async {
                            if (!(formKey.currentState?.validate() ?? false)) return;
                            setSheetState(() => loading = true);
                            try {
                              if (!SupabaseConfig.isConfigured) {
                                throw const AuthException('Supabase is not configured for this build.');
                              }
                              final client = Supabase.instance.client;
                              final user = client.auth.currentUser;
                              if (user == null) {
                                throw const AuthException('Please sign in again to change your password.');
                              }
                              await client.auth.updateUser(UserAttributes(password: newController.text));
                              if (!sheetContext.mounted) return;
                              Navigator.pop(sheetContext);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Password updated successfully.'), backgroundColor: AppColors.emerald),
                              );
                            } catch (e) {
                              setSheetState(() => loading = false);
                              if (!sheetContext.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(e is AuthException ? e.message : 'Unable to update password right now.'),
                                  backgroundColor: AppColors.error,
                                ),
                              );
                            }
                          },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static void _showInfoSheet(
    BuildContext context, {
    required String title,
    required IconData icon,
    required String content,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusXl)),
      ),
      builder: (sheetContext) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        minChildSize: 0.4,
        maxChildSize: 0.92,
        builder: (context, scrollController) => Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ListView(
            controller: scrollController,
            children: [
              Row(children: [
                Icon(icon, color: AppColors.emerald),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: Text(title, style: AppTypography.headlineMedium())),
              ]),
              const SizedBox(height: AppSpacing.md),
              Text(content, style: AppTypography.bodyMedium()),
            ],
          ),
        ),
      ),
    );
  }

  static Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Sign Out', style: AppTypography.titleLarge()),
        content: Text('Are you sure you want to sign out of Sumeya Hotel?', style: AppTypography.bodyMedium()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(minimumSize: const Size(0, 40), backgroundColor: AppColors.crimson),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await ref.read(authenticationProvider.notifier).logout();
      if (context.mounted) context.go(AppRoutes.login);
    }
  }

  static void _showAbout(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('About Sumeya Hotel App', style: AppTypography.titleLarge()),
        content: Text(
          'Sumeya Hotel mobile application frontend.\n\nThis demo build uses local mock data and local state only. Booking, payment, dashboard, and settings actions are simulated for frontend review.',
          style: AppTypography.bodyMedium(),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Close')),
        ],
      ),
    );
  }

  static Widget _infoLine(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 70, child: Text(label, style: AppTypography.bodyMedium(color: AppColors.textMuted))),
        Expanded(child: Text(value, style: AppTypography.bodyMedium())),
      ]),
    );
  }

  static const _privacyText =
      'Sumeya Hotel values guest privacy.\n\n'
      '• Information you provide (name, contact details, booking details, and requests) is used to manage reservations and improve guest service.\n'
      '• This frontend demo stores data locally on the device/session for demonstration only and does not transmit it to a live backend.\n'
      '• In a production release, personal data should be processed securely, with access limited to authorized hotel staff.\n'
      '• Guests may request correction of personal details through their profile or hotel reception.\n\n'
      'For privacy questions, contact reservations@sumeyahotel.et or call +251 91 103 8120.';

  static const _termsText =
      'By using the Sumeya Hotel app, you agree to the following demo terms:\n\n'
      '1. Reservations: Booking confirmations, availability, and prices shown in this frontend demo are simulated with local mock data.\n'
      '2. Check-in/Check-out: Standard check-in is 2:00 PM and check-out is 11:00 AM unless otherwise arranged with reception.\n'
      '3. Payments: Payment confirmation and receipts in this demo are simulated and do not process real transactions.\n'
      '4. Guest Conduct: Sumeya Hotel is a 100% smoke-free property. Guests are expected to follow hotel policies.\n'
      '5. Cancellations: Cancellation behavior shown in this app is for demonstration; actual hotel policy applies in production.\n'
      '6. Accuracy: Hotel staff will confirm final reservation and service details.\n\n'
      'For assistance, contact Sumeya Hotel reception at +251 91 103 8120.';
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: Column(children: children),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? titleColor;
  final Color? iconColor;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.titleColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: iconColor ?? AppColors.emerald),
      title: Text(title, style: AppTypography.titleMedium(color: titleColor ?? AppColors.emerald)),
      subtitle: Text(subtitle, style: AppTypography.bodyMedium()),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}

class _LanguageTile extends StatelessWidget {
  final ProfileLanguage value;
  final ValueChanged<ProfileLanguage> onChanged;
  const _LanguageTile({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.language_rounded, color: AppColors.emerald),
      title: Text('Language', style: AppTypography.titleMedium()),
      subtitle: Text(value.label, style: AppTypography.bodyMedium()),
      trailing: DropdownButtonHideUnderline(
        child: DropdownButton<ProfileLanguage>(
          value: value,
          items: ProfileLanguage.values
              .map((l) => DropdownMenuItem(value: l, child: Text(l.label)))
              .toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}

class _ThemeTile extends StatelessWidget {
  final ThemeMode mode;
  final ValueChanged<ThemeMode> onChanged;
  const _ThemeTile({required this.mode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    String label;
    switch (mode) {
      case ThemeMode.light:
        label = 'Light';
        break;
      case ThemeMode.dark:
        label = 'Dark';
        break;
      case ThemeMode.system:
        label = 'System default';
        break;
    }
    return ListTile(
      leading: const Icon(Icons.palette_outlined, color: AppColors.emerald),
      title: Text('Theme', style: AppTypography.titleMedium()),
      subtitle: Text(label, style: AppTypography.bodyMedium()),
      trailing: DropdownButtonHideUnderline(
        child: DropdownButton<ThemeMode>(
          value: mode,
          items: const [
            DropdownMenuItem(value: ThemeMode.light, child: Text('Light')),
            DropdownMenuItem(value: ThemeMode.dark, child: Text('Dark')),
            DropdownMenuItem(value: ThemeMode.system, child: Text('System')),
          ],
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}

class _RadioTile<T> extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final T value;

  const _RadioTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return RadioListTile<T>(
      value: value,
      secondary: Icon(icon, color: AppColors.emerald),
      title: Text(title, style: AppTypography.titleMedium()),
      subtitle: Text(subtitle, style: AppTypography.bodyMedium()),
      controlAffinity: ListTileControlAffinity.trailing,
    );
  }
}
