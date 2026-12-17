enum ServiceRequestStatus { submitted, confirmed, completed, cancelled }

class ServiceRequest {
  final String id;
  final String reference;
  final String serviceId;
  final String serviceName;
  final String guestName;
  final String phone;
  final String roomNumber;
  final DateTime requestedFor;
  final String notes;
  final ServiceRequestStatus status;
  final DateTime createdAt;

  const ServiceRequest({
    required this.id,
    required this.reference,
    required this.serviceId,
    required this.serviceName,
    required this.guestName,
    required this.phone,
    required this.roomNumber,
    required this.requestedFor,
    required this.notes,
    required this.status,
    required this.createdAt,
  });
}

class ServiceRequestDraft {
  final String serviceId;
  final String guestName;
  final String phone;
  final String roomNumber;
  final DateTime requestedFor;
  final String notes;

  const ServiceRequestDraft({
    required this.serviceId,
    required this.guestName,
    required this.phone,
    required this.roomNumber,
    required this.requestedFor,
    required this.notes,
  });
}
