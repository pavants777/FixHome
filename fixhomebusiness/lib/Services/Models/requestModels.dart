

class RequestModel {
  final int? id;
  final int userId;
  final double latitude;
  final double longitude;
  final String serviceType;
  final String? description;
  final bool isAccepted;
  final bool isCompleted;
  final int? acceptedUserId;
  final DateTime? requestedAt;
  final DateTime? acceptedAt;
  final String? address;
  final double distance;

  const RequestModel({
    this.id,
    required this.userId,
    required this.latitude,
    required this.longitude,
    required this.serviceType,
    this.description,
    this.isAccepted = false,
    this.acceptedUserId,
    this.requestedAt,
    this.acceptedAt,
    this.isCompleted = false,
    this.address,
    this.distance = 0.0,
  });

  /// Copy with updates
  RequestModel copyWith({
    int? id,
    int? userId,
    double? latitude,
    double? longitude,
    String? serviceType,
    String? description,
    bool? isAccepted,
    bool? isCompleted,
    int? acceptedUserId,
    DateTime? requestedAt,
    DateTime? acceptedAt,
    String? address,
    double? distance,
  }) {
    return RequestModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      serviceType: serviceType ?? this.serviceType,
      description: description ?? this.description,
      isAccepted: isAccepted ?? this.isAccepted,
      isCompleted: isCompleted ?? this.isCompleted,
      acceptedUserId: acceptedUserId ?? this.acceptedUserId,
      requestedAt: requestedAt ?? this.requestedAt,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      address: address ?? this.address,
      distance: distance ?? this.distance,
    );
  }

  /// Convert JSON → Model
  factory RequestModel.fromJson(Map<String, dynamic> json) {
    return RequestModel(
      id: json['id'],
      userId: json['user_id'],
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      serviceType: json['service_type'],
      description: json['description'],
      isAccepted: json['is_accepted'] ?? false,
      acceptedUserId: json['accepted_user_id'],
      requestedAt: json['requested_at'] != null
          ? DateTime.tryParse(json['requested_at'])
          : null,
      acceptedAt: json['accepted_at'] != null
          ? DateTime.tryParse(json['accepted_at'])
          : null,
      isCompleted: json['isCompleted'] ?? false,
      address: json['address'],
      distance: (json['distance'] as num?)?.toDouble() ?? 0.0,
    );
  }

  /// Convert Model → JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'latitude': latitude,
      'longitude': longitude,
      'service_type': serviceType,
      'description': description,
      'is_accepted': isAccepted,
      'accepted_user_id': acceptedUserId,
      'requested_at': requestedAt?.toIso8601String(),
      'accepted_at': acceptedAt?.toIso8601String(),
      'isCompleted': isCompleted,
      'address': address,
      'distance': distance,
    };
  }
}
