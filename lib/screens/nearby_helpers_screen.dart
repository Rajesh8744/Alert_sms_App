import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NearbyHelpersScreen extends StatefulWidget {
  const NearbyHelpersScreen({super.key});
  @override
  State<NearbyHelpersScreen> createState() => _NearbyHelpersScreenState();
}

class _NearbyHelpersScreenState extends State<NearbyHelpersScreen> {
  double? lat, lng;
  List<Map<String, dynamic>> helpers = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future _init() async {
    await Geolocator.requestPermission();
    final p = await Geolocator.getCurrentPosition();
    lat = p.latitude;
    lng = p.longitude;
    await _queryHelpers();
    setState(() => loading = false);
  }

  Future _queryHelpers() async {
    if (lat == null || lng == null) return;
    final snap = await FirebaseFirestore.instance.collection('users').where('isHelper', isEqualTo: true).get();
    final list = <Map<String, dynamic>>[];
    for (var d in snap.docs) {
      final data = d.data();
      final loc = data['location'] ?? {'lat': 0.0, 'lng': 0.0};
      final distKm = Geolocator.distanceBetween(lat!, lng!, loc['lat'] + 0.0, loc['lng'] + 0.0) / 1000.0;
      list.add({
        'id': d.id,
        'name': data['name'] ?? 'Helper',
        'tags': (data['helperTags'] ?? []).cast<String>(),
        'distance': distKm,
        'phone': data['phone'] ?? '',
      });
    }
    list.sort((a, b) => a['distance'].compareTo(b['distance']));
    setState(() => helpers = list);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      appBar: AppBar(title: const Text("Nearby Helpers")),
      body: helpers.isEmpty
          ? const Center(child: Text("No helpers found nearby"))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: helpers.length,
              itemBuilder: (context, i) {
                final h = helpers[i];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    title: Text(h['name']),
                    subtitle: Text("${h['tags'].join(", ")} • ${h['distance'].toStringAsFixed(2)} km"),
                    trailing: TextButton(
                      onPressed: () {
                        // optionally: call or message helper (requires permission)
                      },
                      child: const Text("Contact"),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
