import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:scaas_app/views/info_card.dart';

class AlertDetailsScreen extends StatefulWidget {
  final String alertId;
  const AlertDetailsScreen({required this.alertId, Key? key}) : super(key: key);
  @override
  State<AlertDetailsScreen> createState() => _AlertDetailsScreenState();
}

class _AlertDetailsScreenState extends State<AlertDetailsScreen> {
  DocumentSnapshot? doc;
  bool loading = true;

  Future load() async {
    final d = await FirebaseFirestore.instance.collection('alerts').doc(widget.alertId).get();
    setState(()=> doc = d);
    loading = false;
  }

  Future verify() async {
    final ref = FirebaseFirestore.instance.collection('alerts').doc(widget.alertId);
    await ref.update({'verifiedCount': FieldValue.increment(1)});
    await load();
  }

  Future resolve() async {
    final ref = FirebaseFirestore.instance.collection('alerts').doc(widget.alertId);
    await ref.update({'status': 'resolved'});
    await load();
  }

  @override
  void initState(){ super.initState(); load(); }

  @override
  Widget build(BuildContext context) {
    if (loading || doc == null) return Scaffold(appBar: AppBar(), body: Center(child: CircularProgressIndicator()));
    final data = doc!.data() as Map<String, dynamic>;
    final ts = DateTime.fromMillisecondsSinceEpoch(data['timestamp'] ?? 0);
    return Scaffold(
      appBar: AppBar(title: Text(data['type']?.toString().toUpperCase() ?? 'Alert')),
      body: Padding(
        padding: EdgeInsets.all(14),
        child: Column(children: [
          if ((data['image'] ?? '') != '') Image.network(data['image'], height:200, fit:BoxFit.cover),
          SizedBox(height:12),
          InfoCard(title: data['title'] ?? 'No title', subtitle: data['description'] ?? ''),
          SizedBox(height:8),
          Row(children: [
            Expanded(child: InfoCard(title: 'Status', subtitle: data['status'] ?? 'active')),
            SizedBox(width:8),
            Expanded(child: InfoCard(title: 'Verified', subtitle: '${data['verifiedCount'] ?? 0}')),
          ]),
          SizedBox(height:12),
          Text("Reported at ${ts.toLocal()}"),
          Spacer(),
          Row(children: [
            Expanded(child: ElevatedButton(onPressed: verify, child: Text("Verify"))),
            SizedBox(width:12),
            Expanded(child: ElevatedButton(onPressed: resolve, child: Text("Resolve"), style: ElevatedButton.styleFrom(backgroundColor: Colors.grey))),
          ])
        ]),
      ),
    );
  }
}
