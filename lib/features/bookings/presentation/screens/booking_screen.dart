import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/routing/app_routes.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/core/utils/currency_formatter.dart';
import 'package:sumeya_hotel_app/core/widgets/sumeya_primary_button.dart';
import 'package:sumeya_hotel_app/data/models/booking.dart';
import 'package:sumeya_hotel_app/data/models/room_category.dart';
import 'package:sumeya_hotel_app/data/repositories/bookings_repository.dart';
import 'package:sumeya_hotel_app/features/bookings/presentation/providers/bookings_provider.dart';
import 'package:sumeya_hotel_app/features/home/presentation/providers/home_provider.dart';
import 'package:sumeya_hotel_app/features/rooms/presentation/providers/rooms_provider.dart';
import 'package:sumeya_hotel_app/data/services/supabase_service.dart';
import 'package:sumeya_hotel_app/shared/widgets/hotel_asset_image.dart';

class BookingScreen extends ConsumerStatefulWidget {
  final String? categoryId;

  const BookingScreen({super.key, this.categoryId});

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _nationalityController = TextEditingController(text: 'Ethiopia');
  final _requestsController = TextEditingController();

  late DateTime _checkIn;
  late DateTime _checkOut;
  int _guests = 1;
  int _rooms = 1;
  int _step = 0;
  String? _selectedCategoryId;
  Booking? _confirmedBooking;
  String? _error;

  @override
  void initState() {
    super.initState();
    final home = ref.read(homeProvider);
    _checkIn = home.checkInDate;
    _checkOut = home.checkOutDate;
    _guests = home.guests;
    _rooms = home.roomsCount;
    _selectedCategoryId = widget.categoryId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _nationalityController.dispose();
    _requestsController.dispose();
    super.dispose();
  }

  int get _nights => _checkOut.difference(_checkIn).inDays;

  Future<void> _pickDate({required bool isCheckIn}) async {
    final initial = isCheckIn ? _checkIn : _checkOut;
    final first = isCheckIn
        ? DateTime.now()
        : _checkIn.add(const Duration(days: 1));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (!mounted) return;
    if (picked == null) return;
    setState(() {
      if (isCheckIn) {
        _checkIn = picked;
        if (!_checkOut.isAfter(_checkIn)) {
          _checkOut = _checkIn.add(const Duration(days: 1));
        }
      } else {
        _checkOut = picked;
      }
      _error = null;
    });
  }

  RoomCategory? get _selectedCategory {
    final categories = ref.read(roomsProvider).allCategories;
    for (final category in categories) {
      if (category.id == _selectedCategoryId) return category;
    }
    return null;
  }

  BookingPricing? get _pricing {
    final category = _selectedCategory;
    if (category == null || _nights < 1) return null;
    return ref
        .read(bookingsRepositoryProvider)
        .calculatePricing(category: category, nights: _nights, rooms: _rooms);
  }

