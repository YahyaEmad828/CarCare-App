import 'package:flutter/material.dart';

import '../models/car_model.dart';

class AddCarScreen extends StatefulWidget {
  final CarModel? car;

  const AddCarScreen({super.key, this.car});

  @override
  State<AddCarScreen> createState() => _AddCarScreenState();
}

class _AddCarScreenState extends State<AddCarScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController brandController;
  late TextEditingController modelController;
  late TextEditingController yearController;
  late TextEditingController plateController;

  String fuelType = 'Petrol';
  String transmission = 'Automatic';

  @override
  void initState() {
    super.initState();

    brandController = TextEditingController(text: widget.car?.brand ?? '');
    modelController = TextEditingController(text: widget.car?.model ?? '');
    yearController = TextEditingController(
      text: widget.car?.year.toString() ?? '',
    );
    plateController = TextEditingController(
      text: widget.car?.plateNumber ?? '',
    );

    fuelType = widget.car?.fuelType ?? 'Petrol';
    transmission = widget.car?.transmission ?? 'Automatic';
  }

  @override
  void dispose() {
    brandController.dispose();
    modelController.dispose();
    yearController.dispose();
    plateController.dispose();
    super.dispose();
  }

  void saveVehicle() {
    if (!_formKey.currentState!.validate()) return;

    final updatedCar = CarModel(
      id: widget.car?.id,
      brand: brandController.text.trim(),
      model: modelController.text.trim(),
      year: int.parse(yearController.text),
      fuelType: fuelType,
      transmission: transmission,
      plateNumber: plateController.text.trim(),
      status: widget.car?.status ?? 'Available',
    );

    Navigator.pop(context, updatedCar);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.car != null;

    return Scaffold(
      backgroundColor: const Color(0xFF101114),
      appBar: AppBar(
        backgroundColor: const Color(0xFF101114),
        foregroundColor: Colors.white,
        title: Text(isEditing ? 'Edit Vehicle' : 'Add New Vehicle'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Vehicle Information',
                style: TextStyle(
                  color: Color(0xFFC8A45D),
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              buildField('Brand', brandController),
              buildField('Model', modelController),
              buildField('Year', yearController, isNumber: true),
              buildField('Plate Number', plateController),
              const SizedBox(height: 15),
              buildDropdown(
                'Fuel Type',
                fuelType,
                ['Petrol', 'Diesel', 'Hybrid', 'Electric'],
                (value) {
                  if (value != null) {
                    setState(() => fuelType = value);
                  }
                },
              ),
              const SizedBox(height: 15),
              buildDropdown(
                'Transmission',
                transmission,
                ['Automatic', 'Manual'],
                (value) {
                  if (value != null) {
                    setState(() => transmission = value);
                  }
                },
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: saveVehicle,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFC8A45D),
                    foregroundColor: Colors.black,
                  ),
                  child: Text(
                    isEditing ? 'Save Changes' : 'Add Vehicle',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildField(
    String label,
    TextEditingController controller, {
    bool isNumber = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey),
          filled: true,
          fillColor: const Color(0xFF1C1E23),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter $label';
          }

          if (isNumber && int.tryParse(value) == null) {
            return 'Please enter a valid year';
          }

          return null;
        },
      ),
    );
  }

  Widget buildDropdown(
    String label,
    String currentValue,
    List<String> items,
    Function(String?) onChanged,
  ) {
    return DropdownButtonFormField<String>(
      initialValue: currentValue,
      dropdownColor: const Color(0xFF1C1E23),
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.grey),
        filled: true,
        fillColor: const Color(0xFF1C1E23),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      items: items.map((item) {
        return DropdownMenuItem(value: item, child: Text(item));
      }).toList(),
      onChanged: onChanged,
    );
  }
}
