import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sumeya_hotel_app/data/models/service_request.dart';
import 'package:sumeya_hotel_app/data/models/hotel_service.dart';
import 'package:sumeya_hotel_app/data/repositories/services_repository.dart';
import 'package:sumeya_hotel_app/features/services/presentation/providers/services_provider.dart';

void main() {
  test('service repository exposes website-aligned service catalog', () {
    final repository = ServicesRepository();

    expect(repository.services, hasLength(10));
    expect(
      repository.services.map((service) => service.id),
      containsAll([
        'srv-restaurant',
        'srv-wifi',
        'srv-majlis',
        'srv-room-service',
        'srv-concierge',
      ]),
    );
  });

  test(
    'service request creates a reference and appears in request history',
    () {
      final repository = ServicesRepository();
      final request = repository.createRequest(
        ServiceRequestDraft(
          serviceId: 'srv-room-service',
          guestName: 'Test Guest',
          phone: '+251 91 000 0000',
          roomNumber: '302',
          requestedFor: DateTime(2027, 1, 10, 18),
          notes: 'Fresh macchiato',
        ),
      );

      expect(request.reference, startsWith('SRV-401-'));
      expect(request.serviceName, 'Room Service & Fresh Macchiato');
      expect(repository.requests, contains(request));
    },
  );

  test('service provider filters by category and query', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(servicesProvider.notifier);

    notifier.setCategory('Dining');
    expect(
      container.read(servicesProvider).filteredServices,
      everyElement(
        predicate<HotelService>((service) => service.category == 'Dining'),
      ),
    );

    notifier.setQuery('macchiato');
    expect(container.read(servicesProvider).filteredServices, hasLength(1));
    expect(
      container.read(servicesProvider).filteredServices.first.id,
      'srv-room-service',
    );
  });
}
