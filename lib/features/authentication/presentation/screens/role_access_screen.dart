import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/routing/app_routes.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/core/widgets/sumeya_primary_button.dart';
import 'package:sumeya_hotel_app/data/models/auth_user.dart';
import 'package:sumeya_hotel_app/features/authentication/presentation/providers/authentication_provider.dart';

class RoleAccessScreen extends ConsumerStatefulWidget {
  final String roleName;

  const RoleAccessScreen({super.key, required this.roleName});

  @override
  ConsumerState<RoleAccessScreen> createState() => _RoleAccessScreenState();
}

class _RoleAccessScreenState extends ConsumerState<RoleAccessScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(authenticationProvider.notifier).initialize();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authenticationProvider);
    final role = AuthRoleX.fromString(widget.roleName);
    final user = authState.user;

    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(title: Text('${role.label} Access')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: authState.isLoading
                ? const CircularProgressIndicator()
                : user == null
                ? _SignedOutView(onSignIn: () => context.go(AppRoutes.auth))
                : user.role != role
                ? _WrongRoleView(
                    role: role,
                    onSignOut: () async {
                      await ref.read(authenticationProvider.notifier).logout();
                      if (context.mounted) context.go(AppRoutes.auth);
                    },
                  )
                : _RoleView(
                    role: role,
                    user: user,
                    onContinue: () => context.go(
                      role == AuthRole.admin
                          ? AppRoutes.adminDashboard
                          : role == AuthRole.cashier
                          ? AppRoutes.cashierDashboard
                          : role == AuthRole.manager
                          ? AppRoutes.managerDashboard
                          : AppRoutes.home,
                    ),
                    onSignOut: () async {
                      await ref.read(authenticationProvider.notifier).logout();
                      if (context.mounted) context.go(AppRoutes.auth);
                    },
                  ),
          ),
        ),
      ),
    );
  }
}

class _RoleView extends StatelessWidget {
  final AuthRole role;
  final AuthUser user;
  final VoidCallback onContinue;
  final VoidCallback onSignOut;

  const _RoleView({
    required this.role,
    required this.user,
    required this.onContinue,
    required this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    final descriptions = {
      AuthRole.admin:
          'Admin account ready. Manage rooms, bookings, customers, employees, services, reports, and hotel settings.',
      AuthRole.cashier:
          'Cashier account ready. Manage payments, review booking balances, confirm transactions, and view receipts.',
      AuthRole.manager:
          'Manager account ready. Review hotel performance, revenue, occupancy, staff, and operational activity.',

      AuthRole.guest: 'Guest account ready.',
    };
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          border: Border.all(color: AppColors.borderWarm),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.verified_user_rounded,
              size: 72,
              color: AppColors.emerald,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              '${role.label} Sign-In Successful',
              style: AppTypography.headlineMedium(),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'Signed in as ${user.name}',
              style: AppTypography.titleMedium(),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              descriptions[role]!,
              style: AppTypography.bodyMedium(),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            SumeyaPrimaryButton(
              label: 'Continue to Hotel App',
              onPressed: onContinue,
              backgroundColor: AppColors.emerald,
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton(onPressed: onSignOut, child: const Text('Sign Out')),
          ],
        ),
      ),
    );
  }
}

class _SignedOutView extends StatelessWidget {
  final VoidCallback onSignIn;

  const _SignedOutView({required this.onSignIn});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.lock_outline_rounded,
            size: 72,
            color: AppColors.emerald,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Sign in required',
            style: AppTypography.headlineMedium(),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Your authenticated role session is not available.',
            style: AppTypography.bodyMedium(),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.lg),
          SumeyaPrimaryButton(
            label: 'Go to Sign In',
            onPressed: onSignIn,
            backgroundColor: AppColors.emerald,
          ),
        ],
      ),
    );
  }
}

class _WrongRoleView extends StatelessWidget {
  final AuthRole role;
  final VoidCallback onSignOut;

  const _WrongRoleView({required this.role, required this.onSignOut});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.block_rounded, size: 72, color: AppColors.error),
          const SizedBox(height: AppSpacing.md),
          Text(
            '${role.label} access unavailable',
            style: AppTypography.headlineMedium(),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'The signed-in account does not have this role.',
            style: AppTypography.bodyMedium(),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton(onPressed: onSignOut, child: const Text('Sign Out')),
        ],
      ),
    );
  }
}
