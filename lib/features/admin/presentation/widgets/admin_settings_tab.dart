import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/data/models/admin_models.dart';
import 'package:sumeya_hotel_app/features/admin/presentation/providers/admin_provider.dart';
import 'package:sumeya_hotel_app/features/admin/presentation/widgets/admin_shared_widgets.dart';

/// Module 10H: Hotel information, contact details, and local configuration.
class AdminSettingsTab extends ConsumerStatefulWidget {
  const AdminSettingsTab({super.key});

  @override
  ConsumerState<AdminSettingsTab> createState() => _AdminSettingsTabState();
}

class _AdminSettingsTabState extends ConsumerState<AdminSettingsTab> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _addressController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _checkInController;
  late final TextEditingController _checkOutController;
  late final TextEditingController _vatController;
  late final TextEditingController _serviceChargeController;
  late bool _smokeFree;
  late bool _autoAssignRooms;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(adminProvider).settings;
    _nameController = TextEditingController(text: settings.hotelName);
    _addressController = TextEditingController(text: settings.address);
    _phoneController = TextEditingController(text: settings.receptionPhone);
    _emailController = TextEditingController(text: settings.email);
    _checkInController = TextEditingController(text: settings.checkInTime);
    _checkOutController = TextEditingController(text: settings.checkOutTime);
    _vatController = TextEditingController(
      text: settings.vatPercent.toStringAsFixed(0),
    );
    _serviceChargeController = TextEditingController(
      text: settings.serviceChargePercent.toStringAsFixed(0),
    );
    _smokeFree = settings.smokeFree;
    _autoAssignRooms = settings.autoAssignRooms;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _checkInController.dispose();
    _checkOutController.dispose();
    _vatController.dispose();
    _serviceChargeController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final current = ref.read(adminProvider).settings;
    ref.read(adminProvider.notifier).updateSettings(
          AdminSettings(
            hotelName: _nameController.text.trim(),
            address: _addressController.text.trim(),
            receptionPhone: _phoneController.text.trim(),
            email: _emailController.text.trim(),
            checkInTime: _checkInController.text.trim(),
            checkOutTime: _checkOutController.text.trim(),
            vatPercent:
                double.tryParse(_vatController.text.trim()) ??
                current.vatPercent,
            serviceChargePercent:
                double.tryParse(_serviceChargeController.text.trim()) ??
                current.serviceChargePercent,
            smokeFree: _smokeFree,
            autoAssignRooms: _autoAssignRooms,
          ),
        );
    showAdminSnackBar(context, 'Hotel settings saved locally.');
  }

  @override
  Widget build(BuildContext context) {
    return AdminPageScroll(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AdminSectionHeader(
              title: 'Hotel Settings',
              subtitle: 'Manage property info, contact details, and defaults',
            ),
            const SizedBox(height: AppSpacing.md),
            AdminPanel(
              'Hotel Information',
              Column(
                children: [
                  AdminFormField(_nameController, 'Hotel Name'),
                  AdminFormField(
                    _addressController,
                    'Hotel Address',
                    maxLines: 2,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: AdminFormField(
                          _checkInController,
                          'Check-In Time',
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: AdminFormField(
                          _checkOutController,
                          'Check-Out Time',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AdminPanel(
              'Contact Information',
              Column(
                children: [
                  AdminFormField(
                    _phoneController,
                    'Reception Phone',
                    keyboardType: TextInputType.phone,
                  ),
                  AdminFormField(
                    _emailController,
                    'Reservation Email',
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || !value.contains('@')) {
                        return 'Enter a valid email';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AdminPanel(
              'Billing & Property Policies',
              Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: AdminFormField(
                          _vatController,
                          'VAT (%)',
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            final parsed = double.tryParse(value?.trim() ?? '');
                            if (parsed == null || parsed < 0 || parsed > 100) {
                              return '0–100';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: AdminFormField(
                          _serviceChargeController,
                          'Service Charge (%)',
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            final parsed = double.tryParse(value?.trim() ?? '');
                            if (parsed == null || parsed < 0 || parsed > 100) {
                              return '0–100';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('100% Smoke-Free Property'),
                    subtitle: const Text('Display smoke-free badge across app'),
                    value: _smokeFree,
                    onChanged: (value) => setState(() => _smokeFree = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Auto-Assign Available Rooms'),
                    subtitle: const Text(
                      'Automatically assign first open unit on booking',
                    ),
                    value: _autoAssignRooms,
                    onChanged: (value) =>
                        setState(() => _autoAssignRooms = value),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.emerald,
                  foregroundColor: AppColors.white,
                ),
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save Settings'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
