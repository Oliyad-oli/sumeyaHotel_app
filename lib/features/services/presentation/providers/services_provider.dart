import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/data/models/hotel_service.dart';
import 'package:sumeya_hotel_app/data/models/service_request.dart';
import 'package:sumeya_hotel_app/data/repositories/services_repository.dart';

class ServicesState {
  final List<HotelService> allServices;
  final List<ServiceRequest> requests;
  final String category;
  final String query;

  const ServicesState({
    required this.allServices,
    required this.requests,
    this.category = 'All',
    this.query = '',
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
  }) {
    return ServicesState(
      allServices: allServices ?? this.allServices,
      requests: requests ?? this.requests,
      category: category ?? this.category,
      query: query ?? this.query,
    );
  }
}

class ServicesNotifier extends Notifier<ServicesState> {
  @override
  ServicesState build() {
    final repository = ref.watch(servicesRepositoryProvider);
    return ServicesState(
      allServices: repository.services,
      requests: repository.requests,
    );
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
