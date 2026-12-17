import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sumeya_hotel_app/features/profile/presentation/providers/profile_provider.dart';

void main() {
  test('profile preferences update language and notification settings', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(profilePreferencesProvider.notifier);

    notifier.setLanguage(ProfileLanguage.amharic);
    notifier.setBookingNotifications(false);
    notifier.setServiceNotifications(false);
    notifier.setPromotionalNotifications(true);

    final state = container.read(profilePreferencesProvider);
    expect(state.language, ProfileLanguage.amharic);
    expect(state.bookingNotifications, isFalse);
    expect(state.serviceNotifications, isFalse);
    expect(state.promotionalNotifications, isTrue);
  });
}
