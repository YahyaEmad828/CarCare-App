import 'package:flutter/material.dart';

import '../models/car_model.dart';
import '../services/api_service.dart';
import 'add_car_screen.dart';

class GarageScreen extends StatefulWidget {
  const GarageScreen({super.key});

  @override
  State<GarageScreen> createState() => _GarageScreenState();
}

class _GarageScreenState extends State<GarageScreen> {
  List<CarModel> cars = [];

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadCars();
  }

  Future<void> loadCars() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final loadedCars = await ApiService.getCars();

      if (!mounted) return;

      setState(() {
        cars = loadedCars;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        errorMessage = error.toString().replaceFirst('Exception: ', '');
        isLoading = false;
      });
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> openAddCarScreen() async {
    final newCar = await Navigator.push<CarModel>(
      context,
      MaterialPageRoute(builder: (context) => const AddCarScreen()),
    );

    if (newCar == null || !mounted) return;

    try {
      await ApiService.addCar(newCar);

      if (!mounted) return;

      await loadCars();
      if (!mounted) return;

      showMessage('Vehicle added successfully!');
    } catch (error) {
      if (!mounted) return;

      showMessage(error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> editCar(int index) async {
    final updatedCar = await Navigator.push<CarModel>(
      context,
      MaterialPageRoute(builder: (context) => AddCarScreen(car: cars[index])),
    );

    if (updatedCar == null || !mounted) return;

    try {
      await ApiService.updateCar(updatedCar);

      if (!mounted) return;

      await loadCars();
      if (!mounted) return;

      showMessage('Vehicle updated successfully!');
    } catch (error) {
      if (!mounted) return;

      showMessage(error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> deleteCar(int index) async {
    final car = cars[index];

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1C1E23),
          title: const Text(
            'Delete Vehicle?',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'Are you sure you want to delete this vehicle?',
            style: TextStyle(color: Colors.grey),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    if (confirm != true || !mounted) return;

    if (car.id == null) {
      showMessage('Cannot delete vehicle: ID is missing.');
      return;
    }

    try {
      await ApiService.deleteCar(car.id!);

      if (!mounted) return;

      await loadCars();
      if (!mounted) return;

      showMessage('Vehicle deleted successfully!');
    } catch (error) {
      if (!mounted) return;

      showMessage(error.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101114),
      appBar: AppBar(
        backgroundColor: const Color(0xFF101114),
        foregroundColor: Colors.white,
        title: const Text('My Garage'),
        actions: [
          IconButton(
            onPressed: loadCars,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'My Vehicles',
              style: TextStyle(
                color: Color(0xFFC8A45D),
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFC8A45D),
                      ),
                    )
                  : errorMessage != null
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.redAccent),
                          ),
                          const SizedBox(height: 15),
                          ElevatedButton(
                            onPressed: loadCars,
                            child: const Text('Try Again'),
                          ),
                        ],
                      ),
                    )
                  : cars.isEmpty
                  ? const Center(
                      child: Text(
                        'No vehicles added yet',
                        style: TextStyle(color: Colors.white),
                      ),
                    )
                  : ListView.builder(
                      itemCount: cars.length,
                      itemBuilder: (context, index) {
                        final car = cars[index];
                        return vehicleCard(car, index);
                      },
                    ),
            ),
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: isLoading ? null : openAddCarScreen,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC8A45D),
                  foregroundColor: Colors.black,
                ),
                child: const Text(
                  '+ Add New Vehicle',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget vehicleCard(CarModel car, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1E23),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${car.brand} ${car.model}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => editCar(index),
                icon: const Icon(Icons.edit, color: Color(0xFFC8A45D)),
                tooltip: 'Edit Vehicle',
              ),
              IconButton(
                onPressed: () => deleteCar(index),
                icon: const Icon(Icons.delete, color: Colors.redAccent),
                tooltip: 'Delete Vehicle',
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text('Year: ${car.year}', style: const TextStyle(color: Colors.grey)),
          Text(
            'Fuel: ${car.fuelType}',
            style: const TextStyle(color: Colors.grey),
          ),
          Text(
            'Transmission: ${car.transmission}',
            style: const TextStyle(color: Colors.grey),
          ),
          Text(
            'Plate: ${car.plateNumber}',
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text('Status: ', style: TextStyle(color: Colors.grey)),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: car.status == 'Available'
                      ? Colors.green.withOpacity(0.15)
                      : car.status == 'Rented'
                      ? Colors.orange.withOpacity(0.15)
                      : Colors.red.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  car.status,
                  style: TextStyle(
                    color: car.status == 'Available'
                        ? Colors.green
                        : car.status == 'Rented'
                        ? Colors.orange
                        : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
