import 'package:flutter/material.dart';

import '../models/maintenance_model.dart';
import '../services/api_service.dart';
import 'add_maintenance_screen.dart';

class MaintenanceScreen extends StatefulWidget {
  const MaintenanceScreen({super.key});

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen> {
  List<MaintenanceModel> records = [];

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadMaintenance();
  }

  Future<void> loadMaintenance() async {
    try {
      final result = await ApiService.getMaintenance();

      if (!mounted) return;

      setState(() {
        records = result;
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

  Future<void> openAddScreen() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddMaintenanceScreen()),
    );

    if (result == true) {
      await loadMaintenance();
    }
  }

  Future<void> completeRecord(MaintenanceModel record) async {
    if (record.id == null) return;

    try {
      await ApiService.completeMaintenance(record.id!);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maintenance completed successfully'),
          backgroundColor: Colors.green,
        ),
      );

      await loadMaintenance();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to complete maintenance: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> deleteRecord(MaintenanceModel record) async {
    if (record.id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1C1E23),
        title: const Text(
          'Delete Maintenance',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Are you sure you want to delete this maintenance record and its linked expense?',
          style: TextStyle(color: Colors.white70),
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
      ),
    );

    if (confirmed != true) return;

    try {
      await ApiService.deleteMaintenance(record.id!);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maintenance deleted successfully'),
          backgroundColor: Colors.green,
        ),
      );

      await loadMaintenance();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete maintenance: $e'),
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
        title: const Text(
          'Maintenance',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: loadMaintenance,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(onPressed: openAddScreen, icon: const Icon(Icons.add)),
        ],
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
                        loadMaintenance();
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          : records.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.build_outlined,
                    size: 70,
                    color: Color(0xFFC8A45D),
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'No Maintenance Records',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'No maintenance records have been added yet.',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    onPressed: openAddScreen,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Maintenance'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFC8A45D),
                      foregroundColor: Colors.black,
                    ),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: loadMaintenance,
              color: const Color(0xFFC8A45D),
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: records.length,
                itemBuilder: (context, index) {
                  final record = records[index];
                  final completed = record.status == 'Completed';

                  return Card(
                    color: const Color(0xFF1C1E23),
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${record.car.brand} ${record.car.model}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () => deleteRecord(record),
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.redAccent,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Plate: ${record.car.plateNumber}',
                            style: const TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Reason: ${record.description}',
                            style: const TextStyle(color: Colors.white70),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Cost: ${record.cost.toStringAsFixed(2)} PKR',
                            style: const TextStyle(color: Colors.white70),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Date: ${record.date.day}/${record.date.month}/${record.date.year}',
                            style: const TextStyle(color: Colors.white70),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                completed ? 'Completed' : record.status,
                                style: TextStyle(
                                  color: completed
                                      ? Colors.green
                                      : Colors.orange,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (!completed)
                                ElevatedButton(
                                  onPressed: () => completeRecord(record),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFC8A45D),
                                    foregroundColor: Colors.black,
                                  ),
                                  child: const Text('Complete'),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
