import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
// Screens
import 'properties_screen.dart';
import 'all_units_screen.dart';
import 'tenants_screen.dart';
import 'payments_screen.dart';
import 'maintenance_screen.dart';
import 'reports_screen.dart';
import 'login_screen.dart';
import 'tenant_screen.dart';

class PropertyListScreen extends StatefulWidget {
  const PropertyListScreen({
    super.key,
    required this.landlordId,
    required this.username,
  });

  final String landlordId;
  final String username;

  @override
  State<PropertyListScreen> createState() => _PropertyListScreenState();
}

class _PropertyListScreenState extends State<PropertyListScreen> {
  Map<String, dynamic> data = {};
  bool isLoading = true;
  bool _isFetching = false;
  int _selectedIndex = 0;
  Timer? _timer;

  static const Color kNavy = Color(0xFF1A3A8F);
  static const Color kBg = Color(0xFFF4F6FB);

  @override
  void initState() {
    super.initState();
    loadDashboard();
    _timer = Timer.periodic(const Duration(seconds: 10), (_) {
      loadDashboard();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> loadDashboard() async {
    if (!mounted || _isFetching) return;
    _isFetching = true;
    try {
      final response = await http.get(
        Uri.parse(
          "http://192.168.1.145/house_rental5/api/dashboard.php?landlordId=${widget.landlordId}",
        ),
      );
      if (!mounted) return;
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          setState(() {
            data = decoded;
            isLoading = false;
          });
        } else {
          setState(() {
            data = {};
            isLoading = false;
          });
        }
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
    } finally {
      _isFetching = false;
    }
  }

  void _onNavTap(int index) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);

    switch (index) {
      case 1:
        Navigator.push(context, MaterialPageRoute(
            builder: (_) => TenantsScreen(shopId: widget.landlordId)));
        break;
      case 2:
        Navigator.push(context, MaterialPageRoute(
            builder: (_) => PaymentsScreen(shopId: widget.landlordId)));
        break;
      case 3:
        Navigator.push(context, MaterialPageRoute(
            builder: (_) => ReportsScreen(shopId: widget.landlordId)));
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      // ── No drawer ──
      bottomNavigationBar: _buildBottomNav(),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: kNavy))
          : RefreshIndicator(
        color: kNavy,
        onRefresh: loadDashboard,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            _buildSliverHeader(),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // ── Overview stats ──
                    _sectionLabel("Overview"),
                    const SizedBox(height: 12),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.25,
                      children: [
                        _statCard("Properties",
                            "${data['Properties'] ?? 0}",
                            Icons.apartment_rounded,
                            kNavy,
                            const Color(0xFFE8EFFE)),
                        _statCard("Units",
                            "${data['Units'] ?? 0}",
                            Icons.meeting_room_rounded,
                            const Color(0xFFD07000),
                            const Color(0xFFFFF3E0)),
                        _statCard("Occupied",
                            "${data['Occupied'] ?? 0}",
                            Icons.check_circle_rounded,
                            const Color(0xFF2E7D32),
                            const Color(0xFFE8F5E9)),
                        _statCard("Vacant",
                            "${data['Vacant'] ?? 0}",
                            Icons.cancel_rounded,
                            const Color(0xFFC62828),
                            const Color(0xFFFFEBEE)),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // ── Financials ──
                    _sectionLabel("Financials"),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _financeCard(
                          "Total Income",
                          "UGX ${data['Income'] ?? 0}",
                          Icons.trending_up_rounded,
                          const Color(0xFF2E7D32),
                          const Color(0xFFE8F5E9),
                        ),
                        const SizedBox(width: 12),
                        _financeCard(
                          "Pending",
                          "UGX ${data['Pending'] ?? 0}",
                          Icons.hourglass_bottom_rounded,
                          const Color(0xFFD07000),
                          const Color(0xFFFFF3E0),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // ── Quick actions ──
                    _sectionLabel("Quick Actions"),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _quickAction(
                            Icons.apartment_rounded, "Properties", () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => PropertiesScreen(
                                      shopId: widget.landlordId)));
                        }),
                        _quickAction(
                          Icons.meeting_room_rounded, "Units", () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AllUnitsScreen(
                                shopId: widget.landlordId,
                                categoryId: 0,
                                categoryName: "All Units",
                              ),
                            ),
                          );
                        }),
                        _quickAction(Icons.build_rounded, "Repairs",
                                () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const MaintenanceScreen()));
                            }),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Sliver header — no hamburger menu ──
  Widget _buildSliverHeader() {
    return SliverAppBar(
      automaticallyImplyLeading: false,   // ← removes back/menu button
      expandedHeight: 140,
      floating: false,
      pinned: true,
      backgroundColor: kNavy,
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 14),
          child: GestureDetector(
            onTap: () {
              // logout shortcut from avatar
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  title: const Text("Logout"),
                  content:
                  const Text("Are you sure you want to logout?"),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Cancel"),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kNavy,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                              builder: (context) => LoginScreen()),
                              (route) => false,
                        );
                      },
                      child: const Text("Logout",
                          style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              );
            },
            child: CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white.withOpacity(0.2),
              child: Text(
                widget.username.isNotEmpty
                    ? widget.username[0].toUpperCase()
                    : "U",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            color: kNavy,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(30),
              bottomRight: Radius.circular(30),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(20, 70, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                "Hello, ${widget.username} 👋",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                "Here's your property overview today",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Bottom nav only ──
  Widget _buildBottomNav() {
    final items = [
      {"icon": Icons.dashboard_rounded, "label": "Dashboard"},
      {"icon": Icons.people_rounded, "label": "Tenants"},
      {"icon": Icons.payment_rounded, "label": "Payments"},
      {"icon": Icons.bar_chart_rounded, "label": "Reports"},
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onNavTap,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: kNavy,
          unselectedItemColor: Colors.grey[400],
          selectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w600, fontSize: 11),
          unselectedLabelStyle: const TextStyle(fontSize: 11),
          elevation: 0,
          items: items.map((item) {
            int idx = items.indexOf(item);
            return BottomNavigationBarItem(
              icon: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: _selectedIndex == idx
                      ? kNavy.withOpacity(0.1)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(item["icon"] as IconData),
              ),
              label: item["label"] as String,
            );
          }).toList(),
        ),
      ),
    );
  }

  // ── Section label ──
  Widget _sectionLabel(String text) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: kNavy,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A1A2E),
          ),
        ),
      ],
    );
  }

  // ── Stat card ──
  Widget _statCard(String title, String value, IconData icon,
      Color iconColor, Color bgColor) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: iconColor,
                ),
              ),
              Text(
                title,
                style: TextStyle(fontSize: 12, color: Colors.grey[500]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Finance card ──
  Widget _financeCard(String title, String value, IconData icon,
      Color iconColor, Color bgColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style:
                      TextStyle(fontSize: 11, color: Colors.grey[500])),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A2E),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Quick action ──
  Widget _quickAction(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: kNavy.withOpacity(0.10),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: kNavy, size: 26),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
