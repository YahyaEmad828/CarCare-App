import 'package:flutter/material.dart';

import '../models/car_model.dart';
import '../models/customer_model.dart';
import '../models/rental_model.dart';
import '../services/api_service.dart';

class AddRentalScreen extends StatefulWidget {
  const AddRentalScreen({super.key});

  @override
  State<AddRentalScreen> createState() => _AddRentalScreenState();
}

class _AddRentalScreenState extends State<AddRentalScreen> {
  DateTime pickupDate = DateTime.now();
  DateTime returnDate = DateTime.now().add(const Duration(days: 1));

  final priceController = TextEditingController();
  final paidController = TextEditingController();

  CarModel? selectedCar;
  CustomerModel? selectedCustomer;

  List<CarModel> cars = [];
  List<CustomerModel> customers = [];

  bool isLoading = true;
  bool isSaving = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  void dispose() {
    priceController.dispose();
    paidController.dispose();
    super.dispose();
  }

  Future<void> loadData() async {
    try {
      final results = await Future.wait([
        ApiService.getCars(),
        ApiService.getCustomers(),
      ]);

      if (!mounted) return;

      setState(() {
        cars = (results[0] as List<CarModel>)
            .where((car) => car.status == 'Available')
            .toList();

        customers = results[1] as List<CustomerModel>;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> selectDate(bool isPickup) async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: isPickup ? pickupDate : returnDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (selectedDate != null) {
      setState(() {
        if (isPickup) {
          pickupDate = selectedDate;

          if (!returnDate.isAfter(pickupDate)) {
            returnDate = pickupDate.add(const Duration(days: 1));
          }
        } else {
          returnDate = selectedDate;
        }
      });
    }
  }

  Future<void> saveRental() async {
    if (selectedCar == null || selectedCustomer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a car and customer')),
      );
      return;
    }

    final price = double.tryParse(priceController.text);
    final paid = double.tryParse(paidController.text);

    if (price == null || paid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid amounts')),
      );
      return;
    }

    if (price <= 0 || paid < 0 || paid > price) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please check the entered amounts')),
      );
      return;
    }

    if (!returnDate.isAfter(pickupDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Return date must be after pickup date')),
      );
      return;
    }

    final rental = RentalModel(
      id: 0,
      car: selectedCar!,
      customer: selectedCustomer!,
      pickupDate: pickupDate,
      expectedReturnDate: returnDate,
      rentalPrice: price,
      amountPaid: paid,
    );

    setState(() => isSaving = true);

    try {
      await ApiService.addRental(rental);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Rental added successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to add rental: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101114),
      appBar: AppBar(
        backgroundColor: const Color(0xFF101114),
        foregroundColor: Colors.white,
        title: const Text('New Rental'),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFC8A45D)),
            )
          : errorMessage != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    errorMessage!,
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 15),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        isLoading = true;
                        errorMessage = null;
                      });
                      loadData();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(20),
              child: ListView(
                children: [
                  const Text(
                    'Rental Details',
                    style: TextStyle(
                      color: Color(0xFFC8A45D),
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 25),

                  DropdownButtonFormField<CarModel>(
                    initialValue: selectedCar,
                    dropdownColor: const Color(0xFF1C1E23),
                    style: const TextStyle(color: Colors.white),
                    decoration: fieldDecoration('Select Vehicle'),
                    items: cars.map((car) {
                      return DropdownMenuItem<CarModel>(
                        value: car,
                        child: Text(
                          '${car.brand} ${car.model} - ${car.plateNumber}',
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => selectedCar = value);
                    },
                  ),

                  const SizedBox(height: 20),

                  dateField('Pickup Date', pickupDate, () => selectDate(true)),

                  const SizedBox(height: 20),

                  DropdownButtonFormField<CustomerModel>(
                    initialValue: selectedCustomer,
                    dropdownColor: const Color(0xFF1C1E23),
                    style: const TextStyle(color: Colors.white),
                    decoration: fieldDecoration('Select Customer'),
                    items: customers.map((customer) {
                      return DropdownMenuItem<CustomerModel>(
                        value: customer,
                        child: Text(customer.fullName),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => selectedCustomer = value);
                    },
                  ),

                  const SizedBox(height: 20),

                  dateField(
                    'Expected Return Date',
                    returnDate,
                    () => selectDate(false),
                  ),

                  const SizedBox(height: 25),

                  inputField('Rental Price (PKR)', priceController),

                  const SizedBox(height: 20),

                  inputField('Amount Paid (PKR)', paidController),

                  const SizedBox(height: 30),

                  ElevatedButton(
                    onPressed: isSaving ? null : saveRental,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFC8A45D),
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.all(16),
                    ),
                    child: isSaving
                        ? const CircularProgressIndicator(color: Colors.black)
                        : const Text(
                            'Save Rental',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                  ),
                ],
              ),
            ),
    );
  }

  InputDecoration fieldDecoration(String title) {
    return InputDecoration(
      labelText: title,
      labelStyle: const TextStyle(color: Colors.grey),
      filled: true,
      fillColor: const Color(0xFF1C1E23),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  Widget dateField(String title, DateTime date, VoidCallback onTap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1C1E23),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${date.day}/${date.month}/${date.year}',
                  style: const TextStyle(color: Colors.white),
                ),
                const Icon(Icons.calendar_month, color: Color(0xFFC8A45D)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget inputField(String title, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(color: Colors.white),
          decoration: fieldDecoration(title),
        ),
      ],
    );
  }
}
