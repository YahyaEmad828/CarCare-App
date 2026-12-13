import 'package:flutter/material.dart';

import '../models/customer_model.dart';
import '../services/api_service.dart';
import 'add_customer_screen.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  List<CustomerModel> customers = [];

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadCustomers();
  }

  Future<void> loadCustomers() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final loadedCustomers = await ApiService.getCustomers();

      if (!mounted) return;

      setState(() {
        customers = loadedCustomers;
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

  Future<void> openAddCustomerScreen() async {
    final newCustomer = await Navigator.push<CustomerModel>(
      context,
      MaterialPageRoute(builder: (context) => const AddCustomerScreen()),
    );

    if (newCustomer == null) return;

    try {
      await ApiService.addCustomer(newCustomer);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Customer added successfully')),
      );

      await loadCustomers();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to add customer: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101114),
      appBar: AppBar(
        backgroundColor: const Color(0xFF101114),
        foregroundColor: Colors.white,
        title: const Text('Customers'),
        actions: [
          IconButton(
            onPressed: loadCustomers,
            icon: const Icon(Icons.refresh, color: Color(0xFFC8A45D)),
            tooltip: 'Refresh',
          ),
          IconButton(
            onPressed: openAddCustomerScreen,
            icon: const Icon(Icons.person_add_alt_1, color: Color(0xFFC8A45D)),
            tooltip: 'Add Customer',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Our Customers',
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
                            onPressed: loadCustomers,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    )
                  : customers.isEmpty
                  ? const Center(
                      child: Text(
                        'No customers found',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      itemCount: customers.length,
                      itemBuilder: (context, index) {
                        final customer = customers[index];

                        return Card(
                          color: const Color(0xFF1C1E23),
                          margin: const EdgeInsets.only(bottom: 15),
                          child: ListTile(
                            leading: const CircleAvatar(
                              backgroundColor: Color(0xFFC8A45D),
                              child: Icon(Icons.person, color: Colors.black),
                            ),
                            title: Text(
                              customer.fullName,
                              style: const TextStyle(color: Colors.white),
                            ),
                            subtitle: Text(
                              'Phone: ${customer.phoneNumber}'
                              '\nEmail: ${customer.email.isEmpty ? "Not provided" : customer.email}'
                              '\nAddress: ${customer.address.isEmpty ? "Not provided" : customer.address}',
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
