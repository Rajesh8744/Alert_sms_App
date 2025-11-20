import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:scaas_app/screens/chat_screen.dart';
import 'package:scaas_app/screens/sms_helper.dart';
import 'package:scaas_app/screens/whatsapp_helper.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> sendSOS(BuildContext context, String type) async {
    try {
      // Permission
      await Geolocator.requestPermission();

      // Location
      final pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);

      final link = "https://maps.google.com/?q=${pos.latitude},${pos.longitude}";

      final message = "🚨 *$type Emergency!*\n"
          "📍 Location: $link\n"
          "Please respond immediately.";

      // WhatsApp
      WhatsAppHelper.send(message);

      // SMS
      SmsHelper.sendSms("8590318390", message);

      // Save in Firestore
      FirebaseFirestore.instance.collection("alerts").add({
        "type": type,
        "lat": pos.latitude,
        "lng": pos.longitude,
        "location": link,
        "timestamp": DateTime.now().millisecondsSinceEpoch,
      });
    } catch (e) {
      print("Error sending SOS: $e");
    }
  }

  Widget sosButton(
      String label, IconData icon, List<Color> colors, BuildContext context) {
    return GestureDetector(
      onTap: () => sendSOS(context, label),
      child: Container(
        height: 150,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
                color: colors.last.withOpacity(0.45),
                blurRadius: 12,
                spreadRadius: 2,
                offset: Offset(0, 6))
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: Colors.white),
            SizedBox(height: 10),
            Text(
              label,
              style: TextStyle(
                  fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget emergencyTip(String title, String subtitle, IconData icon) {
    return Container(
      padding: EdgeInsets.all(14),
      margin: EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 3),
          )
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: Colors.red.shade100,
            child: Icon(icon, size: 26, color: Colors.red),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 14, color: Colors.black54),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xfff4f4f4),

      appBar: AppBar(
        title: Text("Emergency Panel",
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.red.shade600,
        elevation: 10,
        actions: [
          IconButton(
            icon: Icon(Icons.chat, color: Colors.white),
            onPressed: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => ChatScreen()));
            },
          )
        ],
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 10),
              Text("Quick Emergency Help",
                  style: TextStyle(
                      fontSize: 22,
                      color: Colors.red.shade700,
                      fontWeight: FontWeight.bold)),
              SizedBox(height: 20),

              // FIXED: No overflow, beautiful layout
              GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 18,
                mainAxisSpacing: 18,
                physics: NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                children: [
                  sosButton("Accident", Icons.car_crash,
                      [Colors.red.shade400, Colors.red.shade700], context),

                  sosButton("Fire", Icons.local_fire_department,
                      [Colors.orange.shade400, Colors.deepOrange], context),

                  sosButton("Medical", Icons.local_hospital,
                      [Colors.green.shade400, Colors.green.shade700], context),

                  sosButton("Police", Icons.local_police,
                      [Colors.blue.shade400, Colors.blue.shade700], context),
                ],
              ),

              SizedBox(height: 30),
              Text("Safety Tips",
                  style: TextStyle(
                      fontSize: 20,
                      color: Colors.black87,
                      fontWeight: FontWeight.bold)),
              SizedBox(height: 10),

              emergencyTip("Stay Calm",
                  "Panic can make situations worse. Take a deep breath.",
                  Icons.self_improvement),

              emergencyTip("Call Help",
                  "Even after sending alert, stay reachable on phone.",
                  Icons.phone),

              emergencyTip("Stay Visible",
                  "If it’s night, turn on flash or stay near light.",
                  Icons.light_mode),

              emergencyTip("Share Live Location",
                  "Keep GPS on so helpers can reach you faster.",
                  Icons.location_on),
            ],
          ),
        ),
      ),
    );
  }
}
