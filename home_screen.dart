
import 'package:flutter/material.dart';
import 'property_list_screen.dart';

class HomeScreen extends StatelessWidget {
  final String landlordId;
  final String username;

  const HomeScreen({
    super.key,
    required this.landlordId,
    required this.username,
  });

  @override
  Widget build(BuildContext context) {
    return PropertyListScreen(
      landlordId: landlordId,
      username: username,
    );
  }
}

/*import 'package:flutter/material.dart';
//import 'profile_screen.dart';
import 'property_list_screen.dart';

class HomeScreen extends StatefulWidget {
  final String landlordId;
  final String username;

  const HomeScreen({
    super.key,
    required this.landlordId,
    required this.username,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  int index = 0;
  late List<Widget> pages;

  @override
  void initState() {
    super.initState();
    pages = [
      PropertyListScreen(
        landlordId: widget.landlordId,
        username: widget.username,
      ),
    ProfileScreen(
        username: widget.username,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
     return Scaffold(
      body: pages[index],

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        onTap: (i) => setState(() => index = i),
        selectedItemColor: const Color(0xFF1A3A8F),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: "Dashboard"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),

    );
  }
}*/
