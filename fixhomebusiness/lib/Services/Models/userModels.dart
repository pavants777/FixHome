class BusinessUser {
  final int? id;
  String name;
  String email;
  String phone;
  String? shopName;
  String password;
  String? address;
  String? pincode;
  bool isVerified;
  bool isOverfied;
  DateTime? createdAt;
  double? latitude;
  double? longitude;
  String? serviceType;
  bool isAvailable;
  String? fcmToken;
  String? socketId;

  BusinessUser({
    this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.shopName,
    required this.password,
    this.address,
    this.pincode,
    this.isVerified = false,
    this.isOverfied = false,
    this.createdAt,
    this.latitude,
    this.longitude,
    this.serviceType,
    this.isAvailable = false,
    this.fcmToken,
    this.socketId,
  });

  // Convert JSON → Model
  
  factory BusinessUser.fromJson(Map<String, dynamic> json) {
    return BusinessUser(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      shopName: json['shopName'],
      password: json['password'],
      address: json['address'],
      pincode: json['pincode'],
      isVerified: (json['isVerified'] == 1 || json['isVerified'] == true),
      isOverfied: (json['isOverfied'] == 1 || json['isOverfied'] == true),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      latitude: json['latitude'] != null
          ? double.tryParse(json['latitude'].toString())
          : null,
      longitude: json['longitude'] != null
          ? double.tryParse(json['longitude'].toString())
          : null,
      serviceType: json['serviceType'],
      isAvailable: (json['isAvailable'] == 1 || json['isAvailable'] == true),
      fcmToken: json['fcm_token'],
      socketId: json['socketId'],
    );
  }

  // Convert Model → JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'shopName': shopName,
      'password': password,
      'address': address,
      'pincode': pincode,
      'isVerified': isVerified,
      'isOverfied': isOverfied,
      'createdAt': createdAt?.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'serviceType': serviceType,
      'isAvailable': isAvailable,
      'fcm_token': fcmToken,
      'socketId': socketId,
    };
  }
}
