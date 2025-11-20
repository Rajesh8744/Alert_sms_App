import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class SosService {
  static final _firestore = FirebaseFirestore.instance;

  static Future<bool> sendEmergencyType(
      String userId, String userName, String type) async {
    try {
      await Geolocator.requestPermission();
      final pos = await Geolocator.getCurrentPosition();

      // 1. Save alert to Firestore
      final doc = await _firestore.collection("alerts").add({
        "userId": userId,
        "userName": userName,
        "type": type,
        "lat": pos.latitude,
        "lng": pos.longitude,
        "message": "$type reported",
        "timestamp": FieldValue.serverTimestamp(),
        "status": "active",
      });

      // 2. Send SMS directly (NO CLOUD FUNCTIONS)
      final smsMessage = """
EMERGENCY ALERT
Type: $type
From: $userName
Location: https://maps.google.com/?q=${pos.latitude},${pos.longitude}
ID: ${doc.id}
""";

      final response = await http.post(
        Uri.parse("https://www.fast2sms.com/dev/bulkV2"),
        headers: {
          "authorization": "zFDVyf1ktWhp6g3o0dNej4BOG8rIsPXR9C2TnabxYiQqJSEMvlxXe10ZMQo7qDJSGvbR2uU8H9m4Kdgk",
          "Content-Type": "application/json"
        },
        body: '''
        {
          "route": "v3",
          "sender_id": "TXTIND",
          "message": "${smsMessage}",
          "numbers": "1234567890"
        }
        ''',
      );

      print("SMS Status: ${response.body}");

      return true;

    } catch (e) {
      print("SOS ERROR: $e");
      return false;
    }
  }
}
