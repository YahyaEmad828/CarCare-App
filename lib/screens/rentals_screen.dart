import 'package:flutter/material.dart';

import '../models/rental_model.dart';
import '../services/api_service.dart';
import 'add_rental_screen.dart';

class RentalsScreen extends StatefulWidget {
  const RentalsScreen({super.key});

  @override
  State<RentalsScreen> createState() => _RentalsScreenState();
}

class _RentalsScreenState extends State<RentalsScreen> {
  List<RentalModel> rentals = [];

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadRentals();
  }

  Future<void> loadRentals() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final data = await ApiService.getRentals();

      if (!mounted) return;

      setState(() {
        rentals = data;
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

  Future<void> addNewRental() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const AddRentalScreen()),
    );

    if (result == true) {
      loadRentals();
    }
  }

  Future<void> returnCar(RentalModel rental) async {
    final remaining = rental.remainingAmount;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1C1E23),
          title: Text(
            remaining > 0 ? 'Collect Remaining Payment' : 'Return Car',
            style: const TextStyle(color: Color(0xFFC8A45D)),
          ),
          content: Text(
            remaining > 0
                ? 'The customer must pay the remaining '
                      '${remaining.toStringAsFixed(0)} PKR before returning the car.\n\n'
                      'Confirm that you have received the payment.'
                : 'The rental is fully paid. Do you want to return the car?',
            style: const TextStyle(color: Colors.white),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC8A45D),
                foregroundColor: Colors.black,
              ),
              child: Text(
                remaining > 0 ? 'Payment Received & Return' : 'Return Car',
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await ApiService.returnRental(rental.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            remaining > 0
                ? 'Payment collected and car returned successfully!'
                : 'Car returned successfully!',
          ),
          backgroundColor: Colors.green,
        ),
      );

      await loadRentals();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to return car: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101114),
      appBar: AppBar(
        backgroundColor: const Color(0xFF101114),
        foregroundColor: Colors.white,
        title: const Text('Rental Management'),
        actions: [
          IconButton(
            onPressed: loadRentals,
            icon: const Icon(Icons.refresh, color: Color(0xFFC8A45D)),
            tooltip: 'Refresh',
          ),
          IconButton(
            onPressed: addNewRental,
            icon: const Icon(Icons.add, color: Color(0xFFC8A45D)),
            tooltip: 'New Rental',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Rental Records',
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
                            style: const TextStyle(color: Colors.red),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 15),
                          ElevatedButton(
                            onPressed: loadRentals,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    )
                  : rentals.isEmpty
                  ? const Center(
                      child: Text(
                        'No rental records yet',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: loadRentals,
                      color: const Color(0xFFC8A45D),
                      child: ListView.builder(
                        itemCount: rentals.length,
                        itemBuilder: (context, index) {
                          final rental = rentals[index];

                          return Card(
                            color: const Color(0xFF1C1E23),
                            margin: const EdgeInsets.only(bottom: 15),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(15),
                              title: Text(
                                '${rental.car.brand} ${rental.car.model}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  'Customer: ${rental.customer.fullName}\n'
                                  'Phone: ${rental.customer.phoneNumber}\n'
                                  'Pickup: ${rental.pickupDate.day}/${rental.pickupDate.month}/${rental.pickupDate.year}\n'
                                  'Expected Return: ${rental.expectedReturnDate.day}/${rental.expectedReturnDate.month}/${rental.expectedReturnDate.year}\n'
                                  'Price: ${rental.rentalPrice.toStringAsFixed(0)} PKR\n'
                                  'Paid: ${rental.amountPaid.toStringAsFixed(0)} PKR\n'
                                  'Remaining: ${rental.remainingAmount.toStringAsFixed(0)} PKR',
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    height: 1.6,
                                  ),
                                ),
                              ),
                              trailing: rental.isReturned
                                  ? const Text(
                                      'Returned',
                                      style: TextStyle(
                                        color: Colors.green,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    )
                                  : ElevatedButton(
                                      onPressed: () => returnCar(rental),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(
                                          0xFFC8A45D,
                                        ),
                                        foregroundColor: Colors.black,
                                      ),
                                      child: const Text('Return Car'),
                                    ),
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
