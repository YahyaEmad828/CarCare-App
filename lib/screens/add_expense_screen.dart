import 'package:flutter/material.dart';

import '../models/car_model.dart';
import '../models/expense_model.dart';
import '../services/api_service.dart';

class AddExpenseScreen extends StatefulWidget {
  final ExpenseModel? expense;

  const AddExpenseScreen({super.key, this.expense});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();

  final titleController = TextEditingController();
  final amountController = TextEditingController();
  final descriptionController = TextEditingController();

  List<CarModel> cars = [];

  int? selectedCarId;
  String? selectedCategory;

  DateTime selectedDate = DateTime.now();

  bool isLoading = true;
  bool isSaving = false;
  String? errorMessage;

  bool get isEditing => widget.expense != null;

  final List<String> categories = [
    'Fuel',
    'Insurance',
    'Cleaning',
    'Repairs',
    'Other',
  ];

  @override
  void initState() {
    super.initState();

    final expense = widget.expense;

    if (expense != null) {
      titleController.text = expense.title;
      amountController.text = expense.amount.toString();
      descriptionController.text = expense.description;
      selectedCarId = expense.carId;
      selectedCategory = expense.category;
      selectedDate = expense.date;
    }

    loadCars();
  }

  @override
  void dispose() {
    titleController.dispose();
    amountController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> loadCars() async {
    try {
      final result = await ApiService.getCars();

      if (!mounted) return;

      setState(() {
        cars = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  Future<void> pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (date != null && mounted) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  Future<void> saveExpense() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isSaving = true;
    });

    try {
      String carName = 'General Expense';

      if (selectedCarId != null) {
        final selectedCar = cars.firstWhere((car) => car.id == selectedCarId);
        carName = '${selectedCar.brand} ${selectedCar.model}';
      }

      final expense = ExpenseModel(
        id: widget.expense?.id ?? 0,
        carId: selectedCarId,
        carName: carName,
        title: titleController.text.trim(),
        category: selectedCategory!,
        amount: double.parse(amountController.text.trim()),
        date: selectedDate,
        description: descriptionController.text.trim(),
      );

      if (isEditing) {
        await ApiService.updateExpense(expense);
      } else {
        await ApiService.addExpense(expense);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Expense updated successfully'
                : 'Expense added successfully',
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to ${isEditing ? 'update' : 'add'} expense: $e',
          ),
          backgroundColor: Colors.red,
        ),
      );

      setState(() {
        isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101114),
      appBar: AppBar(
        backgroundColor: const Color(0xFF101114),
        foregroundColor: Colors.white,
        title: Text(isEditing ? 'Edit Expense' : 'Add Expense'),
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
                      style: const TextStyle(color: Colors.white),
                      textAlign: TextAlign.center,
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
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Expense Title',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: titleController,
                      style: const TextStyle(color: Colors.white),
                      decoration: inputDecoration('Enter expense title'),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter expense title';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Select Vehicle',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<int?>(
                      initialValue: selectedCarId,
                      dropdownColor: const Color(0xFF1C1E23),
                      style: const TextStyle(color: Colors.white),
                      decoration: inputDecoration('Choose vehicle'),
                      items: [
                        const DropdownMenuItem<int?>(
                          value: null,
                          child: Text('General / Company Expense'),
                        ),
                        ...cars.map((car) {
                          return DropdownMenuItem<int?>(
                            value: car.id,
                            child: Text('${car.brand} ${car.model}'),
                          );
                        }),
                      ],
                      onChanged: (value) {
                        setState(() {
                          selectedCarId = value;
                        });
                      },
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Expense Category',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: selectedCategory,
                      dropdownColor: const Color(0xFF1C1E23),
                      style: const TextStyle(color: Colors.white),
                      decoration: inputDecoration('Select category'),
                      items: categories.map((category) {
                        return DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        );
                      }).toList(),
                      validator: (value) =>
                          value == null ? 'Please select a category' : null,
                      onChanged: (value) {
                        setState(() {
                          selectedCategory = value;
                        });
                      },
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Amount (PKR)',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: const TextStyle(color: Colors.white),
                      decoration: inputDecoration('Enter amount'),
                      validator: (value) {
                        final amount = double.tryParse(value?.trim() ?? '');

                        if (amount == null || amount <= 0) {
                          return 'Enter a valid amount';
                        }

                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Expense Date',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    InkWell(
                      onTap: pickDate,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1C1E23),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade800),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_month,
                              color: Color(0xFFC8A45D),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Description (Optional)',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: descriptionController,
                      maxLines: 3,
                      style: const TextStyle(color: Colors.white),
                      decoration: inputDecoration('Enter details...'),
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: isSaving ? null : saveExpense,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFC8A45D),
                          foregroundColor: Colors.black,
                        ),
                        child: isSaving
                            ? const CircularProgressIndicator(
                                color: Colors.black,
                              )
                            : Text(
                                isEditing ? 'UPDATE EXPENSE' : 'SAVE EXPENSE',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.2,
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
}
