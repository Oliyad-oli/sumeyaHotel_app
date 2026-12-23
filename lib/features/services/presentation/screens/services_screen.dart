import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/routing/app_routes.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/core/utils/currency_formatter.dart';
import 'package:sumeya_hotel_app/core/widgets/sumeya_primary_button.dart';
import 'package:sumeya_hotel_app/data/models/hotel_service.dart';
import 'package:sumeya_hotel_app/data/models/service_request.dart';
import 'package:sumeya_hotel_app/features/services/presentation/providers/services_provider.dart';
import 'package:sumeya_hotel_app/shared/widgets/hotel_asset_image.dart';

class ServicesFeedView extends ConsumerWidget {
  const ServicesFeedView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(servicesProvider);
    final notifier = ref.read(servicesProvider.notifier);
    final categories = [
      'All',
      ...state.allServices.map((service) => service.category).toSet(),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'HOSPITALITY SERVICES & GUEST CONVENIENCES',
                style: AppTypography.labelSmall(color: AppColors.goldHover),
              ),
              const SizedBox(height: 4),
              Text(
                'Hotel Facilities & Services',
                style: AppTypography.headlineLarge(),
              ),
              const SizedBox(height: 6),
              Text(
                'Explore dining, lounge, wellness, connectivity, transport, and business services available at Sumeya Hotel.',
                style: AppTypography.bodyMedium(),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                onChanged: notifier.setQuery,
                decoration: InputDecoration(
                  hintText: 'Search hotel services',
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: AppColors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (_, index) {
                    final category = categories[index];
                    final selected = state.category == category;
                    return ChoiceChip(
                      label: Text(category),
                      selected: selected,
                      onSelected: (_) => notifier.setCategory(category),
                      selectedColor: AppColors.emerald,
                      labelStyle: AppTypography.labelSmall(
                        color: selected ? AppColors.white : AppColors.emerald,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (state.filteredServices.isEmpty)
                const _EmptyServices()
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 720;
                    final services = state.filteredServices;
                    if (wide) {
                      return Wrap(
                        spacing: AppSpacing.md,
                        runSpacing: AppSpacing.md,
                        children: services
                            .map(
                              (service) => SizedBox(
                                width:
                                    (constraints.maxWidth - AppSpacing.md) / 2,
                                child: _ServiceCard(
                                  service: service,
                                  onTap: () => context.push(
                                    AppRoutes.serviceDetailsPath(service.id),
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      );
                    }
                    return Column(
                      children: services
                          .map(
                            (service) => Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.md,
                              ),
                              child: _ServiceCard(
                                service: service,
                                onTap: () => context.push(
                                  AppRoutes.serviceDetailsPath(service.id),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(title: const Text('Hotel Services')),
      body: const SafeArea(child: ServicesFeedView()),
    );
  }
}

class ServiceDetailsScreen extends ConsumerWidget {
  final String serviceId;

  const ServiceDetailsScreen({super.key, required this.serviceId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(servicesProvider);
    final service = state.allServices
        .where((item) => item.id == serviceId)
        .firstOrNull;

    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(title: const Text('Service Details')),
      body: SafeArea(
        child: service == null
            ? const Center(child: Text('Service not found.'))
            : SingleChildScrollView(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HotelAssetImage(
                          assetPath: service.imageAsset,
                          height: 260,
                          width: double.infinity,
                        ),
                        Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                service.category,
                                style: AppTypography.labelSmall(
                                  color: AppColors.goldHover,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                service.name,
                                style: AppTypography.headlineLarge(),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                service.description,
                                style: AppTypography.bodyLarge(),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              _DetailTile(
                                icon: Icons.schedule_rounded,
                                label: 'Availability',
                                value: service.schedule,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              _DetailTile(
                                icon: Icons.payments_outlined,
                                label: 'Price',
                                value: service.complimentary
                                    ? 'Complimentary'
                                    : service.priceEtb > 0
                                    ? CurrencyFormatter.formatEtb(
                                        service.priceEtb,
                                      )
                                    : 'Menu / Quote Pricing',
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              _DetailTile(
                                icon: service.available
                                    ? Icons.check_circle_outline_rounded
                                    : Icons.block_rounded,
                                label: 'Status',
                                value: service.availabilityLabel,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              SumeyaPrimaryButton(
                                label: service.available
                                    ? 'Request This Service'
                                    : 'Currently Unavailable',
                                onPressed: service.available
                                    ? () => _showRequestSheet(
                                        context,
                                        ref,
                                        service,
                                      )
                                    : null,
                                backgroundColor: AppColors.emerald,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Future<void> _showRequestSheet(
    BuildContext context,
    WidgetRef ref,
    HotelService service,
  ) async {
    final request = await showModalBottomSheet<ServiceRequest>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXl),
        ),
      ),
      builder: (_) => _ServiceRequestSheet(service: service),
    );
    if (request == null || !context.mounted) return;
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Request Submitted'),
        content: Text(
          '${request.serviceName}\n\nReference: ${request.reference}\n'
          'The reception desk will confirm your request.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }
}

class _ServiceRequestSheet extends ConsumerStatefulWidget {
  final HotelService service;

  const _ServiceRequestSheet({required this.service});

  @override
  ConsumerState<_ServiceRequestSheet> createState() =>
      _ServiceRequestSheetState();
}

class _ServiceRequestSheetState extends ConsumerState<_ServiceRequestSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _roomController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _requestedFor = DateTime.now().add(const Duration(hours: 1));

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _roomController.dispose();
    _notesController.dispose();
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
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Request ${widget.service.name}',
                style: AppTypography.headlineMedium(),
              ),
              const SizedBox(height: AppSpacing.md),
              _RequestField(controller: _nameController, label: 'Guest name'),
              _RequestField(
                controller: _phoneController,
                label: 'Phone number',
                keyboardType: TextInputType.phone,
              ),
              _RequestField(controller: _roomController, label: 'Room number'),
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _requestedFor,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked != null && mounted) {
                    setState(() => _requestedFor = picked);
                  }
                },
                icon: const Icon(Icons.calendar_month_outlined),
                label: Text(CurrencyFormatter.formatMediumDate(_requestedFor)),
              ),
              const SizedBox(height: AppSpacing.sm),
              _RequestField(
                controller: _notesController,
                label: 'Special notes (optional)',
                maxLines: 3,
                required: false,
              ),
              const SizedBox(height: AppSpacing.sm),
              SumeyaPrimaryButton(
                label: 'Submit Request',
                backgroundColor: AppColors.emerald,
                onPressed: () async {
                  if (!(_formKey.currentState?.validate() ?? false)) return;
                  final request = await ref
                      .read(servicesProvider.notifier)
                      .submitRequestAsync(
                        ServiceRequestDraft(
                          serviceId: widget.service.id,
                          guestName: _nameController.text,
                          phone: _phoneController.text,
                          roomNumber: _roomController.text,
                          requestedFor: _requestedFor,
                          notes: _notesController.text,
                        ),
                      );
                  if (!context.mounted) return;
                  if (request != null) {
                    Navigator.pop(context, request);
                  } else {
                    final error = ref.read(servicesProvider).error;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          error ?? 'Unable to submit service request right now.',
                        ),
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
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final HotelService service;
  final VoidCallback onTap;

  const _ServiceCard({required this.service, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(color: AppColors.borderWarm),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HotelAssetImage(
              assetPath: service.imageAsset,
              height: 150,
              width: double.infinity,
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${service.category} · ${service.availabilityLabel}',
                    style: AppTypography.labelSmall(color: AppColors.goldHover),
                  ),
                  const SizedBox(height: 4),
                  Text(service.name, style: AppTypography.titleLarge()),
                  const SizedBox(height: 4),
                  Text(
                    service.description,
                    style: AppTypography.bodyMedium(),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    service.schedule,
                    style: AppTypography.bodyMedium(color: AppColors.emerald),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.borderWarm),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.emerald),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTypography.labelSmall()),
                Text(value, style: AppTypography.titleMedium()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RequestField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final TextInputType? keyboardType;
  final int maxLines;
  final bool required;

  const _RequestField({
    required this.controller,
    required this.label,
    this.keyboardType,
    this.maxLines = 1,
    this.required = true,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: required
            ? (value) => value == null || value.trim().isEmpty
                  ? 'This field is required'
                  : null
            : null,
        decoration: InputDecoration(
          labelText: label,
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

class _EmptyServices extends StatelessWidget {
  const _EmptyServices();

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
          const Icon(
            Icons.search_off_rounded,
            size: 48,
            color: AppColors.emerald,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('No services found', style: AppTypography.titleMedium()),
          Text(
            'Try another category or search term.',
            style: AppTypography.bodyMedium(),
          ),
        ],
      ),
    );
  }
}
