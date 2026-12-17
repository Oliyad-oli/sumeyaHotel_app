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

enum AuthMode { login, register, reset }

class AuthenticationScreen extends ConsumerStatefulWidget {
  final AuthMode initialMode;
  final bool isEmbedded;

  const AuthenticationScreen({
    super.key,
    this.initialMode = AuthMode.login,
    this.isEmbedded = false,
  });

  @override
  ConsumerState<AuthenticationScreen> createState() =>
      _AuthenticationScreenState();
}

class _AuthenticationScreenState extends ConsumerState<AuthenticationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController(text: 'guest@sumeyahotel.et');
  final _phoneController = TextEditingController(text: '+251 91 ');
  final _nationalityController = TextEditingController(text: 'Ethiopia');
  final _passwordController = TextEditingController(text: 'Sumeya@2026');
  final _confirmPasswordController = TextEditingController();

  late AuthMode _mode;
  bool _passwordVisible = false;
  bool _resetComplete = false;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(authenticationProvider.notifier).initialize();
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _nationalityController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final notifier = ref.read(authenticationProvider.notifier);
    if (_mode == AuthMode.login) {
      final result = await notifier.login(
        _emailController.text,
        _passwordController.text,
      );
      if (!mounted || result.user == null) return;
      _navigateForRole(result.user!.role);
      return;
    }
    if (_mode == AuthMode.register) {
      final result = await notifier.register(
        name: _nameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        nationality: _nationalityController.text,
        password: _passwordController.text,
      );
      if (!mounted || result.user == null) return;
      _navigateForRole(result.user!.role);
      return;
    }
    final result = await notifier.resetPassword(
      email: _emailController.text,
      newPassword: _passwordController.text,
    );
    if (!mounted || result.user == null) return;
    setState(() => _resetComplete = true);
  }

  void _navigateForRole(AuthRole role) {
    if (role == AuthRole.guest) {
      context.go(AppRoutes.home);
    } else {
      context.go(AppRoutes.roleAccessPath(role.name));
    }
  }

  Future<void> _quickLogin(AuthRole role) async {
    final emails = {
      AuthRole.guest: 'guest@sumeyahotel.et',
      AuthRole.cashier: 'cashier@sumeyahotel.et',
      AuthRole.manager: 'manager@sumeyahotel.et',
      AuthRole.admin: 'admin@sumeyahotel.et',
    };
    final result = await ref
        .read(authenticationProvider.notifier)
        .login(emails[role]!, 'Sumeya@2026');
    if (!mounted || result.user == null) return;
    _navigateForRole(result.user!.role);
  }

  Future<void> _logout() async {
    await ref.read(authenticationProvider.notifier).logout();
  }

  void _setMode(AuthMode mode) {
    ref.read(authenticationProvider.notifier).clearError();
    setState(() {
      _mode = mode;
      _resetComplete = false;
      _passwordVisible = false;
      _confirmPasswordController.clear();
      if (mode == AuthMode.reset) {
        _passwordController.clear();
      } else {
        _passwordController.text = 'Sumeya@2026';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authenticationProvider);
    final body = authState.isLoading && !authState.isInitialized
        ? const Center(child: CircularProgressIndicator())
        : authState.user != null
        ? _AccountView(
            user: authState.user!,
            isLoading: authState.isLoading,
            onLogout: _logout,
          )
        : _AuthForm(
            mode: _mode,
            formKey: _formKey,
            nameController: _nameController,
            emailController: _emailController,
            phoneController: _phoneController,
            nationalityController: _nationalityController,
            passwordController: _passwordController,
            confirmPasswordController: _confirmPasswordController,
            passwordVisible: _passwordVisible,
            resetComplete: _resetComplete,
            isLoading: authState.isLoading,
            error: authState.error,
            onPasswordVisibilityChanged: () =>
                setState(() => _passwordVisible = !_passwordVisible),
            onModeChanged: _setMode,
            onSubmit: _submit,
            onQuickLogin: _quickLogin,
          );

    if (widget.isEmbedded) {
      return ColoredBox(
        color: AppColors.ivory,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: body,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(
        title: Text(authState.user == null ? 'Account Access' : 'My Account'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: body,
          ),
        ),
      ),
    );
  }
}

class _AuthForm extends StatelessWidget {
  final AuthMode mode;
  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController phoneController;
  final TextEditingController nationalityController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final bool passwordVisible;
  final bool resetComplete;
  final bool isLoading;
  final String? error;
  final VoidCallback onPasswordVisibilityChanged;
  final ValueChanged<AuthMode> onModeChanged;
  final VoidCallback onSubmit;
  final ValueChanged<AuthRole> onQuickLogin;

  const _AuthForm({
    required this.mode,
    required this.formKey,
    required this.nameController,
    required this.emailController,
    required this.phoneController,
    required this.nationalityController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.passwordVisible,
    required this.resetComplete,
    required this.isLoading,
    required this.error,
    required this.onPasswordVisibilityChanged,
    required this.onModeChanged,
    required this.onSubmit,
    required this.onQuickLogin,
  });

  @override
  Widget build(BuildContext context) {
    final title = switch (mode) {
      AuthMode.login => 'Welcome Back',
      AuthMode.register => 'Create Guest Account',
      AuthMode.reset => 'Reset Password',
    };
    final subtitle = switch (mode) {
      AuthMode.login => 'Sign in to manage reservations and your Sumeya stay.',
      AuthMode.register => 'Create an account for faster future reservations.',
      AuthMode.reset => 'Enter your account email and choose a new password.',
    };

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          border: Border.all(color: AppColors.borderWarm),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTypography.headlineMedium()),
            const SizedBox(height: 4),
            Text(subtitle, style: AppTypography.bodyMedium()),
            const SizedBox(height: AppSpacing.md),
            if (mode != AuthMode.reset)
              _ModeTabs(mode: mode, onChanged: onModeChanged),
            if (resetComplete) ...[
              const SizedBox(height: AppSpacing.md),
              const _MessageBox(
                message: 'Your password has been reset. You can now sign in with the new password.',
                isError: false,
              ),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton(
                onPressed: () => onModeChanged(AuthMode.login),
                child: const Text('Return to Sign In'),
              ),
            ] else ...[
              const SizedBox(height: AppSpacing.md),
              if (error != null) ...[
                _MessageBox(message: error!, isError: true),
                const SizedBox(height: AppSpacing.sm),
              ],
              Form(
                key: formKey,
                child: Column(
                  children: [
                    if (mode == AuthMode.register) ...[
                      _AuthField(
                        controller: nameController,
                        label: 'Full name',
                        icon: Icons.person_outline_rounded,
                      ),
                      _AuthField(
                        controller: phoneController,
                        label: 'Phone number',
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                      ),
                      _AuthField(
                        controller: nationalityController,
                        label: 'Nationality',
                        icon: Icons.public_rounded,
                      ),
                    ],
                    _AuthField(
                      controller: emailController,
                      label: 'Email address',
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) => value != null && value.contains('@')
                          ? null
                          : 'Enter a valid email address',
                    ),
                    _AuthField(
                      controller: passwordController,
                      label: mode == AuthMode.reset
                          ? 'New password'
                          : 'Password',
                      icon: Icons.lock_outline_rounded,
                      obscureText: !passwordVisible,
                      suffix: IconButton(
                        onPressed: onPasswordVisibilityChanged,
                        icon: Icon(
                          passwordVisible
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                      ),
                      validator: _passwordValidator,
                    ),
                    if (mode == AuthMode.register || mode == AuthMode.reset)
                      _AuthField(
                        controller: confirmPasswordController,
                        label: 'Confirm password',
                        icon: Icons.lock_reset_rounded,
                        obscureText: !passwordVisible,
                        validator: (value) => value == passwordController.text
                            ? null
                            : 'Passwords do not match',
                      ),
                    if (mode == AuthMode.login)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => onModeChanged(AuthMode.reset),
                          child: const Text('Forgot password?'),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.sm),
                    SumeyaPrimaryButton(
                      label: isLoading
                          ? 'Please Wait...'
                          : switch (mode) {
                              AuthMode.login => 'Sign In',
                              AuthMode.register => 'Create Guest Account',
                              AuthMode.reset => 'Reset Password',
                            },
                      onPressed: isLoading ? null : onSubmit,
                      backgroundColor: AppColors.emerald,
                    ),
                  ],
                ),
              ),
              if (mode == AuthMode.login) ...[
                const SizedBox(height: AppSpacing.lg),
                const Divider(),
                const SizedBox(height: AppSpacing.sm),
                Text('Quick Demo Sign-In', style: AppTypography.titleMedium()),
                const SizedBox(height: 4),
                Text(
                  'Password: Sumeya@2026',
                  style: AppTypography.bodyMedium(),
                ),
                const SizedBox(height: AppSpacing.sm),
                _DemoAccounts(onLogin: onQuickLogin),
              ],
              if (mode == AuthMode.reset)
                TextButton(
                  onPressed: () => onModeChanged(AuthMode.login),
                  child: const Text('Back to Sign In'),
                ),
            ],
          ],
        ),
      ),
    );
  }

  static String? _passwordValidator(String? value) {
    if (value == null || value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    if (!value.contains(RegExp(r'[A-Z]')) ||
        !value.contains(RegExp(r'[0-9]'))) {
      return 'Use an uppercase letter and a number';
    }
    return null;
  }
}

