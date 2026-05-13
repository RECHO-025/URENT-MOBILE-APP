import 'package:flutter/material.dart';
import 'home_screen.dart';
import '../services/api_service2.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  final TextEditingController landlordId = TextEditingController();
  final TextEditingController username = TextEditingController();
  final TextEditingController password = TextEditingController();

  bool isLoading = false;

  void handleLogin() async {

    if (landlordId.text.isEmpty || username.text.isEmpty || password.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("All fields are required")),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    var result = await ApiService.login(
      landlordId.text,
      username.text,
      password.text,
    );

    setState(() {
      isLoading = false;
    });

    if (result['status'] == 'success') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HomeScreen(
            landlordId: landlordId.text,
            username: username.text,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'])),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            Text(
              "Login to URent",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            SizedBox(height: 20),

            // 🔹 Landlord ID
            TextField(
              controller: landlordId,
              decoration: InputDecoration(labelText: "Landlord ID"),
            ),

            // 🔹 Username (NOT email)
            TextField(
              controller: username,
              decoration: InputDecoration(labelText: "Username"),
            ),

            TextField(
              controller: password,
              obscureText: true,
              decoration: InputDecoration(labelText: "Password"),
            ),

            SizedBox(height: 20),

            isLoading
                ? CircularProgressIndicator()
                : ElevatedButton(
              onPressed: handleLogin,
              child: Text("Login"),
            )
          ],
        ),
      ),
    );
  }
}