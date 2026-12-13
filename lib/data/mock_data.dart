import '../models/car_model.dart';
import '../models/expense_model.dart';
import '../models/customer_model.dart';
import '../models/rental_model.dart';
import '../models/maintenance_model.dart';

class MockData {
  static List<CarModel> cars = [
    CarModel(
      brand: 'Mercedes-Benz',
      model: 'C-Class',
      year: 2022,
      fuelType: 'Petrol',
      transmission: 'Automatic',
      plateNumber: 'ABC-123',
    ),

    CarModel(
      brand: 'BMW',
      model: '320i',
      year: 2020,
      fuelType: 'Petrol',
      transmission: 'Automatic',
      plateNumber: 'XYZ-456',
    ),
  ];

  static List<ExpenseModel> expenses = [
    ExpenseModel(
      id: 1,
      carName: 'Mercedes-Benz C-Class',
      title: 'Full Tank Fuel',
      category: 'Fuel',
      amount: 5000,
      date: DateTime(2026, 11, 10),
      description: 'Full tank fuel',
    ),

    ExpenseModel(
      id: 2,
      carName: 'BMW 320i',
      title: 'Engine Oil Replacement',
      category: 'Maintenance',
      amount: 12000,
      date: DateTime(2026, 11, 12),
      description: 'Engine oil replacement',
    ),

    ExpenseModel(
      id: 3,
      carName: 'Mercedes-Benz C-Class',
      title: 'Car Insurance',
      category: 'Insurance',
      amount: 8000,
      date: DateTime(2026, 11, 15),
      description: 'Car insurance payment',
    ),
  ];

  static List<CustomerModel> customers = [
    CustomerModel(
      fullName: 'Ahmad Ali',
      phoneNumber: '03001234567',
      nationalId: '123456789',
    ),

    CustomerModel(
      fullName: 'Omar Khalid',
      phoneNumber: '03111234567',
      nationalId: '987654321',
    ),
  ];

  static List<RentalModel> rentals = [];
  static List<MaintenanceModel> maintenance = [];
}
