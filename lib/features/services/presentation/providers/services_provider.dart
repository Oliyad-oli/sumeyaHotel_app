import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/data/models/hotel_service.dart';
import 'package:sumeya_hotel_app/data/models/service_request.dart';
import 'package:sumeya_hotel_app/data/repositories/services_repository.dart';
import 'package:sumeya_hotel_app/data/services/supabase_error_mapper.dart';
import 'package:sumeya_hotel_app/data/services/supabase_service.dart';

class ServicesState {
  final List<HotelService> allServices;
  final List<ServiceRequest> requests;
  final String category;
  final String query;
  final String? error;

  const ServicesState({
    required this.allServices,
    required this.requests,
    this.category = 'All',
    this.query = '',
    this.error,
  });

  List<HotelService> get filteredServices {
    final normalizedQuery = query.trim().toLowerCase();
    return allServices.where((service) {
      if (category != 'All' && service.category != category) return false;
      if (normalizedQuery.isEmpty) return true;
      return '${service.name} ${service.category} ${service.description}'
          .toLowerCase()
          .contains(normalizedQuery);
    }).toList();
  }

  ServicesState copyWith({
    List<HotelService>? allServices,
    List<ServiceRequest>? requests,
    String? category,
    String? query,
    String? error,
    bool clearError = false,
  }) {
    return ServicesState(
      allServices: allServices ?? this.allServices,
      requests: requests ?? this.requests,
      category: category ?? this.category,
      query: query ?? this.query,
      error: clearError ? null : error ?? this.error,
    );
  }
}

class ServicesNotifier extends Notifier<ServicesState> {
  bool _remoteLoaded = false;

  @override
  ServicesState build() {
    final repository = ref.watch(servicesRepositoryProvider);
    if (SupabaseService.isInitialized) {
      Future.microtask(loadRemoteData);
    }
    return ServicesState(
      allServices: repository.services,
      requests: repository.requests,
    );
  }

  Future<void> loadRemoteData({bool force = false}) async {
    if (!SupabaseService.isInitialized || (_remoteLoaded && !force)) return;
    _remoteLoaded = true;
    final repository = ref.read(servicesRepositoryProvider);
    try {
      final remoteServices = await repository.fetchRemoteServices();
      final remoteRequests = await repository.fetchRemoteRequests();
      state = state.copyWith(
        allServices: remoteServices.isNotEmpty ? remoteServices : null,
        requests: remoteRequests,
        clearError: true,
      );
    } catch (_) {
      // Keep local catalog if remote fetch fails.
    }
  }

  void setCategory(String category) {
    state = state.copyWith(category: category);
  }

  void setQuery(String query) {
    state = state.copyWith(query: query);
  }

  void resolveRequest(String requestId) {
    final repository = ref.read(servicesRepositoryProvider);
    repository.resolveRequest(requestId);
    state = state.copyWith(requests: repository.requests);
  }

  Future<ServiceRequest?> submitRequestAsync(ServiceRequestDraft draft) async {
    final repository = ref.read(servicesRepositoryProvider);
    if (SupabaseService.isInitialized) {
      try {
        final request = await repository.createRequestRemote(draft);
        state = state.copyWith(requests: repository.requests, clearError: true);
        return request;
      } catch (e) {
        state = state.copyWith(
          error: SupabaseErrorMapper.toUserMessage(
            e,
            fallback: 'Unable to submit service request right now.',
          ),
        );
        return null;
      }
    }
    return submitRequest(draft);
  }

  ServiceRequest? submitRequest(ServiceRequestDraft draft) {
    final repository = ref.read(servicesRepositoryProvider);
    try {
      final request = repository.createRequest(draft);
      state = state.copyWith(requests: repository.requests);
      return request;
    } on StateError {
      return null;
    }
  }
}

final servicesProvider = NotifierProvider<ServicesNotifier, ServicesState>(
  ServicesNotifier.new,
);
