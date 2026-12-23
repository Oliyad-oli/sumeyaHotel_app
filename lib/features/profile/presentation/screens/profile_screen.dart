import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/routing/app_routes.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/core/utils/currency_formatter.dart';
import 'package:sumeya_hotel_app/core/widgets/sumeya_primary_button.dart';
import 'package:sumeya_hotel_app/data/models/auth_user.dart';
import 'package:sumeya_hotel_app/data/models/booking.dart';
import 'package:sumeya_hotel_app/features/authentication/presentation/providers/authentication_provider.dart';
import 'package:sumeya_hotel_app/features/authentication/presentation/screens/authentication_screen.dart';
import 'package:sumeya_hotel_app/features/bookings/presentation/providers/bookings_provider.dart';
import 'package:sumeya_hotel_app/features/profile/presentation/providers/profile_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  final bool isEmbedded;

  const ProfileScreen({super.key, this.isEmbedded = false});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(authenticationProvider.notifier).initialize();
        ref.read(bookingsProvider.notifier).loadRemoteBookings();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authenticationProvider);
    final user = authState.user;

    final body = user == null
        ? const AuthenticationScreen(isEmbedded: true)
        : _ProfileView(
            user: user,
            isLoading: authState.isLoading,
            onEditProfile: () => _showEditProfile(context, user),
            onLogout: () async {
              await ref.read(authenticationProvider.notifier).logout();
              if (context.mounted) {
                context.go(AppRoutes.login);
              }
            },
          );

    if (widget.isEmbedded) {
      return ColoredBox(
        color: AppColors.ivory,
        child: SafeArea(child: body),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: SafeArea(child: body),
    );
  }

  Future<void> _showEditProfile(BuildContext context, AuthUser user) async {
    final edit = await showModalBottomSheet<ProfileEditData>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXl),
        ),
      ),
      builder: (_) => _EditProfileSheet(user: user),
    );

    if (edit != null && mounted) {
      final result = await ref
          .read(authenticationProvider.notifier)
          .updateProfile(
            name: edit.name,
            phone: edit.phone,
            nationality: edit.nationality,
          );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.user == null
                ? result.error ?? 'Could not update profile.'
                : 'Your profile has been updated.',
          ),
          backgroundColor: result.user == null
              ? AppColors.error
              : AppColors.emerald,
        ),
      );
    }
  }
}

class ProfileEditData {
  final String name;
  final String phone;
  final String nationality;

  const ProfileEditData({
    required this.name,
    required this.phone,
    required this.nationality,
  });
}

class _EditProfileSheet extends StatefulWidget {
  final AuthUser user;

