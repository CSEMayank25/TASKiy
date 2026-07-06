import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:fl_chart/fl_chart.dart';
import 'theme.dart';

class ReportScreen extends StatelessWidget {
  const ReportScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final User? user = FirebaseAuth.instance.currentUser;
    final DatabaseReference taskRef = FirebaseDatabase.instance.ref().child('users/${user?.uid}/tasks');

    return Scaffold(
      backgroundColor: FlatColors.background,
      appBar: AppBar(
        title: const Text('Progress Insights'),
        backgroundColor: FlatColors.primary,
        elevation: 0,
      ),
      body: StreamBuilder(
        stream: taskRef.onValue,
        builder: (context, AsyncSnapshot<DatabaseEvent> snapshot) {
          if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
            return const Center(child: Text('No data found to generate report.'));
          }

          Map<dynamic, dynamic> tasks = snapshot.data!.snapshot.value as Map<dynamic, dynamic>;
          int completed = 0;
          int pending = 0;

          tasks.forEach((key, value) {
            if (value['isDone'] == true) {
              completed++;
            } else {
              pending++;
            }
          });

          double completionRate = (completed + pending) > 0 ? (completed / (completed + pending)) * 100 : 0;

          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  color: FlatColors.surface,
                  child: Column(
                    children: [
                      const Text('COMPLETION RATE', style: TextStyle(letterSpacing: 1.5, color: Colors.grey, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text('${completionRate.toStringAsFixed(0)}%', style:  TextStyle(fontSize: 48, fontWeight: FontWeight.w900, color: FlatColors.primary)),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    color: FlatColors.surface,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 0,
                        centerSpaceRadius: 60,
                        sections: [
                          PieChartSectionData(
                            color: FlatColors.priorityLow,
                            value: completed.toDouble(),
                            title: 'Done ($completed)',
                            radius: 50,
                            titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                          PieChartSectionData(
                            color: FlatColors.priorityHigh,
                            value: pending.toDouble(),
                            title: 'Pending ($pending)',
                            radius: 50,
                            titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}