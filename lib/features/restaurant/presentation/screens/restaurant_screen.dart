import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/core/utils/currency_formatter.dart';
import 'package:sumeya_hotel_app/core/widgets/sumeya_primary_button.dart';
import 'package:sumeya_hotel_app/data/models/menu_item.dart';
import 'package:sumeya_hotel_app/data/models/restaurant_order.dart';
import 'package:sumeya_hotel_app/features/restaurant/presentation/providers/restaurant_provider.dart';
import 'package:sumeya_hotel_app/shared/widgets/hotel_asset_image.dart';

class RestaurantScreen extends ConsumerStatefulWidget {
  const RestaurantScreen({super.key});

  @override
  ConsumerState<RestaurantScreen> createState() => _RestaurantScreenState();
}

class _RestaurantScreenState extends ConsumerState<RestaurantScreen> {
  final _formKey = GlobalKey<FormState>();
  final _guestController = TextEditingController();
  final _roomController = TextEditingController();
  final _notesController = TextEditingController();
  RestaurantDeliveryType _deliveryType = RestaurantDeliveryType.roomService;
  String? _feedback;

  @override
  void dispose() {
    _guestController.dispose();
    _roomController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submitOrder() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final notifier = ref.read(restaurantProvider.notifier);
    final order = await notifier.submitOrderAsync(
      RestaurantOrderDraft(
        guestName: _guestController.text,
        roomNumber: _roomController.text,
        deliveryType: _deliveryType,
        quantities: ref.read(restaurantProvider).quantities,
        notes: _notesController.text,
      ),
    );
    if (!mounted) return;
    if (order == null) {
      final error = ref.read(restaurantProvider).error;
      setState(
        () => _feedback =
            error ?? 'Select at least one dish before placing an order.',
      );
      return;
    }
    setState(() {
      _feedback =
          'Order ${order.orderNumber} received by Sumeya Kitchen (${CurrencyFormatter.formatEtb(order.totalEtb)}).';
      _notesController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(restaurantProvider);
    final notifier = ref.read(restaurantProvider.notifier);
    final categories = [
      'All',
      ...state.menu.map((item) => item.category).toSet(),
    ];

    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(title: const Text('Restaurant & Dining')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _RestaurantHero(),
                  const SizedBox(height: AppSpacing.lg),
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
                            color: selected
                                ? AppColors.white
                                : AppColors.emerald,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final wide = constraints.maxWidth >= 900;
                      final menu = state.filteredMenu;
                      if (wide) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 3,
                              child: Wrap(
                                spacing: AppSpacing.md,
                                runSpacing: AppSpacing.md,
                                children: menu
                                    .map(
                                      (item) => SizedBox(
                                        width:
                                            (constraints.maxWidth -
                                                AppSpacing.md -
                                                340) /
                                            2,
                                        child: _MenuCard(
                                          item: item,
                                          quantity:
                                              state.quantities[item.id] ?? 0,
                                          onIncrement: () => notifier
                                              .adjustQuantity(item.id, 1),
                                          onDecrement: () => notifier
                                              .adjustQuantity(item.id, -1),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.lg),
                            SizedBox(
                              width: 340,
                              child: _OrderPanel(
                                state: state,
                                formKey: _formKey,
                                guestController: _guestController,
                                roomController: _roomController,
                                notesController: _notesController,
                                deliveryType: _deliveryType,
                                feedback: _feedback,
                                onDeliveryChanged: (value) =>
                                    setState(() => _deliveryType = value),
                                onSubmit: _submitOrder,
                              ),
                            ),
                          ],
                        );
                      }
                      return Column(
                        children: [
                          for (final item in menu)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.md,
                              ),
                              child: _MenuCard(
                                item: item,
                                quantity: state.quantities[item.id] ?? 0,
                                onIncrement: () =>
                                    notifier.adjustQuantity(item.id, 1),
                                onDecrement: () =>
                                    notifier.adjustQuantity(item.id, -1),
                              ),
                            ),
                          const SizedBox(height: AppSpacing.sm),
                          _OrderPanel(
                            state: state,
                            formKey: _formKey,
                            guestController: _guestController,
                            roomController: _roomController,
                            notesController: _notesController,
                            deliveryType: _deliveryType,
                            feedback: _feedback,
                            onDeliveryChanged: (value) =>
                                setState(() => _deliveryType = value),
                            onSubmit: _submitOrder,
                          ),
                        ],
                      );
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
}

class _RestaurantHero extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.emerald,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 720;
          final text = Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'SUMEYA RESTAURANT & IN-ROOM DINING',
                  style: AppTypography.labelSmall(color: AppColors.goldLight),
                ),
                const SizedBox(height: 6),
                Text(
                  'Harari Cuisine, Ethiopian Coffee & International Classics',
                  style: AppTypography.headlineLarge(color: AppColors.white),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Enjoy traditional breakfast or order freshly prepared Harari dishes and espresso beverages to your room or private balcony.',
                  style: AppTypography.bodyLarge(color: AppColors.white),
                ),
              ],
            ),
          );
          if (wide) {
            return Row(
              children: [
                Expanded(child: text),
                const Expanded(
                  child: HotelAssetImage(
                    assetPath: 'assets/images/sumeya-hotel-5.jpg',
                    height: 240,
                    width: double.infinity,
                  ),
                ),
              ],
            );
          }
          return Column(
            children: [
              text,
              const HotelAssetImage(
                assetPath: 'assets/images/sumeya-hotel-5.jpg',
                height: 190,
                width: double.infinity,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final MenuItem item;
  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const _MenuCard({
    required this.item,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
            assetPath: item.imageAsset,
            height: 140,
            width: double.infinity,
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${item.category}${item.dietary == null ? '' : ' · ${item.dietary}'}',
                  style: AppTypography.labelSmall(color: AppColors.goldHover),
                ),
                const SizedBox(height: 4),
                Text(item.name, style: AppTypography.titleLarge()),
                const SizedBox(height: 4),
                Text(item.description, style: AppTypography.bodyMedium()),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        CurrencyFormatter.formatEtb(item.priceEtb),
                        style: AppTypography.mono(color: AppColors.emerald)
                            .copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    IconButton(
                      onPressed: quantity > 0 ? onDecrement : null,
                      icon: const Icon(Icons.remove_circle_outline_rounded),
                    ),
                    SizedBox(
                      width: 28,
                      child: Text(
                        '$quantity',
                        textAlign: TextAlign.center,
                        style: AppTypography.titleMedium(),
                      ),
                    ),
                    IconButton(
                      onPressed: onIncrement,
                      icon: const Icon(Icons.add_circle_outline_rounded),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderPanel extends StatelessWidget {
  final RestaurantState state;
  final GlobalKey<FormState> formKey;
  final TextEditingController guestController;
  final TextEditingController roomController;
  final TextEditingController notesController;
  final RestaurantDeliveryType deliveryType;
  final String? feedback;
  final ValueChanged<RestaurantDeliveryType> onDeliveryChanged;
  final VoidCallback onSubmit;

  const _OrderPanel({
    required this.state,
    required this.formKey,
    required this.guestController,
    required this.roomController,
    required this.notesController,
    required this.deliveryType,
    required this.feedback,
    required this.onDeliveryChanged,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.borderWarm),
      ),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Place Dining / Room Order',
              style: AppTypography.headlineMedium(),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (feedback != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.emeraldSoft,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Text(
                  feedback!,
                  style: AppTypography.bodyMedium(color: AppColors.emerald),
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            if (state.selectedItemCount == 0)
              Text(
                'Use + buttons on menu items to build your order.',
                style: AppTypography.bodyMedium(),
              )
            else
              Column(
                children: [
                  for (final item in state.menu)
                    if ((state.quantities[item.id] ?? 0) > 0)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${state.quantities[item.id]}× ${item.name}',
                                style: AppTypography.bodyMedium(),
                              ),
                            ),
                            Text(
                              CurrencyFormatter.formatEtb(
                                item.priceEtb *
                                    (state.quantities[item.id] ?? 0),
                              ),
                              style: AppTypography.mono(
                                color: AppColors.emerald,
                              ),
                            ),
                          ],
                        ),
                      ),
                  const Divider(),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Order Total',
                          style: AppTypography.titleMedium(),
                        ),
                      ),
                      Text(
                        CurrencyFormatter.formatEtb(state.orderTotal),
                        style: AppTypography.mono(color: AppColors.goldHover)
                            .copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ],
              ),
            const SizedBox(height: AppSpacing.md),
            _OrderField(controller: guestController, label: 'Guest name'),
            DropdownButtonFormField<RestaurantDeliveryType>(
              initialValue: deliveryType,
              decoration: const InputDecoration(
                labelText: 'Service type',
                border: OutlineInputBorder(),
              ),
              items: RestaurantDeliveryType.values
                  .map(
                    (type) =>
                        DropdownMenuItem(value: type, child: Text(type.label)),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) onDeliveryChanged(value);
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            _OrderField(
              controller: roomController,
              label: 'Room number (optional)',
              required: false,
            ),
            _OrderField(
              controller: notesController,
              label: 'Dietary / spice notes',
              required: false,
              maxLines: 3,
            ),
            const SizedBox(height: AppSpacing.sm),
            SumeyaPrimaryButton(
              label: 'Submit Kitchen Order',
              backgroundColor: AppColors.emerald,
              onPressed: onSubmit,
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final bool required;
  final int maxLines;

  const _OrderField({
    required this.controller,
    required this.label,
    this.required = true,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: TextFormField(
        controller: controller,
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
