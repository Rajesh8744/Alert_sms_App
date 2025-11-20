import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:geolocator/geolocator.dart';

class CreateAlertScreen extends StatefulWidget {
  final String type;
  const CreateAlertScreen({required this.type, Key? key}) : super(key: key);
  @override
  State<CreateAlertScreen> createState() => _CreateAlertScreenState();
}

class _CreateAlertScreenState extends State<CreateAlertScreen> {
  final titleCtl = TextEditingController();
  final descCtl = TextEditingController();
  File? _image;
  bool loading = false;
  double? lat, lng;

  Future pickImage() async {
    final p = await ImagePicker().pickImage(source: ImageSource.camera, maxWidth: 1200);
    if (p != null) setState(() => _image = File(p.path));
  }

  Future getLocation() async {
    await Geolocator.requestPermission();
    final pos = await Geolocator.getCurrentPosition();
    setState(() { lat = pos.latitude; lng = pos.longitude; });
  }

  Future submit() async {
    setState(() => loading = true);
    String? imgUrl;
    if (_image != null) {
      final ref = FirebaseStorage.instance.ref().child('alerts/${DateTime.now().millisecondsSinceEpoch}.jpg');
      await ref.putFile(_image!);
      imgUrl = await ref.getDownloadURL();
    }
    final doc = await FirebaseFirestore.instance.collection('alerts').add({
      'type': widget.type.toLowerCase(),
      'title': titleCtl.text,
      'description': descCtl.text,
      'image': imgUrl,
      'location': {'lat': lat ?? 0.0, 'lng': lng ?? 0.0},
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'status': 'active',
      'createdBy': FirebaseFirestore.instance.app.options.projectId ?? 'unknown',
      'verifiedCount': 0,
      'upvotes': 0
    });
    setState(() => loading = false);
    Navigator.pop(context);
  }

  @override
  void initState() { super.initState(); getLocation(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Create ${widget.type}"), backgroundColor: Colors.white, elevation: 0),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(14),
        child: Column(children: [
          TextField(controller: titleCtl, decoration: InputDecoration(hintText: "Title", filled: true)),
          SizedBox(height:10),
          TextField(controller: descCtl, maxLines:4, decoration: InputDecoration(hintText: "Description", filled: true)),
          SizedBox(height:10),
          Row(children: [
            ElevatedButton.icon(onPressed: pickImage, icon: Icon(Icons.camera_alt), label: Text("Add Photo")),
            SizedBox(width:12),
            ElevatedButton.icon(onPressed: getLocation, icon: Icon(Icons.my_location), label: Text("Use My Location")),
          ]),
          if (_image != null) Padding(padding: EdgeInsets.only(top:10), child: Image.file(_image!, height: 200, fit: BoxFit.cover)),
          SizedBox(height:20),
          ElevatedButton(
            onPressed: loading ? null : submit,
            style: ElevatedButton.styleFrom(minimumSize: Size(double.infinity,48)),
            child: loading ? CircularProgressIndicator(color: Colors.white) : Text("Submit Alert")
          )
        ]),
      ),
    );
  }
}
