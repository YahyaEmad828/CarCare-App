import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/car_model.dart';
import '../models/customer_model.dart';
import '../models/rental_model.dart';
import '../models/expense_model.dart';
import '../models/maintenance_model.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:3000';

  static String? token;

  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  static Map<String, dynamic> _decodeResponse(http.Response response) {
    final data = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(data['message'] ?? 'Request failed');
    }

    if (data['success'] != true) {
      throw Exception(data['message'] ?? 'Something went wrong');
    }

    return data;
  }

  static String _formatDate(DateTime date) {
    final year = date.year.toString();
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  // =========================
  // Login
  // =========================

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    final data = _decodeResponse(response);
    token = data['token']?.toString();

    return data;
  }

  // =========================
  // Cars
  // =========================

  static Future<List<CarModel>> getCars() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/cars'),
      headers: _headers,
    );

    final data = _decodeResponse(response);
    final List<dynamic> carsData = data['data'];

    return carsData.map((car) => CarModel.fromJson(car)).toList();
  }

  static Future<void> addCar(CarModel car) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/cars'),
      headers: _headers,
      body: jsonEncode(car.toJson()),
    );

    _decodeResponse(response);
  }

  static Future<void> updateCar(CarModel car) async {
    if (car.id == null) {
      throw Exception('Car ID is missing');
    }

    final response = await http.put(
      Uri.parse('$baseUrl/api/cars/${car.id}'),
      headers: _headers,
      body: jsonEncode(car.toJson()),
    );

    _decodeResponse(response);
  }

  static Future<void> deleteCar(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/api/cars/$id'),
      headers: _headers,
    );

    _decodeResponse(response);
  }

  // =========================
  // Customers
  // =========================

  static Future<List<CustomerModel>> getCustomers() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/customers'),
      headers: _headers,
    );

    final data = _decodeResponse(response);
    final List<dynamic> customersData = data['data'];

    return customersData
        .map((customer) => CustomerModel.fromJson(customer))
        .toList();
  }

  static Future<void> addCustomer(CustomerModel customer) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/customers'),
      headers: _headers,
      body: jsonEncode(customer.toJson()),
    );

    _decodeResponse(response);
  }

  // =========================
  // Rentals
  // =========================

  static Future<List<RentalModel>> getRentals() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/rentals'),
      headers: _headers,
    );

    final data = _decodeResponse(response);
    final List<dynamic> rentalsData = data['data'];

    return rentalsData.map((rental) => RentalModel.fromJson(rental)).toList();
  }

  static Future<void> addRental(RentalModel rental) async {
    if (rental.car.id == null) {
      throw Exception('Car ID is missing');
    }

    final response = await http.post(
      Uri.parse('$baseUrl/api/rentals'),
      headers: _headers,
      body: jsonEncode({
        'car_id': rental.car.id,
        'customer_id': rental.customer.id,
        'pickup_date': _formatDate(rental.pickupDate),
        'expected_return_date': _formatDate(rental.expectedReturnDate),
        'rental_price': rental.rentalPrice,
        'amount_paid': rental.amountPaid,
      }),
    );

    _decodeResponse(response);
  }

  static Future<void> returnRental(int id) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/rentals/$id/return'),
      headers: _headers,
    );

    _decodeResponse(response);
  }

  // =========================
  // Expenses
  // =========================

  static Future<List<ExpenseModel>> getExpenses() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/expenses'),
      headers: _headers,
    );

    final data = _decodeResponse(response);
    final List<dynamic> expensesData = data['data'];

    return expensesData
        .map((expense) => ExpenseModel.fromJson(expense))
        .toList();
  }

  static Future<void> addExpense(ExpenseModel expense) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/expenses'),
      headers: _headers,
      body: jsonEncode(expense.toJson()),
    );

    _decodeResponse(response);
  }

  static Future<void> updateExpense(ExpenseModel expense) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/expenses/${expense.id}'),
      headers: _headers,
      body: jsonEncode(expense.toJson()),
    );

    _decodeResponse(response);
  }

  static Future<void> deleteExpense(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/api/expenses/$id'),
      headers: _headers,
    );

    _decodeResponse(response);
  }

  // =========================
  // Maintenance
  // =========================

  static Future<List<MaintenanceModel>> getMaintenance() async {
    // Get cars
    final cars = await getCars();

    // Get maintenance records
    final response = await http.get(
      Uri.parse('$baseUrl/api/maintenance'),
      headers: _headers,
    );

    final data = _decodeResponse(response);
    final records = List<dynamic>.from(data['data']);

    // Map cars by ID
    final carsById = <int, CarModel>{};

    for (final car in cars) {
      if (car.id != null) {
        carsById[car.id!] = car;
      }
    }

    // Convert records to MaintenanceModel
    final maintenanceRecords = <MaintenanceModel>[];

    for (final item in records) {
      final json = item as Map<String, dynamic>;
      final carId = int.parse(json['car_id'].toString());
      final car = carsById[carId];

      if (car != null) {
        maintenanceRecords.add(MaintenanceModel.fromJson(json, car));
      }
    }

    return maintenanceRecords;
  }

  // Add maintenance
  static Future<void> addMaintenance({
    required int carId,
    required String issue,
    required String description,
    required DateTime maintenanceDate,
    required double cost,
    String status = 'Pending',
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/maintenance'),
      headers: _headers,
      body: jsonEncode({
        'car_id': carId,
        'issue': issue,
        'description': description,
        'maintenance_date': _formatDate(maintenanceDate),
        'status': status,
        'cost': cost,
      }),
    );

    _decodeResponse(response);
  }

  // Update maintenance
  static Future<void> updateMaintenance(MaintenanceModel record) async {
    if (record.id == null) {
      throw Exception('Maintenance ID is missing');
    }

    final response = await http.put(
      Uri.parse('$baseUrl/api/maintenance/${record.id}'),
      headers: _headers,
      body: jsonEncode(record.toJson()),
    );

    _decodeResponse(response);
  }

  // Complete maintenance
  static Future<void> completeMaintenance(int id) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/maintenance/$id/complete'),
      headers: _headers,
    );

    _decodeResponse(response);
  }

  // Delete maintenance
  static Future<void> deleteMaintenance(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/api/maintenance/$id'),
      headers: _headers,
    );

    _decodeResponse(response);
  }

  // Financial Summary
  static Future<Map<String, dynamic>> getFinancialSummary() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/financial-summary'),
      headers: _headers,
    );

    final data = _decodeResponse(response);

    return Map<String, dynamic>.from(data['data']);
  }
}
