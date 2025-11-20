import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dashboard_screen.dart';

class LoginScreen extends StatelessWidget {
  final email = TextEditingController();
  final pass = TextEditingController();

  Future<void> login(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email.text, password: pass.text);
      Navigator.push(context, MaterialPageRoute(builder: (_) => DashboardScreen()));
    } catch (e) {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email.text, password: pass.text);
      Navigator.push(context, MaterialPageRoute(builder: (_) => DashboardScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextField(controller: email, decoration: const InputDecoration(hintText: "Email")),
              const SizedBox(height: 10),
              TextField(controller: pass, decoration: const InputDecoration(hintText: "Password"), obscureText: true),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: () => login(context), child: const Text("Login"))
            ],
          ),
        ),
      ),
    );
  }
}
