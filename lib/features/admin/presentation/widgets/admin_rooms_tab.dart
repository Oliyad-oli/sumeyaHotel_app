import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/core/utils/currency_formatter.dart';
import 'package:sumeya_hotel_app/data/models/room_category.dart';
import 'package:sumeya_hotel_app/data/models/room_unit.dart';
import 'package:sumeya_hotel_app/features/admin/presentation/providers/admin_provider.dart';
import 'package:sumeya_hotel_app/features/admin/presentation/widgets/admin_shared_widgets.dart';
import 'package:sumeya_hotel_app/shared/widgets/hotel_asset_image.dart';

/// Module 10B: Room units, room categories, pricing, images, and status control.
class AdminRoomsTab extends ConsumerStatefulWidget {
  const AdminRoomsTab({super.key});

  @override
  ConsumerState<AdminRoomsTab> createState() => _AdminRoomsTabState();
}

class _AdminRoomsTabState extends ConsumerState<AdminRoomsTab> {
  String _query = '';
  RoomUnitStatus? _statusFilter;
  String? _categoryFilter;
  bool _showCategories = false;

  @override
  Widget build(BuildContext context) {
    final admin = ref.watch(adminProvider);
    final filteredRooms = admin.rooms.where((room) {
      if (_statusFilter != null && room.status != _statusFilter) return false;
      if (_categoryFilter != null && room.categoryId != _categoryFilter) {
        return false;
      }
      if (_query.trim().isNotEmpty) {
        final q = _query.trim().toLowerCase();
        final categoryName =
            admin.categoryFor(room.categoryId)?.name.toLowerCase() ?? '';
        if (!room.roomNumber.toLowerCase().contains(q) &&
            !categoryName.contains(q)) {
          return false;
        }
      }
      return true;
    }).toList();

    return AdminPageScroll(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminSectionHeader(
            title: 'Room Management',
            subtitle:
                '${admin.rooms.length} room units · ${admin.categories.length} categories',
            actionLabel: _showCategories ? null : 'Add Room',
            onAction: _showCategories
                ? null
                : () => _openRoomDialog(context, admin),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              ChoiceChip(
                label: Text('Room Units (${admin.rooms.length})'),
                selected: !_showCategories,
                selectedColor: AppColors.goldPale,
                onSelected: (_) => setState(() => _showCategories = false),
              ),
              ChoiceChip(
                label: Text('Categories & Pricing (${admin.categories.length})'),
                selected: _showCategories,
                selectedColor: AppColors.goldPale,
                onSelected: (_) => setState(() => _showCategories = true),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (_showCategories)
            _CategoriesSection(
              categories: admin.categories,
              rooms: admin.rooms,
              onEditCategory: (category) =>
                  _openCategoryDialog(context, category),
            )
          else ...[
            AdminSearchField(
              hintText: 'Search by room number or category',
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
                      label: const Text('All Statuses'),
                      selected: _statusFilter == null,
                      selectedColor: AppColors.goldPale,
                      onSelected: (_) => setState(() => _statusFilter = null),
                    ),
                  ),
                  for (final status in RoomUnitStatus.values)
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: FilterChip(
                        label: Text(status.label),
                        selected: _statusFilter == status,
                        selectedColor: AppColors.goldPale,
                        onSelected: (_) => setState(
                          () => _statusFilter =
                              _statusFilter == status ? null : status,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 38,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: FilterChip(
                      label: const Text('All Categories'),
                      selected: _categoryFilter == null,
                      selectedColor: AppColors.emeraldSoft,
                      onSelected: (_) => setState(() => _categoryFilter = null),
                    ),
                  ),
                  for (final cat in admin.categories)
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: FilterChip(
                        label: Text(cat.name),
                        selected: _categoryFilter == cat.id,
                        selectedColor: AppColors.emeraldSoft,
                        onSelected: (_) => setState(
                          () => _categoryFilter =
                              _categoryFilter == cat.id ? null : cat.id,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            if (filteredRooms.isEmpty)
              const AdminEmptyState(
                'No rooms match your current search or filters.',
                icon: Icons.king_bed_outlined,
              )
            else
              for (final room in filteredRooms)
                _buildRoomCard(context, admin, room),
          ],
        ],
      ),
    );
  }

  Widget _buildRoomCard(
    BuildContext context,
    AdminState admin,
    RoomUnit room,
  ) {
    final category = admin.categoryFor(room.categoryId);
    final statusColor = _roomStatusColor(room.status);

    return AdminRecordCard(
      'Room ${room.roomNumber} · ${category?.name ?? room.categoryId}',
      'Floor ${room.floor} · ${category != null ? CurrencyFormatter.formatEtb(category.baseRateEtb) : '—'}/night'
          '${room.hasBalcony ? ' · Balcony' : ''}',
      PopupMenuButton<String>(
        tooltip: 'Room actions',
        onSelected: (value) async {
          if (value == 'details') {
            _openRoomDetails(context, room, category);
          } else if (value == 'edit') {
            _openRoomDialog(context, admin, existing: room);
          } else if (value == 'delete') {
            final confirmed = await showAdminConfirmDialog(
              context,
              title: 'Delete Room ${room.roomNumber}?',
              message: 'This removes the room unit from the local demo list.',
            );
            if (confirmed && context.mounted) {
              ref.read(adminProvider.notifier).deleteRoom(room.id);
              showAdminSnackBar(context, 'Room ${room.roomNumber} deleted.');
            }
          } else {
            final status = RoomUnitStatus.values
                .where((s) => s.name == value)
                .firstOrNull;
            if (status != null) {
              ref.read(adminProvider.notifier).updateRoomStatus(room.id, status);
              showAdminSnackBar(
                context,
                'Room ${room.roomNumber} marked ${status.label}.',
              );
            }
          }
        },
        itemBuilder: (_) => [
          const PopupMenuItem(value: 'details', child: Text('View Details')),
          const PopupMenuItem(value: 'edit', child: Text('Edit Room')),
          const PopupMenuDivider(),
          for (final status in RoomUnitStatus.values)
            PopupMenuItem(
              value: status.name,
              child: Text('Set ${status.label}'),
            ),
          const PopupMenuDivider(),
          const PopupMenuItem(
            value: 'delete',
            child: Text(
              'Delete Room',
              style: TextStyle(color: AppColors.crimson),
            ),
          ),
        ],
      ),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: category != null
            ? HotelAssetImage(
                assetPath: category.imageAsset,
                width: 64,
                height: 64,
              )
            : Container(
                width: 64,
                height: 64,
                color: AppColors.sand,
                child: const Icon(Icons.hotel_outlined, color: AppColors.emerald),
              ),
      ),
      badges: [
        AdminBadge(room.status.label, color: statusColor),
        if (room.hasBalcony)
          const AdminBadge('Balcony', color: AppColors.goldHover),
      ],
      onTap: () => _openRoomDetails(context, room, category),
    );
  }

  void _openRoomDetails(
    BuildContext context,
    RoomUnit room,
    RoomCategory? category,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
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
            if (category != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                child: HotelAssetImage(
                  assetPath: category.imageAsset,
                  height: 160,
                  width: double.infinity,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Room ${room.roomNumber}',
                    style: AppTypography.headlineMedium(),
                  ),
                ),
                AdminBadge(
                  room.status.label,
                  color: _roomStatusColor(room.status),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${category?.name ?? room.categoryId} · Floor ${room.floor}'
              '${room.hasBalcony ? ' · Private Balcony' : ''}',
              style: AppTypography.bodyMedium(),
            ),
            if (category != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                '${CurrencyFormatter.formatEtb(category.baseRateEtb)} / night · '
                'Up to ${category.maxGuests} guests · ${category.sizeSqm} sqm',
                style: AppTypography.titleMedium(color: AppColors.goldHover),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(category.description, style: AppTypography.bodyMedium()),
            ],
            if (room.notes != null && room.notes!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text('Notes: ${room.notes}', style: AppTypography.bodyMedium()),
            ],
            const SizedBox(height: AppSpacing.md),
            Text('Quick Status Change', style: AppTypography.labelLarge()),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final status in RoomUnitStatus.values)
                  ChoiceChip(
                    label: Text(status.label),
                    selected: room.status == status,
                    selectedColor: AppColors.goldPale,
                    onSelected: (_) {
                      ref
                          .read(adminProvider.notifier)
                          .updateRoomStatus(room.id, status);
                      Navigator.pop(sheetContext);
                      showAdminSnackBar(
                        context,
                        'Room ${room.roomNumber} marked ${status.label}.',
                      );
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openRoomDialog(
    BuildContext context,
    AdminState admin, {
    RoomUnit? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    final numberController =
        TextEditingController(text: existing?.roomNumber ?? '');
    final floorController =
        TextEditingController(text: (existing?.floor ?? 1).toString());
    var categoryId = existing?.categoryId ??
        (admin.categories.isNotEmpty ? admin.categories.first.id : 'standard');
    var hasBalcony = existing?.hasBalcony ?? false;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            existing == null ? 'Add Room Unit' : 'Edit Room ${existing.roomNumber}',
            style: AppTypography.titleLarge(),
          ),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AdminFormField(numberController, 'Room Number'),
                  AdminFormField(
                    floorController,
                    'Floor',
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      final parsed = int.tryParse(value?.trim() ?? '');
                      if (parsed == null || parsed < 1) {
                        return 'Enter a valid floor number';
                      }
                      return null;
                    },
                  ),
                  DropdownButtonFormField<String>(
                    initialValue: categoryId,
                    decoration: InputDecoration(
                      labelText: 'Category',
                      filled: true,
                      fillColor: AppColors.ivory,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      ),
                    ),
                    items: admin.categories
                        .map(
                          (cat) => DropdownMenuItem(
                            value: cat.id,
                            child: Text(cat.name),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => categoryId = value);
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Includes Balcony'),
                    value: hasBalcony,
                    onChanged: (value) =>
                        setDialogState(() => hasBalcony = value),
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
              child: Text(existing == null ? 'Add Room' : 'Save'),
            ),
          ],
        ),
      ),
    );

    if (saved == true && context.mounted) {
      final floor = int.tryParse(floorController.text.trim()) ?? 1;
      final notifier = ref.read(adminProvider.notifier);
      if (existing == null) {
        final error = notifier.addRoom(
          roomNumber: numberController.text,
          floor: floor,
          categoryId: categoryId,
          hasBalcony: hasBalcony,
        );
        if (error != null) {
          showAdminSnackBar(context, error, isError: true);
        } else {
          showAdminSnackBar(
            context,
            'Room ${numberController.text.trim()} added.',
          );
        }
      } else {
        notifier.updateRoom(
          roomId: existing.id,
          roomNumber: numberController.text,
          floor: floor,
          categoryId: categoryId,
          hasBalcony: hasBalcony,
        );
        showAdminSnackBar(
          context,
          'Room ${numberController.text.trim()} updated.',
        );
      }
    }
    numberController.dispose();
    floorController.dispose();
  }

  Future<void> _openCategoryDialog(
    BuildContext context,
    RoomCategory category,
  ) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: category.name);
    final taglineController = TextEditingController(text: category.tagline);
    final priceController =
        TextEditingController(text: category.baseRateEtb.toStringAsFixed(0));
    final guestsController =
        TextEditingController(text: category.maxGuests.toString());
    final sizeController =
        TextEditingController(text: category.sizeSqm.toString());
    var balconyIncluded = category.balconyIncluded;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Edit ${category.name}', style: AppTypography.titleLarge()),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AdminFormField(nameController, 'Category Name'),
                  AdminFormField(taglineController, 'Tagline'),
                  AdminFormField(
                    priceController,
                    'Nightly Rate (ETB)',
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      final parsed = double.tryParse(value?.trim() ?? '');
                      if (parsed == null || parsed <= 0) {
                        return 'Enter a valid price';
                      }
                      return null;
                    },
                  ),
                  AdminFormField(
                    guestsController,
                    'Max Guests',
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      final parsed = int.tryParse(value?.trim() ?? '');
                      if (parsed == null || parsed < 1) {
                        return 'Enter a valid guest count';
                      }
                      return null;
                    },
                  ),
                  AdminFormField(
                    sizeController,
                    'Room Size (sqm)',
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      final parsed = int.tryParse(value?.trim() ?? '');
                      if (parsed == null || parsed < 10) {
                        return 'Enter a valid size';
                      }
                      return null;
                    },
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Balcony Included'),
                    value: balconyIncluded,
                    onChanged: (value) =>
                        setDialogState(() => balconyIncluded = value),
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
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (saved == true && context.mounted) {
      ref.read(adminProvider.notifier).updateCategory(
            categoryId: category.id,
            name: nameController.text,
            tagline: taglineController.text,
            baseRateEtb:
                double.tryParse(priceController.text.trim()) ??
                category.baseRateEtb,
            maxGuests:
                int.tryParse(guestsController.text.trim()) ??
                category.maxGuests,
            sizeSqm:
                int.tryParse(sizeController.text.trim()) ?? category.sizeSqm,
            balconyIncluded: balconyIncluded,
          );
      showAdminSnackBar(
        context,
        '${nameController.text.trim()} pricing updated.',
      );
    }
    nameController.dispose();
    taglineController.dispose();
    priceController.dispose();
    guestsController.dispose();
    sizeController.dispose();
  }
}