class _ModeTabs extends StatelessWidget {
  final AuthMode mode;
  final ValueChanged<AuthMode> onChanged;

  const _ModeTabs({required this.mode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.sand,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ModeTab(
              label: 'Sign In',
              selected: mode == AuthMode.login,
              onTap: () => onChanged(AuthMode.login),
            ),
          ),
          Expanded(
            child: _ModeTab(
              label: 'Register',
              selected: mode == AuthMode.register,
              onTap: () => onChanged(AuthMode.register),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          border: selected ? Border.all(color: AppColors.borderWarm) : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTypography.labelLarge(
            color: selected ? AppColors.emerald : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}

class _DemoAccounts extends StatelessWidget {
  final ValueChanged<AuthRole> onLogin;

  const _DemoAccounts({required this.onLogin});

  @override
  Widget build(BuildContext context) {
    final accounts = [
      (AuthRole.guest, 'Guest', 'Browse & manage stays'),
      (AuthRole.cashier, 'Cashier', 'Billing & receipts'),
      (AuthRole.manager, 'Manager', 'Occupancy & operations'),
      (AuthRole.admin, 'Admin', 'Hotel governance'),
    ];
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: MediaQuery.sizeOf(context).width >= 480 ? 2 : 1,
      mainAxisSpacing: AppSpacing.sm,
      crossAxisSpacing: AppSpacing.sm,
      childAspectRatio: 2.8,
      children: accounts.map((account) {
        return OutlinedButton(
          onPressed: () => onLogin(account.$1),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.all(AppSpacing.sm),
            alignment: Alignment.centerLeft,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${account.$2} Account',
                style: AppTypography.labelLarge(color: AppColors.emerald),
              ),
              Text(
                account.$3,
                style: AppTypography.bodyMedium().copyWith(fontSize: 12),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _AuthField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffix;
  final String? Function(String?)? validator;

  const _AuthField({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.obscureText = false,
    this.suffix,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        validator:
            validator ??
            (value) => value == null || value.trim().isEmpty
                ? 'This field is required'
                : null,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          suffixIcon: suffix,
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

class _AccountView extends StatelessWidget {
  final AuthUser user;
  final bool isLoading;
  final VoidCallback onLogout;

  const _AccountView({
    required this.user,
    required this.isLoading,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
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
            const CircleAvatar(
              radius: 38,
              backgroundColor: AppColors.emeraldSoft,
              child: Icon(
                Icons.person_rounded,
                size: 42,
                color: AppColors.emerald,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(user.name, style: AppTypography.headlineMedium()),
            Text(
              user.role.label,
              style: AppTypography.labelLarge(color: AppColors.goldHover),
            ),
            const SizedBox(height: AppSpacing.lg),
            _AccountDetail(label: 'Email', value: user.email),
            _AccountDetail(label: 'Phone', value: user.phone),
            _AccountDetail(label: 'Nationality', value: user.nationality),
            const SizedBox(height: AppSpacing.lg),
            SumeyaPrimaryButton(
              label: isLoading ? 'Signing Out...' : 'Sign Out',
              onPressed: isLoading ? null : onLogout,
              backgroundColor: AppColors.crimson,
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountDetail extends StatelessWidget {
  final String label;
  final String value;

  const _AccountDetail({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            child: Text(label, style: AppTypography.bodyMedium()),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTypography.titleMedium(color: AppColors.emerald)
                  .copyWith(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBox extends StatelessWidget {
  final String message;
  final bool isError;

  const _MessageBox({required this.message, required this.isError});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: isError ? const Color(0xFFFFE7E7) : AppColors.emeraldSoft,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Text(
        message,
        style: AppTypography.bodyMedium(
          color: isError ? AppColors.error : AppColors.emerald,
        ),
      ),
    );
  }
}
