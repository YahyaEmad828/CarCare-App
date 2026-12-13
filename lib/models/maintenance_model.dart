import 'car_model.dart';

class MaintenanceModel {
  final int? id;
  final CarModel car;
  final String description;
  final double cost;
  final DateTime date;
  String status;
  bool isCompleted;

  MaintenanceModel({
    this.id,
    required this.car,
    required this.description,
    required this.cost,
    required this.date,
    this.status = 'Pending',
    this.isCompleted = false,
  });

  factory MaintenanceModel.fromJson(Map<String, dynamic> json, CarModel car) {
    final status = json['status']?.toString() ?? 'Pending';

    return MaintenanceModel(
      id: json['id'] == null ? null : int.parse(json['id'].toString()),
      car: car,
      description:
          json['description']?.toString() ?? json['issue']?.toString() ?? '',
      cost: double.tryParse(json['cost'].toString()) ?? 0,
      date: DateTime.parse(json['maintenance_date'].toString()),
      status: status,
      isCompleted: status == 'Completed',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'car_id': car.id,
      'issue': description,
      'description': description,
      'maintenance_date':
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
      'status': status,
      'cost': cost,
    };
  }
}
