class CarModel {
  final int? id;
  final String brand;
  final String model;
  final int year;
  final String fuelType;
  final String transmission;
  final String plateNumber;
  String status;

  CarModel({
    this.id,
    required this.brand,
    required this.model,
    required this.year,
    required this.fuelType,
    required this.transmission,
    required this.plateNumber,
    this.status = 'Available',
  });

  factory CarModel.fromJson(Map<String, dynamic> json) {
    return CarModel(
      id: json['id'] == null ? null : int.parse(json['id'].toString()),
      brand: json['brand']?.toString() ?? '',
      model: json['model']?.toString() ?? '',
      year: int.parse(json['year'].toString()),
      fuelType: json['fuel_type']?.toString() ?? 'Petrol',
      transmission: json['transmission']?.toString() ?? 'Automatic',
      plateNumber: json['plate_number']?.toString() ?? '',
      status: json['status']?.toString() ?? 'Available',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'brand': brand,
      'model': model,
      'year': year,
      'fuel_type': fuelType,
      'transmission': transmission,
      'plate_number': plateNumber,
      'status': status,
    };
  }
}
