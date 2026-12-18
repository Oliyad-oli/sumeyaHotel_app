import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/data/mock_data/services_mock_data.dart';
import 'package:sumeya_hotel_app/data/models/hotel_service.dart';
import 'package:sumeya_hotel_app/data/models/service_request.dart';

class ServicesRepository {
  final List<ServiceRequest> _requests = [];
  int _sequence = 401;

  List<HotelService> get services => ServicesMockData.services;

  List<ServiceRequest> get requests => List.unmodifiable(_requests);

  ServiceRequest createRequest(ServiceRequestDraft draft) {
    final service = services
        .where((item) => item.id == draft.serviceId)
        .firstOrNull;
    if (service == null) {
      throw StateError('Service not found.');
    }

    if (!service.available) {
      throw StateError('This service is currently unavailable.');
    }
    final request = ServiceRequest(
      id: 'service-request-${DateTime.now().microsecondsSinceEpoch}',
      reference: 'SRV-${_sequence++}-${_randomCode()}',
      serviceId: service.id,
      serviceName: service.name,
      guestName: draft.guestName.trim(),
      phone: draft.phone.trim(),
      roomNumber: draft.roomNumber.trim(),
      requestedFor: draft.requestedFor,
      notes: draft.notes.trim(),
      status: ServiceRequestStatus.submitted,
      createdAt: DateTime.now(),
    );
    _requests.insert(0, request);
    return request;
  }

  void resolveRequest(String requestId) {
    final index = _requests.indexWhere((request) => request.id == requestId);
    if (index == -1) return;
    _requests[index] = _requests[index].copyWith(
      status: ServiceRequestStatus.completed,
    );
  }

  String _randomCode() {
    const characters = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
    final random = Random();
    return List.generate(
      3,
      (_) => characters[random.nextInt(characters.length)],
    ).join();
  }
}

final servicesRepositoryProvider = Provider<ServicesRepository>(
  (ref) => ServicesRepository(),
);
