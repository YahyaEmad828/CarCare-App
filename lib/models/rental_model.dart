import 'car_model.dart';
import 'customer_model.dart';

class RentalModel {
  final int id;
  final CarModel car;
  final CustomerModel customer;

  final DateTime pickupDate;
  final DateTime expectedReturnDate;
  final DateTime? actualReturnDate;

  final double rentalPrice;
  double amountPaid;

  RentalModel({
    required this.id,
    required this.car,
    required this.customer,
    required this.pickupDate,
    required this.expectedReturnDate,
    required this.rentalPrice,
    required this.amountPaid,
    this.actualReturnDate,
  });

  double get remainingAmount => rentalPrice - amountPaid;

  bool get isReturned => actualReturnDate != null;

  factory RentalModel.fromJson(Map<String, dynamic> json) {
    return RentalModel(
      id: int.parse(json['id'].toString()),
      car: CarModel(
        id: int.parse(json['car_id'].toString()),
        brand: json['brand'] ?? '',
        model: json['model'] ?? '',
        year: 0,
        fuelType: '',
        transmission: '',
        plateNumber: json['plate_number'] ?? '',
        status: json['actual_return_date'] == null ? 'Rented' : 'Available',
      ),
      customer: CustomerModel(
        id: int.parse(json['customer_id'].toString()),
        fullName: json['full_name'] ?? '',
        phoneNumber: json['phone'] ?? '',
        email: '',
        address: '',
      ),
      pickupDate: DateTime.parse(json['pickup_date'].toString()),
      expectedReturnDate: DateTime.parse(
        json['expected_return_date'].toString(),
      ),
      actualReturnDate: json['actual_return_date'] == null
          ? null
          : DateTime.parse(json['actual_return_date'].toString()),
      rentalPrice: double.parse(json['rental_price'].toString()),
      amountPaid: double.parse(json['amount_paid'].toString()),
    );
  }
}
