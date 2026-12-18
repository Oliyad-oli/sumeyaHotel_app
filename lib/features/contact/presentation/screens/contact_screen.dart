import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/core/constants/app_assets.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/core/widgets/sumeya_primary_button.dart';
import 'package:sumeya_hotel_app/data/models/hotel_info.dart';
import 'package:sumeya_hotel_app/features/home/presentation/providers/home_provider.dart';
import 'package:sumeya_hotel_app/shared/widgets/hotel_asset_image.dart';
import 'package:url_launcher/url_launcher.dart';

/// Module 13: Contact & Hotel Information (frontend only).
class ContactScreen extends ConsumerStatefulWidget {
  const ContactScreen({super.key});

  @override
  ConsumerState<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends ConsumerState<ContactScreen> {
  final _contactFormKey = GlobalKey<FormState>();
  final _inquiryFormKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _messageController = TextEditingController();
  final _inquiryNameController = TextEditingController();
  final _inquiryEmailController = TextEditingController();
  final _inquiryDetailsController = TextEditingController();
  String _inquiryType = 'Room Reservation';

  static const _inquiryTypes = [
    'Room Reservation',
    'Restaurant / Dining',
    'Airport Pickup',
    'Tour Guidance',
    'Event or Group Stay',
    'General Inquiry',
  ];

  static const _faqs = <({String q, String a})>[
    (
      q: 'What time is check-in and check-out?',
      a: 'Check-in starts at 2:00 PM and check-out is at 11:00 AM. Early check-in or late check-out may be available depending on occupancy.',
    ),
    (
      q: 'Is breakfast included?',
      a: 'Yes. A complimentary Ethiopian and continental breakfast is included with eligible room stays.',
    ),
    (
      q: 'Do you offer airport pickup?',
      a: 'Yes. Airport pickup can be arranged through reception. Please share your flight details in advance.',
    ),
    (
      q: 'Is Sumeya Hotel smoke-free?',
      a: 'Yes. Sumeya Hotel is a 100% smoke-free property for guest comfort and safety.',
    ),
    (
      q: 'How can I make a reservation?',
      a: 'You can reserve through the app, call reception at +251 91 103 8120, or contact reservations by email at reservations@sumeyahotel.et.',
    ),
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _messageController.dispose();
    _inquiryNameController.dispose();
    _inquiryEmailController.dispose();
    _inquiryDetailsController.dispose();
    super.dispose();
  }

  Future<void> _openMap() async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=Sumeya+Hotel+Harar+Ethiopia',
    );
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      _showSnack('Could not open maps on this device.');
    }
  }

  Future<void> _copyAddress(String address) async {
    await Clipboard.setData(ClipboardData(text: address));
    if (mounted) _showSnack('Address copied to clipboard.');
  }

  Future<void> _callReception(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone.replaceAll(' ', ''));
    final ok = await launchUrl(uri);
    if (!ok && mounted) _showSnack('Phone dialer is not available here.');
  }

  Future<void> _sendEmail(String email) async {
    final uri = Uri(scheme: 'mailto', path: email);
    final ok = await launchUrl(uri);
    if (!ok && mounted) _showSnack('Email app is not available here.');
  }

  void _submitContactForm() {
    if (!(_contactFormKey.currentState?.validate() ?? false)) return;
    _showSnack('Thank you, ${_nameController.text.trim()}. Your message has been received (demo).');
    _contactFormKey.currentState?.reset();
    _nameController.clear();
    _emailController.clear();
    _phoneController.clear();
    _messageController.clear();
  }

  void _submitInquiry() {
    if (!(_inquiryFormKey.currentState?.validate() ?? false)) return;
    _showSnack('Inquiry submitted: $_inquiryType. Our team will follow up (demo).');
    _inquiryFormKey.currentState?.reset();
    _inquiryNameController.clear();
    _inquiryEmailController.clear();
    _inquiryDetailsController.clear();
    setState(() => _inquiryType = _inquiryTypes.first);
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.emerald, behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hotelInfo = ref.watch(homeProvider).hotelInfo;
    final isTablet = MediaQuery.sizeOf(context).width >= 760;

    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(title: const Text('Contact & Hotel Info')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _hero(hotelInfo),
                  const SizedBox(height: AppSpacing.xl),
                  _sectionTitle('About Sumeya Hotel', 'Heritage hospitality in the heart of Harar'),
                  const SizedBox(height: AppSpacing.md),
                  _aboutCard(hotelInfo, isTablet),
                  const SizedBox(height: AppSpacing.xl),
                  _sectionTitle('Hotel Facilities', 'Comfort and convenience for every guest'),
                  const SizedBox(height: AppSpacing.md),
                  _facilities(isTablet),
                  const SizedBox(height: AppSpacing.xl),
                  _sectionTitle('Contact Information', 'We are ready to assist you'),
                  const SizedBox(height: AppSpacing.md),
                  _contactCards(hotelInfo, isTablet),
                  const SizedBox(height: AppSpacing.xl),
                  _sectionTitle('Location & Directions', 'Visit us in Harar, Ethiopia'),
                  const SizedBox(height: AppSpacing.md),
                  _locationCard(hotelInfo),
                  const SizedBox(height: AppSpacing.xl),
                  _sectionTitle('Send Us a Message', 'Contact form for questions and feedback'),
                  const SizedBox(height: AppSpacing.md),
                  _contactForm(),
                  const SizedBox(height: AppSpacing.xl),
                  _sectionTitle('Customer Inquiry', 'Request help with bookings, dining, or services'),
                  const SizedBox(height: AppSpacing.md),
                  _inquiryForm(),
                  const SizedBox(height: AppSpacing.xl),
                  _sectionTitle('Frequently Asked Questions', 'Quick answers before you arrive'),
                  const SizedBox(height: AppSpacing.md),
                  _faqSection(),
                  const SizedBox(height: AppSpacing.xl),
                  _socialSection(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _hero(HotelInfo info) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.emerald,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HotelAssetImage(assetPath: AppAssets.exterior, height: 190, width: double.infinity),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('SUMEYA HOTEL · HARAR', style: AppTypography.labelSmall(color: AppColors.goldLight).copyWith(letterSpacing: 1.1)),
                const SizedBox(height: 6),
                Text('We’re here to make your stay comfortable.', style: AppTypography.headlineLarge(color: AppColors.white)),
                const SizedBox(height: 8),
                Text(
                  'A refined stay in Harar with warm Ethiopian hospitality, comfortable rooms, and easy access to the city\'s heritage.',
                  style: AppTypography.bodyMedium(color: AppColors.white.withValues(alpha: 0.9)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTypography.headlineLarge()),
        const SizedBox(height: 4),
        Text(subtitle, style: AppTypography.bodyMedium()),
      ],
    );
  }

  Widget _aboutCard(HotelInfo info, bool isTablet) {
    final text = Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(info.aboutHeading, style: AppTypography.titleLarge()),
          const SizedBox(height: AppSpacing.sm),
          Text(info.aboutSummary, style: AppTypography.bodyMedium()),
          const SizedBox(height: AppSpacing.md),
          for (final point in info.aboutHighlights)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.check_circle_outline_rounded, size: 18, color: AppColors.goldHover),
                  const SizedBox(width: 8),
                  Expanded(child: Text(point, style: AppTypography.bodyMedium(color: AppColors.emerald))),
                ],
              ),
            ),
        ],
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(color: AppColors.borderWarm),
      ),
      clipBehavior: Clip.antiAlias,
      child: isTablet
          ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Expanded(flex: 5, child: HotelAssetImage(assetPath: AppAssets.reception, height: 320)),
              Expanded(flex: 6, child: text),
            ])
          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const HotelAssetImage(assetPath: AppAssets.reception, height: 180, width: double.infinity),
              text,
            ]),
    );
  }

  Widget _facilities(bool isTablet) {
    const facilities = <({IconData icon, String name, String detail})>[
      (icon: Icons.bed_outlined, name: 'Comfortable Rooms', detail: 'Modern rooms and suites with private bathrooms.'),
      (icon: Icons.restaurant_outlined, name: 'Restaurant & Dining', detail: 'Ethiopian and international cuisine.'),
      (icon: Icons.wifi_rounded, name: 'Free Wi-Fi', detail: 'High-speed internet throughout the hotel.'),
      (icon: Icons.local_parking_outlined, name: 'Free Parking', detail: 'Secure on-site parking for guests.'),
      (icon: Icons.airport_shuttle_outlined, name: 'Airport Pickup', detail: 'Arranged transport with advance notice.'),
      (icon: Icons.support_agent_rounded, name: '24/7 Reception', detail: 'Multilingual front desk assistance.'),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: facilities.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isTablet ? 3 : 2,
        mainAxisSpacing: AppSpacing.sm,
        crossAxisSpacing: AppSpacing.sm,
        mainAxisExtent: 132,
      ),
      itemBuilder: (context, index) {
        final f = facilities[index];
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
              Icon(f.icon, color: AppColors.goldHover),
              const SizedBox(height: 8),
              Text(f.name, style: AppTypography.titleMedium().copyWith(fontSize: 13.5), maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              Text(f.detail, style: AppTypography.bodyMedium().copyWith(fontSize: 12), maxLines: 2, overflow: TextOverflow.ellipsis),
            ],
          ),
        );
      },
    );
  }

  Widget _contactCards(HotelInfo info, bool isTablet) {
    final items = [
      (icon: Icons.phone_outlined, label: '24/7 Reception', value: info.receptionPhone, action: () => _callReception(info.receptionPhone)),
      (icon: Icons.explore_outlined, label: 'Reservations & Tours', value: info.toursPhone, action: () => _callReception(info.toursPhone)),
      (icon: Icons.email_outlined, label: 'Email', value: info.email, action: () => _sendEmail(info.email)),
      (icon: Icons.schedule_outlined, label: 'Working Hours', value: 'Reception open 24/7\nCheck-in ${info.checkInTime} · Check-out ${info.checkOutTime}', action: null),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isTablet ? 2 : 1,
        mainAxisSpacing: AppSpacing.sm,
        crossAxisSpacing: AppSpacing.sm,
        mainAxisExtent: 108,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        return InkWell(
          onTap: item.action,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              border: Border.all(color: AppColors.borderWarm),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(color: AppColors.goldPale, borderRadius: BorderRadius.circular(AppSpacing.radiusMd)),
                  child: Icon(item.icon, color: AppColors.emerald),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(item.label, style: AppTypography.labelSmall(color: AppColors.textMuted)),
                      const SizedBox(height: 2),
                      Text(item.value, style: AppTypography.titleMedium(color: AppColors.emerald).copyWith(fontSize: 13.5), maxLines: 2, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                if (item.action != null) const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _locationCard(HotelInfo info) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(color: AppColors.borderWarm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: AppColors.emeraldSoft, borderRadius: BorderRadius.circular(AppSpacing.radiusMd)),
                child: const Icon(Icons.location_on_outlined, color: AppColors.emerald),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Sumeya Hotel Address', style: AppTypography.titleLarge()),
                    const SizedBox(height: 4),
                    Text(info.address, style: AppTypography.bodyMedium()),
                    const SizedBox(height: 4),
                    Text('Harar, Ethiopia', style: AppTypography.bodyMedium(color: AppColors.textMuted)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(color: AppColors.sand, borderRadius: BorderRadius.circular(AppSpacing.radiusLg)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Getting here', style: AppTypography.titleMedium()),
                const SizedBox(height: 6),
                Text(
                  'Located on Charleville Avenue in the Silase area of Harar. Our front desk can assist with directions, airport pickup, and local tour guidance.',
                  style: AppTypography.bodyMedium(),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              ElevatedButton.icon(
                onPressed: _openMap,
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.emerald, foregroundColor: AppColors.white, minimumSize: const Size(0, 46)),
                icon: const Icon(Icons.map_outlined, size: 18),
                label: const Text('Open in Maps'),
              ),
              OutlinedButton.icon(
                onPressed: () => _copyAddress(info.address),
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: const Text('Copy Address'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _contactForm() {
    return _FormCard(
      child: Form(
        key: _contactFormKey,
        child: Column(
          children: [
            _field(_nameController, 'Full name', Icons.person_outline_rounded),
            _field(_emailController, 'Email address', Icons.email_outlined, keyboardType: TextInputType.emailAddress, validator: _emailValidator),
            _field(_phoneController, 'Phone number (optional)', Icons.phone_outlined, keyboardType: TextInputType.phone, required: false),
            _field(_messageController, 'Your message', Icons.message_outlined, maxLines: 4),
            const SizedBox(height: AppSpacing.sm),
            SumeyaPrimaryButton(label: 'Send Message', onPressed: _submitContactForm, backgroundColor: AppColors.emerald),
          ],
        ),
      ),
    );
  }

  Widget _inquiryForm() {
    return _FormCard(
      child: Form(
        key: _inquiryFormKey,
        child: Column(
          children: [
            _field(_inquiryNameController, 'Full name', Icons.person_outline_rounded),
            _field(_inquiryEmailController, 'Email address', Icons.email_outlined, keyboardType: TextInputType.emailAddress, validator: _emailValidator),
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: DropdownButtonFormField<String>(
                initialValue: _inquiryType,
                decoration: _inputDecoration('Inquiry type', Icons.category_outlined),
                items: _inquiryTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _inquiryType = value);
                },
              ),
            ),
            _field(_inquiryDetailsController, 'Inquiry details', Icons.edit_note_rounded, maxLines: 4),
            const SizedBox(height: AppSpacing.sm),
            SumeyaPrimaryButton(label: 'Submit Inquiry', onPressed: _submitInquiry, backgroundColor: AppColors.gold, foregroundColor: AppColors.emeraldDeep),
          ],
        ),
      ),
    );
  }

  Widget _faqSection() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(color: AppColors.borderWarm),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: Column(
          children: [
            for (var i = 0; i < _faqs.length; i++) ...[
              ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                childrenPadding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
                title: Text(_faqs[i].q, style: AppTypography.titleMedium()),
                children: [Text(_faqs[i].a, style: AppTypography.bodyMedium())],
              ),
              if (i != _faqs.length - 1) const Divider(height: 1),
            ],
          ],
        ),
      ),
    );
  }

  Widget _socialSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.sand,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(color: AppColors.borderWarm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Connect with Sumeya Hotel', style: AppTypography.titleLarge()),
          const SizedBox(height: 6),
          Text('Follow us for updates, offers, and Harar hospitality highlights.', style: AppTypography.bodyMedium()),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              _socialChip(Icons.facebook_rounded, 'Facebook', 'https://www.facebook.com/'),
              _socialChip(Icons.camera_alt_outlined, 'Instagram', 'https://www.instagram.com/'),
              _socialChip(Icons.travel_explore_rounded, 'Website', 'https://www.sumeyahotel.et/'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _socialChip(IconData icon, String label, String url) {
    return OutlinedButton.icon(
      onPressed: () async {
        final uri = Uri.parse(url);
        final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
        if (!ok && mounted) _showSnack('Could not open $label.');
      },
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44), backgroundColor: AppColors.white),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType? keyboardType,
    int maxLines = 1,
    bool required = true,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator ?? (required ? (v) => v == null || v.trim().isEmpty ? 'Required' : null : null),
        decoration: _inputDecoration(label, icon),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: AppColors.ivory,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSpacing.radiusMd)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        borderSide: const BorderSide(color: AppColors.borderWarm),
      ),
    );
  }

  String? _emailValidator(String? value) {
    if (value == null || value.trim().isEmpty) return 'Required';
    if (!value.contains('@') || !value.contains('.')) return 'Enter a valid email';
    return null;
  }
}

class _FormCard extends StatelessWidget {
  final Widget child;
  const _FormCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(color: AppColors.borderWarm),
      ),
      child: child,
    );
  }
}
