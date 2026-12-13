import 'package:flutter/material.dart';

import '../services/api_service.dart';

class FinancialScreen extends StatefulWidget {
  const FinancialScreen({super.key});

  @override
  State<FinancialScreen> createState() => _FinancialScreenState();
}

class _FinancialScreenState extends State<FinancialScreen> {
  static const double openingBalance = 25000;

  bool isLoading = true;
  String? errorMessage;

  double totalRentalIncome = 0;
  double outstandingPayments = 0;
  double totalExpenses = 0;

  double get netCash => openingBalance + totalRentalIncome - totalExpenses;

  @override
  void initState() {
    super.initState();
    loadFinancialData();
  }

  Future<void> loadFinancialData() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final data = await ApiService.getFinancialSummary();

      if (!mounted) return;

      setState(() {
        totalRentalIncome = (num.tryParse(data['rentalIncome'].toString()) ?? 0)
            .toDouble();

        outstandingPayments =
            (num.tryParse(data['outstandingPayments'].toString()) ?? 0)
                .toDouble();

        totalExpenses = (num.tryParse(data['totalExpenses'].toString()) ?? 0)
            .toDouble();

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101114),
      appBar: AppBar(
        title: const Text(
          'Financial Overview',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: loadFinancialData,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFC8A45D)),
            )
          : errorMessage != null
          ? Center(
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
                      'Failed to load financial data',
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
                      onPressed: loadFinancialData,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: loadFinancialData,
              color: const Color(0xFFC8A45D),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'COMPANY FINANCES',
                      style: TextStyle(
                        color: Color(0xFFC8A45D),
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Financial Overview',
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 25),

                    financialCard(
                      'Opening Balance',
                      openingBalance,
                      Icons.account_balance_outlined,
                    ),
                    const SizedBox(height: 12),

                    financialCard(
                      'Total Rental Income',
                      totalRentalIncome,
                      Icons.payments_outlined,
                    ),
                    const SizedBox(height: 12),

                    financialCard(
                      'Outstanding Payments',
                      outstandingPayments,
                      Icons.pending_actions,
                    ),
                    const SizedBox(height: 12),

                    financialCard(
                      'Total Expenses',
                      totalExpenses,
                      Icons.money_off_csred_outlined,
                    ),
                    const SizedBox(height: 12),

                    financialCard(
                      'Current Cash Balance',
                      netCash,
                      Icons.account_balance_wallet_outlined,
                      highlight: true,
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Balance Calculation',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 10),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1C1E23),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Text(
                        'Opening Balance + Rental Income - Expenses\n\n'
                        'Outstanding payments are not included in the '
                        'cash balance until they are actually collected.',
                        style: TextStyle(color: Colors.grey, height: 1.6),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget financialCard(
    String title,
    double amount,
    IconData icon, {
    bool highlight = false,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1E23),
        borderRadius: BorderRadius.circular(15),
        border: highlight
            ? Border.all(color: const Color(0xFFC8A45D), width: 0.7)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFFC8A45D), size: 28),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 7),
          Text(
            '${amount.toStringAsFixed(0)} PKR',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: highlight ? const Color(0xFFC8A45D) : Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
