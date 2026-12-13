class CustomerModel {
  final int? id;
  final String fullName;
  final String phoneNumber;
  final String email;
  final String address;

  // Kept for compatibility with existing mock data and screens.
  final String nationalId;

  CustomerModel({
    this.id,
    required this.fullName,
    required this.phoneNumber,
    this.email = '',
    this.address = '',
    this.nationalId = '',
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      id: json['id'] == null ? null : int.parse(json['id'].toString()),
      fullName: json['full_name']?.toString() ?? '',
      phoneNumber: json['phone']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'full_name': fullName,
      'phone': phoneNumber,
      'email': email,
      'address': address,
    };
  }
}
