import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:scaas_app/screens/whatsapp_helper.dart';

class ChatScreen extends StatefulWidget {
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final msg = TextEditingController();

  void sendMsg() {
    if (msg.text.trim().isEmpty) return;

    final text = msg.text.trim();

    // Send to WhatsApp instantly
    WhatsAppHelper.send(text);

    // Save to Firestore (background)
    FirebaseFirestore.instance.collection("messages").add({
      "msg": text,
      "uid": FirebaseAuth.instance.currentUser!.uid,
      "sender": FirebaseAuth.instance.currentUser!.email ?? "Unknown",
      "timestamp": DateTime.now().millisecondsSinceEpoch
    });

    msg.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 8,
        backgroundColor: Colors.red.shade600,
        title: Text("Emergency Chat"),
        centerTitle: true,
      ),

      body: Column(
        children: [
          // Chat Messages
          Expanded(
            child: Container(
              padding: EdgeInsets.all(10),
              child: StreamBuilder(
                stream: FirebaseFirestore.instance
                    .collection("messages")
                    .orderBy("timestamp")
                    .snapshots(),
                builder: (context, snap) {
                  if (!snap.hasData)
                    return Center(child: CircularProgressIndicator());

                  return ListView(
                    children: snap.data!.docs.map((d) {
                      final myMsg =
                          d["uid"] == FirebaseAuth.instance.currentUser!.uid;

                      return Align(
                        alignment: myMsg
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: EdgeInsets.symmetric(vertical: 5),
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: myMsg
                                ? Colors.red.shade400
                                : Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 6,
                                  offset: Offset(0, 3))
                            ],
                          ),
                          child: Text(
                            d["msg"],
                            style: TextStyle(
                              color: myMsg ? Colors.white : Colors.black87,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ),
          ),

          // Message Input
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                    color: Colors.black12, blurRadius: 8, offset: Offset(0, -2))
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(12)),
                    child: TextField(
                      controller: msg,
                      decoration: InputDecoration(
                        hintText: "Type message...",
                        border: InputBorder.none,
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                CircleAvatar(
                  radius: 26,
                  backgroundColor: Colors.red.shade600,
                  child: IconButton(
                    icon: Icon(Icons.send, color: Colors.white),
                    onPressed: sendMsg,
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
