import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  Map<String, int> counts = {};
  bool loading = true;

  Future loadData() async {
    setState(() => loading = true);

    final snap = await FirebaseFirestore.instance.collection("alerts").get();
    final temp = <String, int>{};

    for (var d in snap.docs) {
      final type = d["type"] ?? "unknown";
      temp[type] = (temp[type] ?? 0) + 1;
    }

    setState(() {
      counts = temp;
      loading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  Widget build(BuildContext context) {
    final chartSections = counts.entries.map((e) {
      return PieChartSectionData(
        value: e.value.toDouble(),
        title: "${e.key}\n${e.value}",
        radius: 70,
        titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
      );
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text("Admin Dashboard")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : counts.isEmpty
              ? const Center(child: Text("No alerts available"))
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Expanded(
                        child: PieChart(
                          PieChartData(
                            sections: chartSections,
                            centerSpaceRadius: 40,
                            borderData: FlBorderData(show: false),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: loadData,
                        child: const Text("Refresh"),
                      )
                    ],
                  ),
                ),
    );
  }
}