  const _EditProfileSheet({required this.user});

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _nationalityController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _phoneController = TextEditingController(text: widget.user.phone);
    _nationalityController = TextEditingController(
      text: widget.user.nationality,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _nationalityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        top: AppSpacing.md,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.md,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Edit Personal Information',
              style: AppTypography.headlineMedium(),
            ),
            const SizedBox(height: AppSpacing.md),
            _ProfileField(
              controller: _nameController,
              label: 'Full name',
              icon: Icons.person_outline_rounded,
            ),
            _ProfileField(
              controller: _phoneController,
              label: 'Phone number',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
            ),
            _ProfileField(
              controller: _nationalityController,
              label: 'Nationality',
              icon: Icons.public_rounded,
            ),
            const SizedBox(height: AppSpacing.sm),
            SumeyaPrimaryButton(
              label: 'Save Changes',
              backgroundColor: AppColors.emerald,
              onPressed: () {
                if (_formKey.currentState?.validate() ?? false) {
                  Navigator.pop(
                    context,
                    ProfileEditData(
                      name: _nameController.text,
                      phone: _phoneController.text,
                      nationality: _nationalityController.text,
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileView extends ConsumerWidget {
  final AuthUser user;
  final bool isLoading;
  final VoidCallback onEditProfile;
  final VoidCallback onLogout;

  const _ProfileView({
    required this.user,
    required this.isLoading,
    required this.onEditProfile,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(bookingsProvider).bookings;
    final preferences = ref.watch(profilePreferencesProvider);
    final preferenceNotifier = ref.read(profilePreferencesProvider.notifier);
    final now = DateTime.now();
    final upcoming = bookings
        .where(
          (booking) =>
              booking.status == BookingStatus.confirmed &&
              !booking.checkInDate.isBefore(now),
        )
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ProfileHero(
                user: user,
                isLoading: isLoading,
                onEdit: onEditProfile,
              ),
              const SizedBox(height: AppSpacing.lg),
              _SectionTitle(
                title: 'Upcoming Reservations',
                actionLabel: 'View History',
                onAction: () => context.push(AppRoutes.bookingHistory),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (upcoming.isEmpty)
                const _EmptyCard(
                  icon: Icons.calendar_month_outlined,
                  title: 'No upcoming stays',
                  message:
                      'Your confirmed future reservations will appear here.',
                )
              else
                for (final booking in upcoming)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _BookingCard(
                      booking: booking,
                      onTap: () => context.push(
                        AppRoutes.bookingDetailsPath(booking.id),
                      ),
                    ),
                  ),
              const SizedBox(height: AppSpacing.lg),
              _SectionTitle(
                title: 'Booking History',
                actionLabel: 'See All',
                onAction: () => context.push(AppRoutes.bookingHistory),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (bookings.isEmpty)
                const _EmptyCard(
                  icon: Icons.history_rounded,
                  title: 'No reservation history',
                  message: 'Completed and cancelled stays will appear here.',
                )
              else
                for (final booking in bookings.take(3))
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _BookingCard(
                      booking: booking,
                      onTap: () => context.push(
                        AppRoutes.bookingDetailsPath(booking.id),
                      ),
                    ),
                  ),
              const SizedBox(height: AppSpacing.lg),
              _SectionTitle(
                title: 'Account Settings',
                actionLabel: 'All Settings',
                onAction: () => context.push(AppRoutes.settings),
              ),
              const SizedBox(height: AppSpacing.sm),
              _SettingsCard(
                children: [
                  _SettingsTile(
                    icon: Icons.settings_outlined,
                    title: 'Open Settings',
                    subtitle: 'Appearance, security, privacy, and more',
                    trailing: IconButton(
                      icon: const Icon(Icons.chevron_right_rounded),
                      onPressed: () => context.push(AppRoutes.settings),
                    ),
                  ),
                  const Divider(height: 1),
                  _SettingsTile(
                    icon: Icons.language_rounded,
                    title: 'Language',
                    subtitle: preferences.language.label,
                    trailing: DropdownButtonHideUnderline(
                      child: DropdownButton<ProfileLanguage>(
                        value: preferences.language,
                        items: ProfileLanguage.values
                            .map(
                              (language) => DropdownMenuItem(
                                value: language,
                                child: Text(language.label),
                              ),
                            )
                            .toList(),
                        onChanged: (language) {
                          if (language != null) {
                            preferenceNotifier.setLanguage(language);
                          }
                        },
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  _SettingsTile(
                    icon: Icons.notifications_active_outlined,
                    title: 'Booking notifications',
                    subtitle: 'Confirmation and stay reminders',
                    trailing: Switch(
                      value: preferences.bookingNotifications,
                      onChanged: preferenceNotifier.setBookingNotifications,
                    ),
                  ),
                  const Divider(height: 1),
                  _SettingsTile(
                    icon: Icons.room_service_outlined,
                    title: 'Service notifications',
                    subtitle: 'Hotel service updates',
                    trailing: Switch(
                      value: preferences.serviceNotifications,
                      onChanged: preferenceNotifier.setServiceNotifications,
                    ),
                  ),
                  const Divider(height: 1),
                  _SettingsTile(
                    icon: Icons.local_offer_outlined,
                    title: 'Promotional notifications',
                    subtitle: 'Offers and seasonal packages',
                    trailing: Switch(
                      value: preferences.promotionalNotifications,
                      onChanged: preferenceNotifier.setPromotionalNotifications,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (dialogContext) => AlertDialog(
                              title: Text(
                                'Sign Out',
                                style: AppTypography.titleLarge(),
                              ),
                              content: Text(
                                'Are you sure you want to sign out of Sumeya Hotel?',
                                style: AppTypography.bodyMedium(),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(dialogContext, false),
                                  child: const Text('Cancel'),
                                ),
                                ElevatedButton(
                                  onPressed: () =>
                                      Navigator.pop(dialogContext, true),
                                  style: ElevatedButton.styleFrom(
                                    minimumSize: const Size(0, 40),
                                    backgroundColor: AppColors.crimson,
                                    foregroundColor: AppColors.white,
                                  ),
                                  child: const Text('Sign Out'),
                                ),
                              ],
                            ),
                          );
                          if (confirmed == true) {
                            onLogout();
                          }
                        },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.crimson,
                    side: const BorderSide(color: AppColors.crimson),
                  ),
                  child: const Text('Sign Out'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileHero extends StatelessWidget {
  final AuthUser user;
  final bool isLoading;
  final VoidCallback onEdit;

  const _ProfileHero({
    required this.user,
    required this.isLoading,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final initials = user.name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.emerald,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: AppColors.goldPale,
                child: Text(
                  initials,
                  style: AppTypography.headlineMedium(color: AppColors.emerald),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      style: AppTypography.headlineMedium(
                        color: AppColors.white,
                      ),
                    ),
                    Text(
                      user.role.label,
                      style: AppTypography.labelLarge(
                        color: AppColors.goldLight,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _ProfileInfoRow(icon: Icons.email_outlined, label: user.email),
          const SizedBox(height: 6),
          _ProfileInfoRow(icon: Icons.phone_outlined, label: user.phone),
          const SizedBox(height: 6),
          _ProfileInfoRow(icon: Icons.public_rounded, label: user.nationality),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton(
            onPressed: isLoading ? null : onEdit,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.white,
              side: const BorderSide(color: AppColors.goldLight),
            ),
            child: const Text('Edit Profile'),
          ),
        ],
      ),
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ProfileInfoRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.goldLight),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: AppTypography.bodyMedium(color: AppColors.white),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  const _SectionTitle({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: AppTypography.headlineMedium())),
        TextButton(onPressed: onAction, child: Text(actionLabel)),
      ],
    );
  }
}

class _BookingCard extends StatelessWidget {
  final Booking booking;
  final VoidCallback onTap;

  const _BookingCard({required this.booking, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(color: AppColors.borderWarm),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.goldPale,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: const Icon(Icons.hotel_outlined, color: AppColors.emerald),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    booking.reference,
                    style: AppTypography.mono(color: AppColors.emerald)
                        .copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    '${CurrencyFormatter.formatMediumDate(booking.checkInDate)} '
                    '→ ${CurrencyFormatter.formatMediumDate(booking.checkOutDate)}',
                    style: AppTypography.bodyMedium(),
                  ),
                  Text(
                    'Room ${booking.roomNumber} · '
                    '${CurrencyFormatter.formatEtb(booking.totalAmountEtb)}',
                    style: AppTypography.titleMedium(color: AppColors.goldHover)
                        .copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;

  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.borderWarm),
      ),
      child: Column(children: children),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget trailing;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.emerald),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.titleMedium()),
                Text(subtitle, style: AppTypography.bodyMedium()),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const _EmptyCard({
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.borderWarm),
      ),
      child: Column(
        children: [
          Icon(icon, size: 42, color: AppColors.emerald),
          const SizedBox(height: AppSpacing.sm),
          Text(title, style: AppTypography.titleMedium()),
          const SizedBox(height: 4),
          Text(
            message,
            style: AppTypography.bodyMedium(),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;

  const _ProfileField({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: (value) => value == null || value.trim().isEmpty
            ? 'This field is required'
            : null,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          filled: true,
          fillColor: AppColors.ivory,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
        ),
      ),
    );
  }
}
