import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {

  final String username;

  const ProfileScreen({super.key, required this.username,});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Profile")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.person, size: 80),
            const SizedBox(height: 10),

            Text(
              username,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 5),
            const Text("URent Landlord Account"),
          ],
        ),
      ),
    );
  }
}