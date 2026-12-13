import 'package:flutter/material.dart';

import 'screens/login_screen.dart';

void main() {
  runApp(const CarCareApp());
}

class CarCareApp extends StatelessWidget {
  const CarCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CarCare',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF101114),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFC8A45D),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101114),

      appBar: AppBar(
        title: const Text(
          'CARCARE',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 3),
        ),
        actions: const [Icon(Icons.notifications_none), SizedBox(width: 20)],
      ),

      body: SingleChildScrollView(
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
              'Your Garage',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 25),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1C1E23),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFC8A45D), width: 0.5),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'MY VEHICLE',
                    style: TextStyle(
                      color: Color(0xFFC8A45D),
                      letterSpacing: 2,
                    ),
                  ),

                  const SizedBox(height: 15),

                  const Center(
                    child: Icon(
                      Icons.directions_car_filled_rounded,
                      size: 110,
                      color: Color(0xFFC8A45D),
                    ),
                  ),

                  const SizedBox(height: 15),

                  const Text(
                    'Mercedes-Benz C-Class',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 5),

                  const Text(
                    '2022  |  Petrol  |  Automatic',
                    style: TextStyle(color: Colors.grey),
                  ),

                  const SizedBox(height: 20),

                  const Divider(color: Colors.white12),

                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Vehicle Status'),
                      Text(
                        'Excellent',
                        style: TextStyle(
                          color: Color(0xFFC8A45D),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Overview',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 15),

            Row(
              children: [
                Expanded(
                  child: overviewCard(
                    'Total Expenses',
                    '25,000 PKR',
                    Icons.account_balance_wallet_outlined,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: overviewCard(
                    'Maintenance',
                    '3 Records',
                    Icons.build_outlined,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget overviewCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1E23),
        borderRadius: BorderRadius.circular(15),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFFC8A45D), size: 28),

          const SizedBox(height: 15),

          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),

          const SizedBox(height: 7),

          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