  Future<void> _confirm() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final category = _selectedCategory;
    if (category == null) {
      setState(() => _error = 'Please select a room category.');
      return;
    }
    if (SupabaseService.isInitialized) {
      final isUuid = RegExp(
        r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
      ).hasMatch(category.id.trim());
      final roomsState = ref.read(roomsProvider);
      if (!isUuid || !roomsState.isRemoteCatalog) {
        setState(() {
          _error =
              'Live room catalog is not synced from Supabase yet. Please wait a moment and try again, or ask an admin to seed room categories/rooms in Supabase.';
        });
        return;
      }
    }
    final result = await ref
        .read(bookingsProvider.notifier)
        .create(
          BookingDraft(
            categoryId: category.id,
            checkInDate: _checkIn,
            checkOutDate: _checkOut,
            guests: _guests,
            rooms: _rooms,
            guestName: _nameController.text,
            guestEmail: _emailController.text,
            guestPhone: _phoneController.text,
            nationality: _nationalityController.text,
            specialRequests: _requestsController.text,
          ),
        );
    if (!mounted) return;
    if (result.booking == null) {
      setState(
        () => _error = result.error ?? 'Could not complete the reservation.',
      );
      return;
    }
    setState(() {
      _confirmedBooking = result.booking;
      _step = 3;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(roomsProvider).allCategories;
    if (_selectedCategoryId == null && categories.isNotEmpty) {
      _selectedCategoryId = categories.first.id;
    }
    final category = _selectedCategory;
    final pricing = _pricing;

    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(
        title: Text(_step == 3 ? 'Reservation Confirmed' : 'Reserve Your Stay'),
        actions: [
          IconButton(
            tooltip: 'Booking history',
            onPressed: () => context.push(AppRoutes.bookingHistory),
            icon: const Icon(Icons.history_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_step < 3) _StepIndicator(step: _step),
                  if (_error != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    _MessageBox(message: _error!, isError: true),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  if (_step == 0)
                    _StayDetails(
                      checkIn: _checkIn,
                      checkOut: _checkOut,
                      guests: _guests,
                      rooms: _rooms,
                      nights: _nights,
                      onPickDate: _pickDate,
                      onGuestsChanged: (value) =>
                          setState(() => _guests = value),
                      onRoomsChanged: (value) => setState(() => _rooms = value),
                      onContinue: _nights > 0
                          ? () => setState(() => _step = 1)
                          : null,
                    )
                  else if (_step == 1)
                    _RoomSelection(
                      categories: categories,
                      selectedId: _selectedCategoryId,
                      onSelected: (id) => setState(() {
                        _selectedCategoryId = id;
                        _error = null;
                      }),
                      onBack: () => setState(() => _step = 0),
                      onContinue: _selectedCategoryId == null
                          ? null
                          : () => setState(() => _step = 2),
                    )
                  else if (_step == 2)
                    _GuestDetails(
                      formKey: _formKey,
                      nameController: _nameController,
                      emailController: _emailController,
                      phoneController: _phoneController,
                      nationalityController: _nationalityController,
                      requestsController: _requestsController,
                      category: category,
                      pricing: pricing,
                      nights: _nights,
                      rooms: _rooms,
                      onBack: () => setState(() => _step = 1),
                      onConfirm: _confirm,
                    )
                  else
                    _Confirmation(
                      booking: _confirmedBooking!,
                      onHistory: () => context.push(AppRoutes.bookingHistory),
                      onDone: () => context.go(AppRoutes.home),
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

class _StepIndicator extends StatelessWidget {
  final int step;

  const _StepIndicator({required this.step});

  @override
  Widget build(BuildContext context) {
    final labels = ['Stay', 'Room', 'Guest'];
    return Row(
      children: List.generate(labels.length, (index) {
        final active = index <= step;
        return Expanded(
          child: Column(
            children: [
              Container(
                height: 4,
                decoration: BoxDecoration(
                  color: active ? AppColors.gold : AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                labels[index],
                style: AppTypography.labelSmall(
                  color: active ? AppColors.emerald : AppColors.textMuted,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _StayDetails extends StatelessWidget {
  final DateTime checkIn;
  final DateTime checkOut;
  final int guests;
  final int rooms;
  final int nights;
  final Future<void> Function({required bool isCheckIn}) onPickDate;
  final ValueChanged<int> onGuestsChanged;
  final ValueChanged<int> onRoomsChanged;
  final VoidCallback? onContinue;

  const _StayDetails({
    required this.checkIn,
    required this.checkOut,
    required this.guests,
    required this.rooms,
    required this.nights,
    required this.onPickDate,
    required this.onGuestsChanged,
    required this.onRoomsChanged,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    return _Panel(
      title: 'Dates & Occupancy',
      subtitle: 'Check-in is from 2:00 PM and check-out is by 11:00 AM.',
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _DateTile(
                  label: 'Check-in',
                  date: checkIn,
                  onTap: () => onPickDate(isCheckIn: true),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _DateTile(
                  label: 'Check-out',
                  date: checkOut,
                  onTap: () => onPickDate(isCheckIn: false),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _CounterRow(
            label: 'Guests',
            value: guests,
            min: 1,
            max: 6,
            onChanged: onGuestsChanged,
          ),
          const Divider(height: 28),
          _CounterRow(
            label: 'Rooms',
            value: rooms,
            min: 1,
            max: 3,
            onChanged: onRoomsChanged,
          ),
          const SizedBox(height: AppSpacing.md),
          _SummaryStrip(
            label: 'Length of stay',
            value: '$nights ${nights == 1 ? 'night' : 'nights'}',
          ),
          const SizedBox(height: AppSpacing.md),
          SumeyaPrimaryButton(
            label: 'Choose Room',
            onPressed: onContinue,
            trailingIcon: Icons.arrow_forward_rounded,
          ),
        ],
      ),
    );
  }
}

class _RoomSelection extends StatelessWidget {
  final List<RoomCategory> categories;
  final String? selectedId;
  final ValueChanged<String> onSelected;
  final VoidCallback onBack;
  final VoidCallback? onContinue;

  const _RoomSelection({
    required this.categories,
    required this.selectedId,
    required this.onSelected,
    required this.onBack,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    return _Panel(
      title: 'Choose a Room',
      subtitle: 'Select the category that suits your stay.',
      child: Column(
        children: [
          for (final category in categories)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: InkWell(
                onTap: () => onSelected(category.id),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: selectedId == category.id
                        ? AppColors.emeraldSoft
                        : AppColors.white,
                    border: Border.all(
                      color: selectedId == category.id
                          ? AppColors.emerald
                          : AppColors.borderWarm,
                    ),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusSm,
                        ),
                        child: HotelAssetImage(
                          assetPath: category.imageAsset,
                          width: 82,
                          height: 82,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              category.name,
                              style: AppTypography.titleMedium(
                                color: AppColors.emerald,
                              ),
                            ),
                            Text(
                              '${category.bedConfig} · Up to ${category.maxGuests} guests',
                              style: AppTypography.bodyMedium().copyWith(
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              '${CurrencyFormatter.formatEtb(category.baseRateEtb)} / night',
                              style: AppTypography.mono(
                                color: AppColors.goldHover,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        selectedId == category.id
                            ? Icons.check_circle_rounded
                            : Icons.circle_outlined,
                        color: AppColors.emerald,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onBack,
                  child: const Text('Back'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: SumeyaPrimaryButton(
                  label: 'Guest Details',
                  onPressed: onContinue,
                  trailingIcon: Icons.arrow_forward_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GuestDetails extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController phoneController;
  final TextEditingController nationalityController;
  final TextEditingController requestsController;
  final RoomCategory? category;
  final BookingPricing? pricing;
  final int nights;
  final int rooms;
  final VoidCallback onBack;
  final VoidCallback onConfirm;

  const _GuestDetails({
    required this.formKey,
    required this.nameController,
    required this.emailController,
    required this.phoneController,
    required this.nationalityController,
    required this.requestsController,
    required this.category,
    required this.pricing,
    required this.nights,
    required this.rooms,
    required this.onBack,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return _Panel(
      title: 'Guest Details',
      subtitle: 'We will use these details for your reservation confirmation.',
      child: Form(
        key: formKey,
        child: Column(
          children: [
            _Field(controller: nameController, label: 'Full name'),
            _Field(
              controller: emailController,
              label: 'Email address',
              keyboardType: TextInputType.emailAddress,
              validator: (value) => value != null && value.contains('@')
                  ? null
                  : 'Enter a valid email',
            ),
            _Field(
              controller: phoneController,
              label: 'Phone number',
              keyboardType: TextInputType.phone,
            ),
            _Field(controller: nationalityController, label: 'Nationality'),
            _Field(
              controller: requestsController,
              label: 'Special requests (optional)',
              maxLines: 3,
              required: false,
            ),
            if (category != null && pricing != null) ...[
              const SizedBox(height: AppSpacing.sm),
              _PriceSummary(
                category: category!,
                pricing: pricing!,
                nights: nights,
                rooms: rooms,
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onBack,
                    child: const Text('Back'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: SumeyaPrimaryButton(
                    label: 'Confirm Reservation',
                    backgroundColor: AppColors.gold,
                    onPressed: onConfirm,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Confirmation extends StatelessWidget {
  final Booking booking;
  final VoidCallback onHistory;
  final VoidCallback onDone;

  const _Confirmation({
    required this.booking,
    required this.onHistory,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    return _Panel(
      title: 'Your stay is reserved',
      subtitle: 'Save your booking reference for future self-service.',
      child: Column(
        children: [
          const Icon(
            Icons.check_circle_rounded,
            size: 72,
            color: AppColors.success,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            booking.reference,
            style: AppTypography.mono(color: AppColors.emerald)
                .copyWith(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Room ${booking.roomNumber} · ${booking.nights} nights',
            style: AppTypography.titleMedium(),
          ),
          const SizedBox(height: AppSpacing.md),
          _SummaryStrip(
            label: 'Total amount',
            value: CurrencyFormatter.formatEtb(booking.totalAmountEtb),
          ),
          const SizedBox(height: AppSpacing.md),
          SumeyaPrimaryButton(
            label: 'View Booking History',
            onPressed: onHistory,
            trailingIcon: Icons.history_rounded,
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton(onPressed: onDone, child: const Text('Back to Home')),
        ],
      ),
    );
  }
}

class _PriceSummary extends StatelessWidget {
  final RoomCategory category;
  final BookingPricing pricing;
  final int nights;
  final int rooms;

  const _PriceSummary({
    required this.category,
    required this.pricing,
    required this.nights,
    required this.rooms,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.ivory,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.borderWarm),
      ),
      child: Column(
        children: [
          _SummaryStrip(
            label: '${category.name} × $nights nights × $rooms room(s)',
            value: CurrencyFormatter.formatEtb(pricing.roomSubtotalEtb),
          ),
          const SizedBox(height: 8),
          _SummaryStrip(
            label: 'Service charge (10%)',
            value: CurrencyFormatter.formatEtb(pricing.serviceChargeEtb),
          ),
          const SizedBox(height: 8),
          _SummaryStrip(
            label: 'VAT (15%)',
            value: CurrencyFormatter.formatEtb(pricing.taxEtb),
          ),
          const Divider(height: 24),
          _SummaryStrip(
            label: 'Estimated total',
            value: CurrencyFormatter.formatEtb(pricing.totalAmountEtb),
            emphasize: true,
          ),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const _Panel({
    required this.title,
    required this.subtitle,
    required this.child,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.headlineMedium()),
          const SizedBox(height: 4),
          Text(subtitle, style: AppTypography.bodyMedium()),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}

class _DateTile extends StatelessWidget {
  final String label;
  final DateTime date;
  final VoidCallback onTap;

  const _DateTile({
    required this.label,
    required this.date,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: AppColors.ivory,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: AppColors.borderWarm),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTypography.labelSmall()),
            const SizedBox(height: 4),
            Text(
              CurrencyFormatter.formatMediumDate(date),
              style: AppTypography.titleMedium(color: AppColors.emerald),
            ),
          ],
        ),
      ),
    );
  }
}

class _CounterRow extends StatelessWidget {
  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  const _CounterRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: AppTypography.titleMedium())),
        IconButton(
          onPressed: value > min ? () => onChanged(value - 1) : null,
          icon: const Icon(Icons.remove_circle_outline_rounded),
        ),
        SizedBox(
          width: 32,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: AppTypography.titleMedium(),
          ),
        ),
        IconButton(
          onPressed: value < max ? () => onChanged(value + 1) : null,
          icon: const Icon(Icons.add_circle_outline_rounded),
        ),
      ],
    );
  }
}

class _SummaryStrip extends StatelessWidget {
  final String label;
  final String value;
  final bool emphasize;

  const _SummaryStrip({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTypography.bodyMedium(
              color: emphasize ? AppColors.emerald : AppColors.textMuted,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: emphasize
              ? AppTypography.mono(color: AppColors.goldHover)
                    .copyWith(fontWeight: FontWeight.w700)
              : AppTypography.titleMedium(color: AppColors.emerald),
        ),
      ],
    );
  }
}

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final TextInputType? keyboardType;
  final int maxLines;
  final bool required;
  final String? Function(String?)? validator;

  const _Field({
    required this.controller,
    required this.label,
    this.keyboardType,
    this.maxLines = 1,
    this.required = true,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator:
            validator ??
            (value) => required && (value == null || value.trim().isEmpty)
                ? 'This field is required'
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

class _MessageBox extends StatelessWidget {
  final String message;
  final bool isError;

  const _MessageBox({required this.message, required this.isError});

  @override
  Widget build(BuildContext context) {
    return Container(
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
