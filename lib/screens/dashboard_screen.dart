import 'package:flutter/material.dart';

import '../models/car_model.dart';
import '../models/customer_model.dart';
import '../models/expense_model.dart';
import '../services/api_service.dart';

import 'expenses_screen.dart';
import 'garage_screen.dart';
import 'customers_screen.dart';
import 'rentals_screen.dart';
import 'maintenance_screen.dart';
import 'financial_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int selectedIndex = 0;
  int financialRefreshKey = 0;

  bool isLoading = true;
  String? errorMessage;

  List<CarModel> cars = [];
  List<CustomerModel> customers = [];
  List<ExpenseModel> expenses = [];

  int get availableCars =>
      cars.where((car) => car.status == 'Available').length;

  int get rentedCars => cars.where((car) => car.status == 'Rented').length;

  int get maintenanceCars =>
      cars.where((car) => car.status == 'Maintenance').length;

  double get totalExpenses =>
      expenses.fold(0.0, (sum, expense) => sum + expense.amount);

  @override
  void initState() {
    super.initState();
    loadDashboardData();
  }

  Future<void> loadDashboardData() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final results = await Future.wait([
        ApiService.getCars(),
        ApiService.getCustomers(),
        ApiService.getExpenses(),
      ]);

      if (!mounted) return;

      setState(() {
        cars = results[0] as List<CarModel>;
        customers = results[1] as List<CustomerModel>;
        expenses = results[2] as List<ExpenseModel>;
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

  Future<void> openScreen(Widget screen) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );

    if (mounted) {
      await loadDashboardData();
    }
  }

  final List<String> pageTitles = ['CARCARE', 'MY GARAGE', 'FINANCIAL'];

  @override
  Widget build(BuildContext context) {
    final pages = [
      buildDashboardContent(),
      GarageScreen(key: ValueKey(selectedIndex)),
      FinancialScreen(key: ValueKey(financialRefreshKey)),
    ];

    return Scaffold(
      appBar: selectedIndex == 0
          ? AppBar(
              title: Text(
                pageTitles[selectedIndex],
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 3,
                ),
              ),
              actions: [
                IconButton(
                  onPressed: loadDashboardData,
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Refresh',
                ),
                const Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: Icon(Icons.notifications_none),
                ),
              ],
            )
          : null,
      body: IndexedStack(index: selectedIndex, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (index) {
          setState(() {
            selectedIndex = index;

            if (index == 2) {
              financialRefreshKey++;
            }
          });

          if (index == 0) {
            loadDashboardData();
          }
        },
        backgroundColor: const Color(0xFF1C1E23),
        selectedItemColor: const Color(0xFFC8A45D),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.directions_car_outlined),
            activeIcon: Icon(Icons.directions_car),
            label: 'My Garage',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet_outlined),
            activeIcon: Icon(Icons.account_balance_wallet),
            label: 'Financial',
          ),
        ],
      ),
    );
  }

  Widget buildDashboardContent() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFC8A45D)),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.redAccent,
                size: 45,
              ),
              const SizedBox(height: 12),
              const Text(
                'Failed to load dashboard data',
                style: TextStyle(color: Colors.white, fontSize: 17),
              ),
              const SizedBox(height: 8),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: loadDashboardData,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: loadDashboardData,
      color: const Color(0xFFC8A45D),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'WELCOME BACK',
              style: TextStyle(color: Color(0xFFC8A45D), letterSpacing: 2),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your Dashboard',
              style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 25),

            // Vehicle Statistics
            summaryCard(
              'Total Vehicles',
              '${cars.length}',
              Icons.directions_car,
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: summaryCard(
                    'Available',
                    '$availableCars',
                    Icons.check_circle_outline,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: summaryCard('Rented', '$rentedCars', Icons.car_rental),
                ),
              ],
            ),
            const SizedBox(height: 12),

            summaryCard(
              'Maintenance',
              '$maintenanceCars Vehicles',
              Icons.build_outlined,
              onTap: () => openScreen(const MaintenanceScreen()),
            ),

            const SizedBox(height: 25),

            // Management Sections
            Row(
              children: [
                Expanded(
                  child: summaryCard(
                    'Expenses',
                    '${totalExpenses.toStringAsFixed(0)} PKR',
                    Icons.account_balance_wallet_outlined,
                    onTap: () => openScreen(const ExpensesScreen()),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: summaryCard(
                    'Customers',
                    '${customers.length} Customers',
                    Icons.people_outline,
                    onTap: () => openScreen(const CustomersScreen()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            summaryCard(
              'Rentals',
              'Rental Management',
              Icons.car_rental,
              onTap: () => openScreen(const RentalsScreen()),
            ),

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }

  Widget summaryCard(
    String title,
    String value,
    IconData icon, {
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: const Color(0xFF1C1E23),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: const Color(0xFFC8A45D), size: 27),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 7),
            Text(
              value,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
