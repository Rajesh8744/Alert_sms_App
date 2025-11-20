import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Alerts")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection("alerts").orderBy("timestamp", descending: true).snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (!snap.hasData || snap.data!.docs.isEmpty) return const Center(child: Text("No alerts yet"));
          final docs = snap.data!.docs;
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final d = docs[i].data() as Map<String, dynamic>;
              final ts = docs[i].get('timestamp');
              final tstr = ts is Timestamp ? ts.toDate().toLocal().toString().substring(0, 16) : "Now";
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  title: Text("${d['type'] ?? 'Alert'} • ${d['userName'] ?? 'User'}"),
                  subtitle: Text("${d['message'] ?? ''}\nLocation: ${d['lat']?.toStringAsFixed(4) ?? 'n/a'}, ${d['lng']?.toStringAsFixed(4) ?? 'n/a'}"),
                  trailing: Text(tstr),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
