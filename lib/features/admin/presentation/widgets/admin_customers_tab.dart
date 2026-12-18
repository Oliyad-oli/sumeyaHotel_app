import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/data/models/admin_models.dart';
import 'package:sumeya_hotel_app/features/admin/presentation/providers/admin_provider.dart';
import 'package:sumeya_hotel_app/features/admin/presentation/widgets/admin_shared_widgets.dart';

/// Module 10D: View, search, inspect, edit, and toggle customer records locally.
class AdminCustomersTab extends ConsumerStatefulWidget {
  const AdminCustomersTab({super.key});

  @override
  ConsumerState<AdminCustomersTab> createState() => _AdminCustomersTabState();
}

class _AdminCustomersTabState extends ConsumerState<AdminCustomersTab> {
  String _query = '';
  AdminCustomerStatus? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final admin = ref.watch(adminProvider);
    final filtered = admin.customers.where((customer) {
      if (_statusFilter != null && customer.status != _statusFilter) {
        return false;
      }
      if (_query.trim().isNotEmpty) {
        final q = _query.trim().toLowerCase();
        return customer.name.toLowerCase().contains(q) ||
            customer.email.toLowerCase().contains(q) ||
            customer.phone.toLowerCase().contains(q) ||
            customer.nationality.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return AdminPageScroll(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminSectionHeader(
            title: 'Customer Management',
            subtitle: '${admin.customers.length} guest profiles',
          ),
          const SizedBox(height: AppSpacing.md),
          AdminSearchField(
            hintText: 'Search by name, email, phone, or nationality',
            onChanged: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              FilterChip(
                label: const Text('All'),
                selected: _statusFilter == null,
                selectedColor: AppColors.goldPale,
                onSelected: (_) => setState(() => _statusFilter = null),
              ),
              FilterChip(
                label: const Text('Active'),
                selected: _statusFilter == AdminCustomerStatus.active,
                selectedColor: AppColors.goldPale,
                onSelected: (_) => setState(
                  () => _statusFilter =
                      _statusFilter == AdminCustomerStatus.active
                      ? null
                      : AdminCustomerStatus.active,
                ),
              ),
              FilterChip(
                label: const Text('Inactive'),
                selected: _statusFilter == AdminCustomerStatus.inactive,
                selectedColor: AppColors.goldPale,
                onSelected: (_) => setState(
                  () => _statusFilter =
                      _statusFilter == AdminCustomerStatus.inactive
                      ? null
                      : AdminCustomerStatus.inactive,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (filtered.isEmpty)
            const AdminEmptyState(
              'No customers match your current search.',
              icon: Icons.people_outline_rounded,
            )
          else
            for (final customer in filtered)
              AdminRecordCard(
                customer.name,
                '${customer.email} · ${customer.phone}\n${customer.nationality} · ${customer.bookings} bookings',
                PopupMenuButton<String>(
                  onSelected: (action) {
                    if (action == 'details') {
                      _openDetails(context, customer);
                    } else if (action == 'edit') {
                      _openEditDialog(context, customer);
                    } else if (action == 'toggle') {
                      ref
                          .read(adminProvider.notifier)
                          .toggleCustomer(customer.id);
                      showAdminSnackBar(
                        context,
                        '${customer.name} status updated.',
                      );
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'details',
                      child: Text('View Details'),
                    ),
                    const PopupMenuItem(
                      value: 'edit',
                      child: Text('Edit Customer'),
                    ),
                    PopupMenuItem(
                      value: 'toggle',
                      child: Text(
                        customer.status == AdminCustomerStatus.active
                            ? 'Mark Inactive'
                            : 'Mark Active',
                      ),
                    ),
                  ],
                ),
                leading: CircleAvatar(
                  backgroundColor: AppColors.goldPale,
                  foregroundColor: AppColors.emerald,
                  child: Text(
                    customer.name.isNotEmpty
                        ? customer.name[0].toUpperCase()
                        : '?',
                  ),
                ),
                badges: [
                  AdminBadge(
                    customer.status == AdminCustomerStatus.active
                        ? 'Active'
                        : 'Inactive',
                    color: customer.status == AdminCustomerStatus.active
                        ? AppColors.success
                        : AppColors.slateMuted,
                  ),
                ],
                onTap: () => _openDetails(context, customer),
              ),
        ],
      ),
    );
  }

  void _openDetails(BuildContext context, AdminCustomer customer) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXl),
        ),
      ),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    customer.name,
                    style: AppTypography.headlineMedium(),
                  ),
                ),
                AdminBadge(
                  customer.status == AdminCustomerStatus.active
                      ? 'Active'
                      : 'Inactive',
                  color: customer.status == AdminCustomerStatus.active
                      ? AppColors.success
                      : AppColors.slateMuted,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Email: ${customer.email}', style: AppTypography.bodyMedium()),
            const SizedBox(height: 6),
            Text('Phone: ${customer.phone}', style: AppTypography.bodyMedium()),
            const SizedBox(height: 6),
            Text(
              'Nationality: ${customer.nationality}',
              style: AppTypography.bodyMedium(),
            ),
            const SizedBox(height: 6),
            Text(
              'Total Bookings: ${customer.bookings}',
              style: AppTypography.titleMedium(color: AppColors.emerald),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      ref
                          .read(adminProvider.notifier)
                          .toggleCustomer(customer.id);
                      showAdminSnackBar(
                        context,
                        '${customer.name} status updated.',
                      );
                    },
                    child: Text(
                      customer.status == AdminCustomerStatus.active
                          ? 'Deactivate'
                          : 'Activate',
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      _openEditDialog(context, customer);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.emerald,
                    ),
                    child: const Text('Edit Info'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openEditDialog(
    BuildContext context,
    AdminCustomer customer,
  ) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: customer.name);
    final emailController = TextEditingController(text: customer.email);
    final phoneController = TextEditingController(text: customer.phone);
    final nationalityController =
        TextEditingController(text: customer.nationality);

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Edit Customer', style: AppTypography.titleLarge()),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AdminFormField(nameController, 'Full Name'),
                AdminFormField(
                  emailController,
                  'Email Address',
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || !value.contains('@')) {
                      return 'Enter a valid email';
                    }
                    return null;
                  },
                ),
                AdminFormField(
                  phoneController,
                  'Phone Number',
                  keyboardType: TextInputType.phone,
                ),
                AdminFormField(nationalityController, 'Nationality'),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.pop(dialogContext, true);
              }
            },
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(0, 42),
              backgroundColor: AppColors.emerald,
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (saved == true && context.mounted) {
      ref.read(adminProvider.notifier).updateCustomer(
            customerId: customer.id,
            name: nameController.text,
            email: emailController.text,
            phone: phoneController.text,
            nationality: nationalityController.text,
          );
      showAdminSnackBar(context, '${nameController.text.trim()} updated.');
    }
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    nationalityController.dispose();
  }
}
