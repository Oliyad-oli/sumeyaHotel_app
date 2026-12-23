import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/core/constants/app_assets.dart';
import 'package:sumeya_hotel_app/data/mock_data/services_mock_data.dart';
import 'package:sumeya_hotel_app/data/models/hotel_service.dart';
import 'package:sumeya_hotel_app/data/models/service_request.dart';
import 'package:sumeya_hotel_app/data/services/supabase_service.dart';

class ServicesRepository {
  final List<ServiceRequest> _requests = [];
  int _sequence = 401;

  List<HotelService> get services => ServicesMockData.services;

  List<ServiceRequest> get requests => List.unmodifiable(_requests);

  Future<List<HotelService>> fetchRemoteServices() async {
    if (!SupabaseService.isInitialized) return services;
    final rows = await SupabaseService.client
        .from('services')
        .select('id, name, description, category, price_etb, image_path, is_active')
        .eq('is_active', true)
        .order('name', ascending: true);

    return (rows as List).map((raw) {
      final row = raw as Map<String, dynamic>;
      final price = (row['price_etb'] as num?)?.toDouble() ?? 0;
      final path = (row['image_path'] as String?) ?? '';
      return HotelService(
        id: row['id'] as String,
        name: (row['name'] as String?) ?? 'Hotel Service',
        category: (row['category'] as String?) ?? 'Hospitality',
        description: (row['description'] as String?) ?? '',
        schedule: 'Daily',
        priceEtb: price,
        complimentary: price <= 0,
        featured: true,
        imageAsset: path.startsWith('assets/') ? path : AppAssets.reception,
        available: (row['is_active'] as bool?) ?? true,
      );
    }).toList();
  }

  Future<List<ServiceRequest>> fetchRemoteRequests() async {
    if (!SupabaseService.isInitialized) return requests;
    final client = SupabaseService.client;
    if (client.auth.currentUser == null) return const [];

    final rows = await client
        .from('service_requests')
        .select('id, service_id, requested_for, guest_name, guest_phone, details, status, created_at, services(name)')
        .order('created_at', ascending: false)
        .limit(50);

    final mapped = (rows as List)
        .map((raw) => _fromRow(raw as Map<String, dynamic>))
        .toList();
    _requests
      ..clear()
      ..addAll(mapped);
    return requests;
  }

  Future<ServiceRequest> createRequestRemote(ServiceRequestDraft draft) async {
    final client = SupabaseService.client;
    final user = client.auth.currentUser;
    if (user == null) {
      throw StateError('Please sign in to submit a service request.');
    }

    final detailsParts = <String>[
      if (draft.roomNumber.trim().isNotEmpty) 'Room ${draft.roomNumber.trim()}',
      if (draft.notes.trim().isNotEmpty) draft.notes.trim(),
    ];

    final row = await client
        .from('service_requests')
        .insert({
          'service_id': draft.serviceId,
          'user_id': user.id,
          'requested_for': draft.requestedFor.toUtc().toIso8601String(),
          'guest_name': draft.guestName.trim(),
          'guest_phone': draft.phone.trim(),
          'details': detailsParts.isEmpty ? null : detailsParts.join(' — '),
          'status': 'pending',
        })
        .select('id, service_id, requested_for, guest_name, guest_phone, details, status, created_at, services(name)')
        .single();

    final created = _fromRow(row);
    _requests.insert(0, created);
    return created;
  }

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

  static ServiceRequest _fromRow(Map<String, dynamic> row) {
    final serviceMap = row['services'] as Map<String, dynamic>?;
    final id = row['id'] as String;
    final details = (row['details'] as String?) ?? '';
    return ServiceRequest(
      id: id,
      reference: 'SRV-${id.substring(0, id.length >= 6 ? 6 : id.length).toUpperCase()}',
      serviceId: (row['service_id'] as String?) ?? '',
      serviceName: (serviceMap?['name'] as String?) ?? 'Hotel Service',
      guestName: (row['guest_name'] as String?) ?? '',
      phone: (row['guest_phone'] as String?) ?? '',
      roomNumber: '',
      requestedFor: row['requested_for'] != null
          ? DateTime.parse(row['requested_for'] as String)
          : DateTime.parse(row['created_at'] as String),
      notes: details,
      status: _parseStatus((row['status'] as String?) ?? 'pending'),
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }

  static ServiceRequestStatus _parseStatus(String value) {
    switch (value.toLowerCase()) {
      case 'in_progress':
        return ServiceRequestStatus.confirmed;
      case 'completed':
        return ServiceRequestStatus.completed;
      case 'cancelled':
        return ServiceRequestStatus.cancelled;
      default:
        return ServiceRequestStatus.submitted;
    }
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