class _CategoriesSection extends StatelessWidget {
  final List<RoomCategory> categories;
  final List<RoomUnit> rooms;
  final ValueChanged<RoomCategory> onEditCategory;

  const _CategoriesSection({
    required this.categories,
    required this.rooms,
    required this.onEditCategory,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final category in categories)
          AdminRecordCard(
            category.name,
            '${CurrencyFormatter.formatEtb(category.baseRateEtb)}/night · '
                '${category.maxGuests} guests · ${category.sizeSqm} sqm · '
                '${rooms.where((r) => r.categoryId == category.id).length} units',
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: AppColors.emerald),
              tooltip: 'Edit category & price',
              onPressed: () => onEditCategory(category),
            ),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              child: HotelAssetImage(
                assetPath: category.imageAsset,
                width: 64,
                height: 64,
              ),
            ),
            badges: [
              AdminBadge(category.bedConfig, color: AppColors.emerald),
              if (category.balconyIncluded)
                const AdminBadge('Balcony', color: AppColors.goldHover),
            ],
            onTap: () => onEditCategory(category),
          ),
      ],
    );
  }
}

Color _roomStatusColor(RoomUnitStatus status) {
  switch (status) {
    case RoomUnitStatus.available:
      return AppColors.success;
    case RoomUnitStatus.occupied:
      return AppColors.goldHover;
    case RoomUnitStatus.reserved:
      return AppColors.info;
    case RoomUnitStatus.cleaning:
      return AppColors.warning;
    case RoomUnitStatus.maintenance:
      return AppColors.crimson;
  }
}
