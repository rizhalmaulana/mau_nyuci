class DriverProfileModel {
  final String id;
  final String name;
  final String email;
  final String? phoneNumber;
  final String? vehiclePlateNumber;
  final String? vehicleType;
  final bool isAvailable;
  final double unsettledCash;
  final String? photoUrl;

  DriverProfileModel({
    required this.id,
    required this.name,
    required this.email,
    this.phoneNumber,
    this.vehiclePlateNumber,
    this.vehicleType,
    required this.isAvailable,
    required this.unsettledCash,
    this.photoUrl,
  });

  factory DriverProfileModel.fromJson(Map<String, dynamic> json) {
    return DriverProfileModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phoneNumber: json['phoneNumber'],
      vehiclePlateNumber: json['vehiclePlateNumber'],
      vehicleType: json['vehicleType'],
      isAvailable: json['isAvailable'] ?? false,
      unsettledCash: (json['unsettledCash'] as num?)?.toDouble() ?? 0.0,
      photoUrl: json['photoUrl'],
    );
  }
}
