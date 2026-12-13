import 'package:flutter/material.dart';

import '../models/car_model.dart';
import '../services/api_service.dart';

class AddMaintenanceScreen extends StatefulWidget {
  const AddMaintenanceScreen({super.key});

  @override
  State<AddMaintenanceScreen> createState() => _AddMaintenanceScreenState();
}

class _AddMaintenanceScreenState extends State<AddMaintenanceScreen> {
  CarModel? selectedCar;
  List<CarModel> cars = [];

  final descriptionController = TextEditingController();
  final costController = TextEditingController();

  DateTime selectedDate = DateTime.now();

  bool isLoading = true;
  bool isSaving = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadCars();
  }

  @override
  void dispose() {
    descriptionController.dispose();
    costController.dispose();
    super.dispose();
  }

  Future<void> loadCars() async {
    try {
      final result = await ApiService.getCars();

      if (!mounted) return;

      setState(() {
        cars = result.where((car) => car.status == 'Available').toList();
        isLoading = false;
        errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> pickDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (pickedDate != null && mounted) {
      setState(() {
        selectedDate = pickedDate;
      });
    }
  }

  Future<void> saveMaintenance() async {
    final description = descriptionController.text.trim();
    final costText = costController.text.trim();

    if (selectedCar == null || description.isEmpty || costText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields')),
      );
      return;
    }

    final cost = double.tryParse(costText);

    if (cost == null || cost <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid cost greater than zero')),
      );
      return;
    }

    if (selectedCar!.id == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Vehicle ID is missing')));
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      await ApiService.addMaintenance(
        carId: selectedCar!.id!,
        issue: description,
        description: description,
        maintenanceDate: selectedDate,
        cost: cost,
        status: 'Pending',
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to add maintenance: $e'),
          backgroundColor: Colors.red,
        ),
      );

      setState(() {
        isSaving = false;
      });
    }
  }

  InputDecoration inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.grey),
      filled: true,
      fillColor: const Color(0xFF1C1E23),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade800),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101114),
      appBar: AppBar(
        backgroundColor: const Color(0xFF101114),
        foregroundColor: Colors.white,
        title: const Text('Add Maintenance'),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFC8A45D)),
            )
          : errorMessage != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white),
                    ),
                    const SizedBox(height: 15),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          isLoading = true;
                          errorMessage = null;
                        });
                        loadCars();
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          : cars.isEmpty
          ? const Center(
              child: Text(
                'No available vehicles for maintenance.',
                style: TextStyle(color: Colors.white),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Select Vehicle',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<CarModel>(
                    initialValue: selectedCar,
                    dropdownColor: const Color(0xFF1C1E23),
                    style: const TextStyle(color: Colors.white),
                    decoration: inputDecoration('Choose a vehicle'),
                    items: cars.map((car) {
                      return DropdownMenuItem<CarModel>(
                        value: car,
                        child: Text(
                          '${car.brand} ${car.model} - ${car.plateNumber}',
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedCar = value;
                      });
                    },
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Maintenance Description',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: descriptionController,
                    style: const TextStyle(color: Colors.white),
                    decoration: inputDecoration(
                      'Example: Engine oil replacement',
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Maintenance Cost (PKR)',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: costController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: const TextStyle(color: Colors.white),
                    decoration: inputDecoration('Enter maintenance cost'),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Maintenance Date',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: pickDate,
                    icon: const Icon(
                      Icons.calendar_month,
                      color: Color(0xFFC8A45D),
                    ),
                    label: Text(
                      '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isSaving ? null : saveMaintenance,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFC8A45D),
                        foregroundColor: Colors.black,
                      ),
                      child: isSaving
                          ? const CircularProgressIndicator(color: Colors.black)
                          : const Text(
                              'SAVE MAINTENANCE',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
