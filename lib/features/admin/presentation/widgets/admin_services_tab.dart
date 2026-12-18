import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/core/utils/currency_formatter.dart';
import 'package:sumeya_hotel_app/data/models/hotel_service.dart';
import 'package:sumeya_hotel_app/data/repositories/admin_repository.dart';
import 'package:sumeya_hotel_app/features/admin/presentation/providers/admin_provider.dart';
import 'package:sumeya_hotel_app/features/admin/presentation/widgets/admin_shared_widgets.dart';
import 'package:sumeya_hotel_app/shared/widgets/hotel_asset_image.dart';

/// Module 10F: Add, edit, toggle, and delete hotel services locally.
class AdminServicesTab extends ConsumerStatefulWidget {
  const AdminServicesTab({super.key});

  @override
  ConsumerState<AdminServicesTab> createState() => _AdminServicesTabState();
}

class _AdminServicesTabState extends ConsumerState<AdminServicesTab> {
  String _query = '';
  String? _categoryFilter;

  @override
  Widget build(BuildContext context) {
    final admin = ref.watch(adminProvider);
    final categories = admin.services.map((s) => s.category).toSet().toList()
      ..sort();

    final filtered = admin.services.where((service) {
      if (_categoryFilter != null && service.category != _categoryFilter) {
        return false;
      }
      if (_query.trim().isNotEmpty) {
        final q = _query.trim().toLowerCase();
        return service.name.toLowerCase().contains(q) ||
            service.category.toLowerCase().contains(q) ||
            service.description.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return AdminPageScroll(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminSectionHeader(
            title: 'Service Management',
            subtitle:
                '${admin.services.length} services · ${admin.services.where((s) => s.available).length} available',
            actionLabel: 'Add Service',
            onAction: () => _openServiceDialog(context),
          ),
          const SizedBox(height: AppSpacing.md),
          AdminSearchField(
            hintText: 'Search services by name, category, or description',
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
                    label: const Text('All Categories'),
                    selected: _categoryFilter == null,
                    selectedColor: AppColors.goldPale,
                    onSelected: (_) => setState(() => _categoryFilter = null),
                  ),
                ),
                for (final category in categories)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: FilterChip(
                      label: Text(category),
                      selected: _categoryFilter == category,
                      selectedColor: AppColors.goldPale,
                      onSelected: (_) => setState(
                        () => _categoryFilter =
                            _categoryFilter == category ? null : category,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (filtered.isEmpty)
            const AdminEmptyState(
              'No services match your current search.',
              icon: Icons.room_service_outlined,
            )
          else
            for (final service in filtered)
              AdminRecordCard(
                service.name,
                '${service.category} · ${service.schedule}\n'
                    '${service.complimentary ? 'Complimentary' : CurrencyFormatter.formatEtb(service.priceEtb)}',
                PopupMenuButton<String>(
                  onSelected: (action) async {
                    if (action == 'edit') {
                      _openServiceDialog(context, existing: service);
                    } else if (action == 'toggle') {
                      ref
                          .read(adminProvider.notifier)
                          .toggleService(service.id);
                      showAdminSnackBar(
                        context,
                        '${service.name} availability updated.',
                      );
                    } else if (action == 'delete') {
                      final confirmed = await showAdminConfirmDialog(
                        context,
                        title: 'Delete ${service.name}?',
                        message:
                            'This removes the service from the local catalog.',
                      );
                      if (confirmed && context.mounted) {
                        ref
                            .read(adminProvider.notifier)
                            .deleteService(service.id);
                        showAdminSnackBar(
                          context,
                          '${service.name} deleted.',
                        );
                      }
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(
                      value: 'toggle',
                      child: Text(
                        service.available
                            ? 'Mark Unavailable'
                            : 'Mark Available',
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
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  child: HotelAssetImage(
                    assetPath: service.imageAsset,
                    width: 60,
                    height: 60,
                  ),
                ),
                badges: [
                  AdminBadge(
                    service.available ? 'Available' : 'Unavailable',
                    color: service.available
                        ? AppColors.success
                        : AppColors.slateMuted,
                  ),
                  if (service.complimentary)
                    const AdminBadge('Complimentary', color: AppColors.goldHover),
                ],
                onTap: () => _openServiceDialog(context, existing: service),
              ),
        ],
      ),
    );
  }

  Future<void> _openServiceDialog(
    BuildContext context, {
    HotelService? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: existing?.name ?? '');
    final categoryController =
        TextEditingController(text: existing?.category ?? 'Hospitality');
    final descriptionController =
        TextEditingController(text: existing?.description ?? '');
    final scheduleController =
        TextEditingController(text: existing?.schedule ?? 'Daily · 7 AM – 10 PM');
    final priceController = TextEditingController(
      text: (existing?.priceEtb ?? 0).toStringAsFixed(0),
    );
    var complimentary = existing?.complimentary ?? false;
    var available = existing?.available ?? true;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            existing == null ? 'Add Service' : 'Edit ${existing.name}',
            style: AppTypography.titleLarge(),
          ),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AdminFormField(nameController, 'Service Name'),
                  AdminFormField(categoryController, 'Category'),
                  AdminFormField(
                    descriptionController,
                    'Description',
                    maxLines: 2,
                  ),
                  AdminFormField(scheduleController, 'Schedule'),
                  if (!complimentary)
                    AdminFormField(
                      priceController,
                      'Price (ETB)',
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        final parsed = double.tryParse(value?.trim() ?? '');
                        if (parsed == null || parsed < 0) {
                          return 'Enter a valid price';
                        }
                        return null;
                      },
                    ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Complimentary'),
                    value: complimentary,
                    onChanged: (value) =>
                        setDialogState(() => complimentary = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Available'),
                    value: available,
                    onChanged: (value) =>
                        setDialogState(() => available = value),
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
      final price = complimentary
          ? 0.0
          : (double.tryParse(priceController.text.trim()) ?? 0.0);
      final service = HotelService(
        id: existing?.id ?? 'service-${DateTime.now().microsecondsSinceEpoch}',
        name: nameController.text.trim(),
        category: categoryController.text.trim(),
        description: descriptionController.text.trim(),
        schedule: scheduleController.text.trim(),
        priceEtb: price,
        complimentary: complimentary,
        featured: existing?.featured ?? false,
        imageAsset: existing?.imageAsset ?? defaultServiceImageAsset,
        available: available,
        availabilityLabel: available ? 'Available' : 'Unavailable',
      );
      final notifier = ref.read(adminProvider.notifier);
      if (existing == null) {
        notifier.addService(service);
        showAdminSnackBar(context, '${service.name} added.');
      } else {
        notifier.updateService(service);
        showAdminSnackBar(context, '${service.name} updated.');
      }
    }
    nameController.dispose();
    categoryController.dispose();
    descriptionController.dispose();
    scheduleController.dispose();
    priceController.dispose();
  }
}
