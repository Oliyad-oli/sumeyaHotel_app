import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/data/models/admin_models.dart';
import 'package:sumeya_hotel_app/features/admin/presentation/providers/admin_provider.dart';
import 'package:sumeya_hotel_app/features/admin/presentation/widgets/admin_shared_widgets.dart';

/// Module 10E: Add, edit, toggle, and delete hotel employees and roles locally.
class AdminEmployeesTab extends ConsumerStatefulWidget {
  const AdminEmployeesTab({super.key});

  @override
  ConsumerState<AdminEmployeesTab> createState() => _AdminEmployeesTabState();
}

class _AdminEmployeesTabState extends ConsumerState<AdminEmployeesTab> {
  String _query = '';
  String? _roleFilter;

  static const _roles = ['Admin', 'Manager', 'Cashier', 'Receptionist', 'Service Staff'];

  @override
  Widget build(BuildContext context) {
    final admin = ref.watch(adminProvider);
    final filtered = admin.employees.where((employee) {
      if (_roleFilter != null && employee.role != _roleFilter) return false;
      if (_query.trim().isNotEmpty) {
        final q = _query.trim().toLowerCase();
        return employee.name.toLowerCase().contains(q) ||
            employee.email.toLowerCase().contains(q) ||
            employee.department.toLowerCase().contains(q) ||
            employee.role.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return AdminPageScroll(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminSectionHeader(
            title: 'Employee Management',
            subtitle: '${admin.employees.length} staff members',
            actionLabel: 'Add Employee',
            onAction: () => _openEmployeeDialog(context),
          ),
          const SizedBox(height: AppSpacing.md),
          AdminSearchField(
            hintText: 'Search by name, email, department, or role',
            onChanged: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: FilterChip(
                    label: const Text('All Roles'),
                    selected: _roleFilter == null,
                    selectedColor: AppColors.goldPale,
                    onSelected: (_) => setState(() => _roleFilter = null),
                  ),
                ),
                for (final role in _roles)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: FilterChip(
                      label: Text(role),
                      selected: _roleFilter == role,
                      selectedColor: AppColors.goldPale,
                      onSelected: (_) => setState(
                        () => _roleFilter = _roleFilter == role ? null : role,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (filtered.isEmpty)
            const AdminEmptyState(
              'No employees match your current search or role filter.',
              icon: Icons.badge_outlined,
            )
          else
            for (final employee in filtered)
              AdminRecordCard(
                employee.name,
                '${employee.email}\n${employee.department}',
                PopupMenuButton<String>(
                  onSelected: (action) async {
                    if (action == 'edit') {
                      _openEmployeeDialog(context, existing: employee);
                    } else if (action == 'toggle') {
                      ref
                          .read(adminProvider.notifier)
                          .toggleEmployee(employee.id);
                      showAdminSnackBar(
                        context,
                        '${employee.name} status updated.',
                      );
                    } else if (action == 'delete') {
                      final confirmed = await showAdminConfirmDialog(
                        context,
                        title: 'Remove ${employee.name}?',
                        message:
                            'This removes the employee from the local staff list.',
                      );
                      if (confirmed && context.mounted) {
                        ref
                            .read(adminProvider.notifier)
                            .deleteEmployee(employee.id);
                        showAdminSnackBar(
                          context,
                          '${employee.name} removed.',
                        );
                      }
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(
                      value: 'toggle',
                      child: Text(
                        employee.active ? 'Mark Inactive' : 'Mark Active',
                      ),
                    ),
                    const PopupMenuDivider(),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text(
                        'Delete',
                        style: TextStyle(color: AppColors.crimson),
                      ),
                    ),
                  ],
                ),
                leading: CircleAvatar(
                  backgroundColor: AppColors.emeraldSoft,
                  foregroundColor: AppColors.emerald,
                  child: const Icon(Icons.badge_outlined, size: 20),
                ),
                badges: [
                  AdminBadge(employee.role, color: AppColors.emerald),
                  AdminBadge(
                    employee.active ? 'Active' : 'Inactive',
                    color: employee.active
                        ? AppColors.success
                        : AppColors.slateMuted,
                  ),
                ],
              ),
        ],
      ),
    );
  }

  Future<void> _openEmployeeDialog(
    BuildContext context, {
    AdminEmployee? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: existing?.name ?? '');
    final emailController = TextEditingController(text: existing?.email ?? '');
    final departmentController =
        TextEditingController(text: existing?.department ?? 'Front Desk');
    var role = existing != null && _roles.contains(existing.role)
        ? existing.role
        : _roles.first;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            existing == null ? 'Add Employee' : 'Edit ${existing.name}',
            style: AppTypography.titleLarge(),
          ),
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
                  AdminFormField(departmentController, 'Department'),
                  DropdownButtonFormField<String>(
                    initialValue: role,
                    decoration: InputDecoration(
                      labelText: 'Role',
                      filled: true,
                      fillColor: AppColors.ivory,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      ),
                    ),
                    items: _roles
                        .map(
                          (item) =>
                              DropdownMenuItem(value: item, child: Text(item)),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setDialogState(() => role = value);
                    },
                  ),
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
              child: Text(existing == null ? 'Add' : 'Save'),
            ),
          ],
        ),
      ),
    );

    if (saved == true && context.mounted) {
      final notifier = ref.read(adminProvider.notifier);
      if (existing == null) {
        final error = notifier.addEmployee(
          name: nameController.text,
          email: emailController.text,
          department: departmentController.text,
          role: role,
        );
        if (error != null) {
          showAdminSnackBar(context, error, isError: true);
        } else {
          showAdminSnackBar(context, '${nameController.text.trim()} added.');
        }
      } else {
        notifier.updateEmployee(
          employeeId: existing.id,
          name: nameController.text,
          email: emailController.text,
          department: departmentController.text,
          role: role,
        );
        showAdminSnackBar(context, '${nameController.text.trim()} updated.');
      }
    }
    nameController.dispose();
    emailController.dispose();
    departmentController.dispose();
  }
}
